// Probe 3 (demo21): (1) does exitPointerLock fix the mouse draw?
// (2) does pointer lock or the intro viewer break centre touch drags?
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const CHROME = process.env.NF_CHROME;
const PORT = 9375;
const URL = "file:///home/wbic16/nf-repo/builds/demo21/index.html";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf-probe3-"));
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
async function drawTri() {
  const triVerts = [[300, 420], [460, 220], [620, 420], [300, 420]];
  const tri = [];
  for (let v = 0; v < triVerts.length - 1; v++) {
    const [x0, y0] = triVerts[v], [x1, y1] = triVerts[v + 1];
    for (let i = 0; i < 20; i++) tri.push([x0 + (x1 - x0) * (i / 20), y0 + (y1 - y0) * (i / 20)]);
  }
  tri.push(triVerts[triVerts.length - 1]);
  await mouse("mousePressed", tri[0][0], tri[0][1], "right", 2);
  for (const [x, y] of tri.slice(1)) { await mouse("mouseMoved", x, y, "none", 2); await sleep(25); }
  await mouse("mouseReleased", tri[tri.length - 1][0], tri[tri.length - 1][1], "right", 0);
  await sleep(400);
}
async function dragYaw(cc) {
  const y0 = await evalJs("NOVA_FOX3.state.yaw");
  await touchEv("touchStart", [[cc.x, cc.y]]);
  for (let i = 1; i <= 10; i++) { await touchEv("touchMove", [[Math.round(cc.x - i * 13), cc.y]]); await sleep(40); }
  await touchEv("touchEnd", []);
  return [y0, await evalJs("NOVA_FOX3.state.yaw")];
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
  const cc = await evalJs(`(() => { const r = document.querySelector('#stage canvas').getBoundingClientRect();
    return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }; })()`);
  // engage pointer lock like the suite's canvas clicks do
  await mouse("mousePressed", cc.x, cc.y, "left", 1);
  await sleep(200);
  await mouse("mouseReleased", cc.x, cc.y, "left", 0);
  await sleep(200);
  console.log("lock engaged:", await evalJs("String(document.pointerLockElement)"));
  // (1) draw while locked (expect fail), then unlocked (expect pass)
  await drawTri();
  console.log("DRAW locked: rift =", await evalJs("!!NOVA_FOX3.state.rift"),
    " gestureUsed =", await evalJs("NOVA_FOX3.state.gestureUsed"));
  await evalJs("document.exitPointerLock()");
  await waitFor("document.pointerLockElement === null", 4000, "lock released");
  await drawTri();
  console.log("DRAW unlocked: rift =", await evalJs("!!NOVA_FOX3.state.rift"),
    " gestureUsed =", await evalJs("NOVA_FOX3.state.gestureUsed"));
  // (2) touch drag: fresh, then with intro viewer opened+closed,
  //     then with pointer lock re-engaged
  await send("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 });
  await evalJs("NOVA_FOX3.teleportTo(120, 120)");
  await sleep(400);
  await evalJs("NOVA_FOX3.teleportTo(9, 9)");
  await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
  await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded");
  await touchEv("touchStart", [[cc.x, cc.y]]); await touchEv("touchEnd", []);
  await sleep(300);
  console.log("DRAG fresh:", JSON.stringify(await dragYaw(cc)));
  await evalJs("NOVA_FOX3.openIntroViewer()");
  await sleep(300);
  console.log("viewer open: display =", await evalJs("document.getElementById('intro-viewer').style.display"),
    " elementFromPoint(centre) =", await evalJs(`(() => { const el = document.elementFromPoint(${cc.x}, ${cc.y});
      return el ? (el.tagName + '#' + (el.id || '') + '.' + (el.className || '')) : 'null'; })()`));
  await evalJs("NOVA_FOX3.closeIntroViewer()");
  await sleep(300);
  console.log("viewer closed: display =", await evalJs("document.getElementById('intro-viewer').style.display"),
    " elementFromPoint(centre) =", await evalJs(`(() => { const el = document.elementFromPoint(${cc.x}, ${cc.y});
      return el ? (el.tagName + '#' + (el.id || '') + '.' + (el.className || '')) : 'null'; })()`));
  console.log("DRAG after viewer cycle:", JSON.stringify(await dragYaw(cc)));
  await mouse("mousePressed", cc.x, cc.y, "left", 1);
  await sleep(200);
  await mouse("mouseReleased", cc.x, cc.y, "left", 0);
  await sleep(200);
  console.log("lock re-engaged:", await evalJs("String(document.pointerLockElement)"));
  console.log("DRAG with pointer lock:", JSON.stringify(await dragYaw(cc)));
} catch (e) {
  console.log("PROBE ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
