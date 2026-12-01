// Shared CDP base for the EE1609 verifier — follows builds/demo126/cdp_test3.mjs idiom.
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { createHash } from "node:crypto";

export const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function launch(port, dir) {
  const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome";
  const URL = process.env.NF_URL || pathToFileURL(join(dir, "index.html")).href;
  const profile = mkdtempSync(join(tmpdir(), "novafox-verifier-"));
  const POLICY = "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
  const chromeArgs = [
    "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
    "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
    "--autoplay-policy=no-user-gesture-required",
  ];
  if (existsSync(POLICY)) {
    const sha = createHash("sha256").update(readFileSync(POLICY)).digest("hex");
    chromeArgs.push(`--hatch-webgl-allowed-domains-file=${POLICY}`, `--hatch-webgl-allowed-domains-sha256=${sha}`);
  }
  chromeArgs.push(`--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, "about:blank");
  const chrome = spawn(CHROME, chromeArgs, { stdio: ["ignore", "ignore", "pipe"] });
  let chromeErr = "";
  chrome.stderr.on("data", (d) => { chromeErr += d; });

  async function wsUrl() {
    for (let i = 0; i < 50; i++) {
      try {
        const r = await fetch(`http://127.0.0.1:${port}/json/list`);
        const list = await r.json();
        const page = list.find((t) => t.type === "page");
        if (page) return page.webSocketDebuggerUrl;
      } catch (e) {}
      await sleep(200);
    }
    throw new Error("devtools endpoint never came up");
  }
  let msgId = 0; const pending = new Map(); const consoleErrors = [];
  const eventListeners = [];
  let ws = new WebSocket(await wsUrl());
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onclose = () => { for (const p of pending.values()) p.reject(new Error(`CDP closed waiting ${p.label}`)); pending.clear(); };
  ws.onmessage = (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) {
      const p = pending.get(m.id); pending.delete(m.id);
      if (m.error) p.reject(new Error(`CDP error ${p.label}: ${m.error.message || JSON.stringify(m.error)}`));
      else p.resolve(m.result);
    } else if (m.method === "Runtime.consoleAPICalled" && m.params.type === "error") {
      consoleErrors.push(JSON.stringify(m.params.args));
    } else if (m.method === "Runtime.exceptionThrown") {
      consoleErrors.push("exception: " + (m.params.exceptionDetails.exception?.description || ""));
    } else if (m.method) {
      for (const fn of eventListeners) { try { fn(m.method, m.params); } catch (e) {} }
    }
  };
  function send(method, params = {}) {
    return new Promise((resolve, reject) => {
      const id = ++msgId;
      const timer = setTimeout(() => { pending.delete(id); reject(new Error(`CDP timeout ${method}`)); }, 30000);
      pending.set(id, { label: method, resolve: (v) => { clearTimeout(timer); resolve(v); }, reject: (e) => { clearTimeout(timer); reject(e); } });
      try { ws.send(JSON.stringify({ id, method, params })); } catch (e) { clearTimeout(timer); pending.delete(id); reject(e); }
    });
  }
  async function evalJs(expression) {
    const r = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
    if (!r || !r.result) throw new Error("no result: " + expression.slice(0, 80));
    if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
    return r.result.value;
  }
  async function key(k, code, holdMs = 90) {
    await send("Input.dispatchKeyEvent", { type: "keyDown", key: k, code: code || "", text: k.length === 1 ? k : "" });
    await sleep(holdMs);
    await send("Input.dispatchKeyEvent", { type: "keyUp", key: k, code: code || "" });
    await sleep(120);
  }
  async function keyDown(k, code) { await send("Input.dispatchKeyEvent", { type: "keyDown", key: k, code: code || "", text: k.length === 1 ? k : "" }); }
  async function keyUp(k, code) { await send("Input.dispatchKeyEvent", { type: "keyUp", key: k, code: code || "" }); }
  async function waitFor(expr, timeoutMs, label) {
    const t0 = Date.now();
    while (Date.now() - t0 < timeoutMs) { try { if (await evalJs(expr)) return true; } catch (e) {} await sleep(200); }
    console.log(`  .. timeout: ${label}`);
    return false;
  }
  async function shot() {
    const r = await send("Page.captureScreenshot", { format: "png" });
    return Buffer.from(r.data, "base64");
  }
  return { chrome, send, evalJs, key, keyDown, keyUp, waitFor, shot, consoleErrors, URL,
           onEvent: (fn) => eventListeners.push(fn),
           kill: () => { try { chrome.kill("SIGKILL"); } catch (e) {} } };
}

export const AUDIO_PATCH = `
window.__audioLog = [];
(function(){
  const os = OscillatorNode.prototype.start;
  OscillatorNode.prototype.start = function(when){
    try { window.__audioLog.push({kind:"osc", t: performance.now(), when: when||0, freq: this.frequency.value, type: this.type}); } catch(e){}
    return os.call(this, when);
  };
  const lr = AudioParam.prototype.linearRampToValueAtTime;
  AudioParam.prototype.linearRampToValueAtTime = function(v, t){
    try { window.__audioLog.push({kind:"ramp", t: performance.now(), v: v, at: t}); } catch(e){}
    return lr.call(this, v, t);
  };
  const sv = AudioParam.prototype.setValueAtTime;
  AudioParam.prototype.setValueAtTime = function(v, t){
    try { window.__audioLog.push({kind:"sv", t: performance.now(), v: v, at: t}); } catch(e){}
    return sv.call(this, v, t);
  };
})();
`;

export async function bootGame(ctx, w = 1280, h = 800) {
  const { send, evalJs, waitFor } = ctx;
  await send("Runtime.enable");
  await send("Page.enable");
  await send("Page.addScriptToEvaluateOnNewDocument", { source: AUDIO_PATCH });
  await send("Emulation.setDeviceMetricsOverride", { width: w, height: h, deviceScaleFactor: 1, mobile: false });
  await send("Page.navigate", { url: ctx.URL });
  const booted = await waitFor("!!window.NOVA_FOX3", 20000, "boot");
  if (!booted) throw new Error("NOVA_FOX3 never appeared");
  await sleep(800);
  await evalJs("localStorage.setItem('nf.scheme','wasd')");
  await send("Page.reload");
  const rebooted = await waitFor("!!window.NOVA_FOX3", 20000, "reboot");
  if (!rebooted) throw new Error("reboot failed");
  await sleep(800);
  // dismiss splash through its own button (harness idiom)
  try { await evalJs("document.getElementById('splash-btn').click()"); } catch (e) { console.log("splash click:", e.message); }
  await sleep(600);
  return { realm: await evalJs("NOVA_FOX3.state.realm"), splash: await evalJs("NOVA_FOX3.state.splash") };
}
