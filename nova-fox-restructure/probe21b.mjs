// Probe 2 (demo21): why does the mouse triangle still fail at
// 1280x800, and why do centre-screen touch drags (yaw, flute) fail
// while stick/button/triangle touches pass?
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const CHROME = process.env.NF_CHROME;
const PORT = 9373;
const URL = "file:///home/wbic16/nf-repo/builds/demo21/index.html";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf-probe2-"));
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
  console.log("viewport:", await evalJs("window.innerWidth + 'x' + window.innerHeight"));
  await evalJs("document.getElementById('splash-btn').click()");
  await sleep(300);
  await evalJs(`(() => { window.__mv = []; window.__ts = [];
    document.addEventListener('mousemove', (e) => {
      if (window.__mv.length < 500) window.__mv.push({x: e.clientX, y: e.clientY, mx: e.movementX, my: e.movementY});
    });
    document.addEventListener('touchstart', (e) => {
      const t = e.changedTouches[0];
      window.__ts.push({ x: t.clientX, y: t.clientY,
        target: e.target ? (e.target.tagName + '#' + (e.target.id || '') + '.' + (e.target.className || '')) : '?' });
    });
    return true; })()`);
  const cc = await evalJs(`(() => { const r = document.querySelector('#stage canvas').getBoundingClientRect();
    return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2),
             w: Math.round(r.width), h: Math.round(r.height) }; })()`);
  console.log("canvas rect centre:", JSON.stringify(cc),
    " elementFromPoint(centre):", await evalJs(`(() => { const el = document.elementFromPoint(${cc.x}, ${cc.y});
      return el ? (el.tagName + '#' + (el.id || '') + '.' + (el.className || '')) : 'null'; })()`));
  // left click on canvas centre (suite does canvas clicks before this)
  await mouse("mousePressed", cc.x, cc.y, "left", 1);
  await sleep(300);
  console.log("pointerLock after canvas left press:", await evalJs("String(document.pointerLockElement)"));
  await mouse("mouseReleased", cc.x, cc.y, "left", 0);
  await sleep(300);
  console.log("pointerLock after release:", await evalJs("String(document.pointerLockElement)"));
  // sanity: direct chord
  await evalJs("NOVA_FOX3.playChord([1, 4, 9])");
  await sleep(400);
  console.log("direct playChord([1,4,9]): rift =", await evalJs("!!NOVA_FOX3.state.rift"));
  await evalJs("NOVA_FOX3.teleportTo(120, 120)"); // fold rift
  await sleep(300);
  console.log("rift after fold teleport:", await evalJs("!!NOVA_FOX3.state.rift"));
  // mouse triangle, demo21 harness pacing (20 steps/edge, 25 ms)
  const triVerts = [[300, 420], [460, 220], [620, 420], [300, 420]];
  const tri = [];
  for (let v = 0; v < triVerts.length - 1; v++) {
    const [x0, y0] = triVerts[v], [x1, y1] = triVerts[v + 1];
    for (let i = 0; i < 20; i++) tri.push([x0 + (x1 - x0) * (i / 20), y0 + (y1 - y0) * (i / 20)]);
  }
  tri.push(triVerts[triVerts.length - 1]);
  await evalJs("window.__mv = []");
  await mouse("mousePressed", tri[0][0], tri[0][1], "right", 2);
  for (const [x, y] of tri.slice(1)) { await mouse("mouseMoved", x, y, "none", 2); await sleep(25); }
  await mouse("mouseReleased", tri[tri.length - 1][0], tri[tri.length - 1][1], "right", 0);
  await sleep(400);
  console.log("MOUSE TRI: rift =", await evalJs("!!NOVA_FOX3.state.rift"),
    " gestureUsed =", await evalJs("NOVA_FOX3.state.gestureUsed"),
    " moves seen =", await evalJs("window.__mv.length"), "of", tri.length - 1,
    " pointerLock =", await evalJs("String(document.pointerLockElement)"));
  console.log(" classify(recorded absolute pts):",
    await evalJs("NOVA_FOX3.classifyStroke(window.__mv.map(m => ({x: m.x, y: m.y})))"));
  console.log(" classify(recorded movement-accumulated pts):",
    await evalJs(`(() => { let ax = 0, ay = 0; const pts = [{x: 0, y: 0}];
      for (const m of window.__mv) { ax += m.mx; ay += m.my; pts.push({x: ax, y: ay}); }
      return NOVA_FOX3.classifyStroke(pts); })()`));
  // touch drags at two start points
  await send("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 });
  await evalJs("NOVA_FOX3.teleportTo(9, 9)");
  await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
  await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded");
  await touchEv("touchStart", [[cc.x, cc.y]]); await touchEv("touchEnd", []);
  await sleep(300);
  console.log("touch raised:", await evalJs("NOVA_FOX3.touchState().touch"),
    " touchstart targets so far:", JSON.stringify(await evalJs("window.__ts")));
  await evalJs("window.__ts = []");
  const yaw0 = await evalJs("NOVA_FOX3.state.yaw");
  await touchEv("touchStart", [[cc.x, cc.y]]);
  for (let i = 1; i <= 10; i++) { await touchEv("touchMove", [[Math.round(cc.x - i * 13), cc.y]]); await sleep(40); }
  await touchEv("touchEnd", []);
  console.log("TOUCH DRAG @centre: yaw", yaw0, "->", await evalJs("NOVA_FOX3.state.yaw"),
    " targets:", JSON.stringify(await evalJs("window.__ts")));
  await evalJs("window.__ts = []");
  const yaw1 = await evalJs("NOVA_FOX3.state.yaw");
  await touchEv("touchStart", [[300, 330]]);
  for (let i = 1; i <= 10; i++) { await touchEv("touchMove", [[300 - i * 13, 330]]); await sleep(40); }
  await touchEv("touchEnd", []);
  console.log("TOUCH DRAG @(300,330): yaw", yaw1, "->", await evalJs("NOVA_FOX3.state.yaw"),
    " targets:", JSON.stringify(await evalJs("window.__ts")),
    " elementFromPoint(300,330):", await evalJs(`(() => { const el = document.elementFromPoint(300, 330);
      return el ? (el.tagName + '#' + (el.id || '') + '.' + (el.className || '')) : 'null'; })()`));
} catch (e) {
  console.log("PROBE ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
