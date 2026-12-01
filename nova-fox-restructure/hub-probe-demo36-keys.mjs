// EE 1051 diagnostic probe 3 (not the suite): isolate CDP key
// movement before/after a console open-close cycle.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const CHROME = process.env.NF_CHROME;
const PORT = 9427;
const URL = "file:///home/wbic16/nf-repo/builds/demo36/index.html";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nfprobe-"));
const chrome = spawn(CHROME, [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank",
], { stdio: ["ignore", "ignore", "pipe"] });
let msgId = 0; const pending = new Map(); let ws;
function send(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++msgId;
    const timer = setTimeout(() => { pending.delete(id); reject(new Error("timeout " + method)); }, 30000);
    pending.set(id, { resolve: (v) => { clearTimeout(timer); resolve(v); }, reject: (e) => { clearTimeout(timer); reject(e); } });
    ws.send(JSON.stringify({ id, method, params }));
  });
}
async function evalJs(expression) {
  const r = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
  if (!r || !r.result) throw new Error("no result: " + expression.slice(0, 60));
  if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  return r.result.value;
}
async function keyDown(k, code) { await send("Input.dispatchKeyEvent", { type: "keyDown", key: k, code: code || "", text: k.length === 1 ? k : "" }); }
async function keyUp(k, code) { await send("Input.dispatchKeyEvent", { type: "keyUp", key: k, code: code || "" }); }
const pos = async () => evalJs("({ realm: NOVA_FOX3.state.realm, x: +NOVA_FOX3.state.pos.x.toFixed(2), z: +NOVA_FOX3.state.pos.z.toFixed(2), yaw: +NOVA_FOX3.state.yaw.toFixed(2), onGround: NOVA_FOX3.state.onGround, dead: NOVA_FOX3.state.dead, splash: !!NOVA_FOX3.state.splash, active: document.activeElement && document.activeElement.id })");
async function holdW(label, ms) {
  const p0 = await pos();
  await keyDown("w", "KeyW");
  await sleep(ms);
  await keyUp("w", "KeyW");
  const p1 = await pos();
  console.log(label, "from", JSON.stringify(p0), "to", JSON.stringify(p1), "moved=", Math.hypot(p1.x - p0.x, p1.z - p0.z).toFixed(2));
}
try {
  for (let i = 0; i < 50; i++) {
    try { const r = await fetch(`http://127.0.0.1:${PORT}/json/list`); const l = await r.json(); if (l.find(t => t.type === "page")) { ws = new WebSocket(l.find(t => t.type === "page").webSocketDebuggerUrl); break; } } catch (e) {}
    await sleep(200);
  }
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (ev) => { const m = JSON.parse(ev.data); if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id); m.error ? p.reject(new Error(m.error.message)) : p.resolve(m.result); } };
  await send("Runtime.enable"); await send("Page.enable");
  await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });
  await send("Page.navigate", { url: URL });
  for (let i = 0; i < 60; i++) { await sleep(250); try { if (await evalJs("!!window.NOVA_FOX3")) break; } catch (e) {} }
  await evalJs("document.getElementById('splash-btn').click()");
  await sleep(800);
  await holdW("T1 fresh page, no console:", 3000);
  // open console via Backquote CDP key (harness style), run straight
  await keyDown("`", "Backquote"); await keyUp("`", "Backquote");
  await sleep(400);
  console.log("console open?", await evalJs("NOVA_FOX3.nfConsole.isOpen()"), JSON.stringify(await pos()));
  const before = (await evalJs("NOVA_FOX3.nfConsole.text()")).length;
  await evalJs(`window.__p = NOVA_FOX3.nfConsole.run("rift-straight"); true`);
  for (let i = 0; i < 60; i++) { await sleep(500); if (!(await evalJs("NOVA_FOX3.nfConsole.busy()"))) break; }
  console.log("straight:", (await evalJs("NOVA_FOX3.nfConsole.text()")).slice(before).trim().split("\n").slice(-1)[0]);
  console.log("pos after straight:", JSON.stringify(await pos()));
  await holdW("T2 console OPEN, CDP W hold:", 3000);
  // close via Backquote (harness style)
  await keyDown("`", "Backquote"); await keyUp("`", "Backquote");
  await sleep(400);
  console.log("console open after close key?", await evalJs("NOVA_FOX3.nfConsole.isOpen()"));
  await holdW("T3 console closed, CDP W hold:", 3000);
  // face the ring and pulse, harness cross-back style
  for (let i = 0; i < 10; i++) {
    const faced = await evalJs(`(() => { const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos; if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z)); return !!r; })()`);
    if (!faced) { console.log("no rift at pulse", i); break; }
    await keyDown("w", "KeyW"); await sleep(500); await keyUp("w", "KeyW");
    const s = await pos();
    console.log("pulse", i, JSON.stringify(s));
    if (s.realm === "nova") { console.log("CROSSED HOME"); break; }
  }
  console.log("PROBE3 DONE");
} catch (e) {
  console.log("PROBE3 ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
