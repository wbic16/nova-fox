import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9386;
const URL = "file:///home/wbic16/nf-repo/builds/demo23/index.html";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nfdbg23-"));
const chrome = spawn(CHROME, [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank",
], { stdio: ["ignore", "ignore", "pipe"] });
async function wsUrl() {
  for (let i = 0; i < 50; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const list = await r.json();
      const page = list.find((t) => t.type === "page");
      if (page) return page.webSocketDebuggerUrl;
    } catch (e) {}
    await sleep(200);
  }
  throw new Error("no devtools");
}
let msgId = 0;
const pending = new Map();
let ws;
function send(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++msgId;
    const timer = setTimeout(() => { pending.delete(id); reject(new Error("CDP timeout " + method)); }, 30000);
    pending.set(id, { resolve: (v) => { clearTimeout(timer); resolve(v); }, reject: (e) => { clearTimeout(timer); reject(e); } });
    ws.send(JSON.stringify({ id, method, params }));
  });
}
async function evalJs(expression) {
  const r = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
  if (!r || !r.result) throw new Error("no result");
  if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  return r.result.value;
}
try {
  ws = new WebSocket(await wsUrl());
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id); if (m.error) p.reject(new Error(m.error.message)); else p.resolve(m.result); }
  };
  await send("Runtime.enable");
  await send("Page.enable");
  await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });
  await send("Page.navigate", { url: URL });
  let booted = false;
  for (let i = 0; i < 60 && !booted; i++) { await sleep(250); try { booted = await evalJs("!!window.NOVA_FOX3"); } catch (e) {} }
  console.log("booted:", booted);
  await evalJs("document.getElementById('splash-btn').click()").catch(() => {});
  await sleep(500);
  await evalJs("NOVA_FOX3.ideaToggle(true)");
  await evalJs(`(() => {
    window.__ideaNet = { inserts: [], selects: [] };
    window.__ideaScroll = "";
    const IDEA_COORD = "1.1.1/1.1.7/1.1.1";
    window.fetch = (url, opts = {}) => {
      const u = String(url);
      const ok = (body) => Promise.resolve(new Response(body, { status: 200 }));
      if (u.includes("/api/v2/version")) return ok("{}");
      const c = new URL(u).searchParams.get("c");
      if (u.includes("/api/v2/select")) {
        window.__ideaNet.selects.push(c);
        return ok(c === IDEA_COORD ? window.__ideaScroll : "");
      }
      if (u.includes("/api/v2/insert")) {
        window.__ideaNet.inserts.push({ coord: c, body: String(opts.body || "") });
        if (c === IDEA_COORD) window.__ideaScroll += String(opts.body || "") + "\\n";
        return ok("");
      }
      return ok("");
    };
    return true;
  })()`);
  await evalJs("document.getElementById('idea-title').value = 'a bridge of bells'");
  await evalJs("document.getElementById('idea-body').value = 'so the dark water can be crossed by sound'");
  await evalJs("document.getElementById('btn-idea-tell').click()");
  await sleep(300);
  console.log("queued after submit:", await evalJs("NOVA_FOX3.ideaState().queued"));
  // sign in the way the harness does: find the token-setting lines from the section
  console.log("hasToken before:", await evalJs("NOVA_FOX3.hasToken()"));
  await evalJs(`localStorage.setItem('nova-phox-token', JSON.stringify('probe-token'))`);
  console.log("hasToken after:", await evalJs("NOVA_FOX3.hasToken()"));
  for (let i = 0; i < 10; i++) {
    await evalJs("NOVA_FOX3.backendFlush()");
    const q = await evalJs("NOVA_FOX3.ideaState().queued");
    const ins = await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.7/1.1.1').length");
    if (ins === 1 && q === 0) break;
    await sleep(1000);
  }
  console.log("idea inserts:", await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.7/1.1.1').length"));
  console.log("__ideaScroll:", JSON.stringify(await evalJs("window.__ideaScroll")));
  console.log("selects seen:", JSON.stringify(await evalJs("window.__ideaNet.selects")));
  console.log("rows after flush:", JSON.stringify(await evalJs("NOVA_FOX3.ideaState().rows")));
  await evalJs("NOVA_FOX3.backendFlush()");
  await sleep(300);
  console.log("rows after extra flush:", JSON.stringify(await evalJs("NOVA_FOX3.ideaState().rows")));
  console.log("selects seen now:", JSON.stringify(await evalJs("window.__ideaNet.selects")));
} catch (e) {
  console.log("PROBE ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
