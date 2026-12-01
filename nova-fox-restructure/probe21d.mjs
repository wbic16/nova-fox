// Probe 4 (demo21): never lock the pointer; record exactly what
// the page hears during a triangle draw at two pacings, and
// classify the recorded paths both ways.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const CHROME = process.env.NF_CHROME;
const PORT = 9377;
const URL = "file:///home/wbic16/nf-repo/builds/demo21/index.html";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf-probe4-"));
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
async function mouse(type, x, y, button, buttons) {
  await send("Input.dispatchMouseEvent",
    { type, x, y, button: button || "none", buttons: buttons || 0, clickCount: 1 });
}
async function waitFor(expr, ms, label) {
  const t0 = Date.now();
  while (Date.now() - t0 < ms) { if (await evalJs(expr)) return true; await sleep(250); }
  console.log("  .. timeout:", label); return false;
}
async function drawTri(paceMs, steps) {
  const triVerts = [[300, 420], [460, 220], [620, 420], [300, 420]];
  const tri = [];
  for (let v = 0; v < triVerts.length - 1; v++) {
    const [x0, y0] = triVerts[v], [x1, y1] = triVerts[v + 1];
    for (let i = 0; i < steps; i++) tri.push([x0 + (x1 - x0) * (i / steps), y0 + (y1 - y0) * (i / steps)]);
  }
  tri.push(triVerts[triVerts.length - 1]);
  await evalJs("window.__mv = []");
  await mouse("mousePressed", tri[0][0], tri[0][1], "right", 2);
  for (const [x, y] of tri.slice(1)) { await mouse("mouseMoved", x, y, "none", 2); await sleep(paceMs); }
  await mouse("mouseReleased", tri[tri.length - 1][0], tri[tri.length - 1][1], "right", 0);
  await sleep(400);
  console.log(`DRAW pace=${paceMs}ms steps=${steps}: rift =`, await evalJs("!!NOVA_FOX3.state.rift"),
    " gestureUsed =", await evalJs("NOVA_FOX3.state.gestureUsed"),
    " lock =", await evalJs("String(document.pointerLockElement)"),
    " moves heard =", await evalJs("window.__mv.length"), "of", tri.length - 1);
  console.log("  classify(absolute heard):",
    await evalJs("NOVA_FOX3.classifyStroke(window.__mv.map(m => ({x: m.x, y: m.y})))"));
  console.log("  heard bbox:", await evalJs(`(() => { const a = window.__mv;
      return { minX: Math.min(...a.map(m=>m.x)), maxX: Math.max(...a.map(m=>m.x)),
               minY: Math.min(...a.map(m=>m.y)), maxY: Math.max(...a.map(m=>m.y)) }; })()`));
  console.log("  first/last heard:", JSON.stringify(await evalJs("window.__mv.slice(0,3)")),
    JSON.stringify(await evalJs("window.__mv.slice(-3)")));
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
  await evalJs(`(() => { window.__mv = [];
    document.addEventListener('mousemove', (e) => {
      if (window.__mv.length < 900) window.__mv.push({x: e.clientX, y: e.clientY, mx: e.movementX, my: e.movementY});
    }); return true; })()`);
  console.log("lock at start:", await evalJs("String(document.pointerLockElement)"));
  await drawTri(25, 20);
  await evalJs("NOVA_FOX3.teleportTo(120, 120)");
  await sleep(300);
  await drawTri(100, 20);
} catch (e) {
  console.log("PROBE ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
