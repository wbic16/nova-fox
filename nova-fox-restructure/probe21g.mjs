// Probe 7 (demo21): touch flute drag in isolation.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const CHROME = process.env.NF_CHROME;
const PORT = 9383;
const URL = "file:///home/wbic16/nf-repo/builds/demo21/index.html";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf-probe7-"));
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
    const t = setTimeout(() => reject(new Error("timeout " + method)), 30000);
    pending.set(id, { resolve: (v) => { clearTimeout(t); resolve(v); },
                      reject: (e) => { clearTimeout(t); reject(e); } });
    ws.send(JSON.stringify({ id, method, params }));
  });
}
async function evalJs(expression) {
  const r = await send("Runtime.evaluate",
    { expression, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error("page exception: " +
    (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  return r.result.value;
}
async function wsUrl() {
  for (let i = 0; i < 50; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const page = (await r.json()).find((t) => t.type === "page");
      if (page) return page.webSocketDebuggerUrl;
    } catch (e) {}
    await sleep(200);
  }
  throw new Error("no devtools");
}
async function touchEv(type, points) {
  await send("Input.dispatchTouchEvent", { type,
    touchPoints: points.map(([x, y], i) => ({ x, y, id: i + 1, radiusX: 6, radiusY: 6, force: 1 })) });
}
async function waitFor(expr, ms, label) {
  const t0 = Date.now();
  while (Date.now() - t0 < ms) { if (await evalJs(expr)) return true; await sleep(250); }
  console.log("  .. timeout:", label); return false;
}
try {
  ws = new WebSocket(await wsUrl());
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id);
      m.error ? p.reject(new Error(m.error.message)) : p.resolve(m.result); }
  };
  await send("Runtime.enable"); await send("Page.enable");
  await send("Emulation.setDeviceMetricsOverride",
    { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });
  await send("Page.navigate", { url: URL });
  await waitFor("!!window.NOVA_FOX3", 30000, "boot");
  await sleep(800);
  await evalJs("document.getElementById('splash-btn').click()");
  await sleep(300);
  await send("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 });
  await evalJs("NOVA_FOX3.teleportTo(9, 9)");
  await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded");
  const cc = await evalJs(`(() => { const r = document.querySelector('#stage canvas').getBoundingClientRect();
    return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }; })()`);
  await touchEv("touchStart", [[cc.x, cc.y]]); await touchEv("touchEnd", []);
  await sleep(300);
  console.log("touch raised:", await evalJs("NOVA_FOX3.touchState().touch"));
  const centerOf = async (id) => evalJs(`(() => { const r = document.getElementById('${id}').getBoundingClientRect();
    return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }; })()`);
  const tap = async (id) => { const c = await centerOf(id);
    await touchEv("touchStart", [[c.x, c.y]]); await sleep(60); await touchEv("touchEnd", []); };
  await tap("t-flute");
  console.log("mode after t-flute tap:", await evalJs("NOVA_FOX3.touchState().mode"));
  console.log("elementFromPoint(drag start):", await evalJs(`(() => { const el = document.elementFromPoint(${cc.x}, ${cc.y + 30});
    return el ? (el.tagName + '#' + (el.id || '') + '.' + (el.className || '')) : 'null'; })()`));
  const notes0 = await evalJs("NOVA_FOX3.state.notesPlayed");
  await touchEv("touchStart", [[cc.x, cc.y + 30]]);
  console.log("after touchStart: flute state =", await evalJs("JSON.stringify(NOVA_FOX3.state.flute)"),
    " mode =", await evalJs("NOVA_FOX3.touchState().mode"));
  for (let i = 1; i <= 5; i++) {
    await touchEv("touchMove", [[cc.x, cc.y + 30 - i * 26]]);
    await sleep(50);
    console.log(`  move ${i}: notes =`, await evalJs("NOVA_FOX3.state.notesPlayed"),
      " flute =", await evalJs("JSON.stringify(NOVA_FOX3.state.flute)"));
  }
  await touchEv("touchEnd", []);
  console.log("notes:", notes0, "->", await evalJs("NOVA_FOX3.state.notesPlayed"),
    " mode after end:", await evalJs("NOVA_FOX3.touchState().mode"));
} catch (e) {
  console.log("PROBE ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
