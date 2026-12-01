// Probe 6 (demo21): replicate the game's exact pts construction
// (press point + >5px filter over heard moves) and classify it;
// also classify variants, with corner-count diagnostics.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const CHROME = process.env.NF_CHROME;
const PORT = 9381;
const URL = "file:///home/wbic16/nf-repo/builds/demo21/index.html";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf-probe6-"));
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
  // Recorder that mimics the game: press point, then >5px filter.
  await evalJs(`(() => { window.__game = null; window.__raw = [];
    document.addEventListener('mousedown', (e) => {
      if (e.button === 2) window.__game = [{ x: e.clientX, y: e.clientY }];
    });
    document.addEventListener('mousemove', (e) => {
      window.__raw.push({ x: e.clientX, y: e.clientY });
      if (!window.__game) return;
      const last = window.__game[window.__game.length - 1];
      if (!last || Math.hypot(e.clientX - last.x, e.clientY - last.y) > 5)
        window.__game.push({ x: e.clientX, y: e.clientY });
    });
    return true; })()`);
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
  console.log("game outcome: rift =", await evalJs("!!NOVA_FOX3.state.rift"));
  console.log("replica pts length:", await evalJs("window.__game.length"),
    " raw length:", await evalJs("window.__raw.length"));
  console.log("classify(replica game-style pts):",
    await evalJs("NOVA_FOX3.classifyStroke(window.__game)"));
  console.log("classify(raw):",
    await evalJs("NOVA_FOX3.classifyStroke(window.__raw)"));
  console.log("corner diagnostic on replica pts:",
    await evalJs(`(() => { const pts = window.__game;
      const path = [...pts, pts[0]];
      const stride = Math.max(1, Math.floor(path.length / 28));
      let corners = 0, prevDir = null, refractory = 0; const turns = [];
      for (let i = stride; i < path.length; i += stride) {
        const a = path[i - stride], b = path[i];
        const dir = Math.atan2(b.y - a.y, b.x - a.x);
        if (prevDir !== null) {
          let d = Math.abs(dir - prevDir);
          if (d > Math.PI) d = 2 * Math.PI - d;
          turns.push(+d.toFixed(2));
          if (d > 0.8 && refractory === 0) { corners++; refractory = 1; }
          else if (refractory > 0) refractory--;
        }
        prevDir = dir;
      }
      return { stride, corners, turns }; })()`));
} catch (e) {
  console.log("PROBE ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
