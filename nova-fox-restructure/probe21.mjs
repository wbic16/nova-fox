// Diagnostic probe for demo21 BUILD return (EE 972 diagnoses a+b).
// Boots demo21's index.html hub-side and probes, in isolation:
//  (a1) mouse triangle gesture: pointer-lock state, mousemove
//       movementX delivery, classifyStroke on the harness's points,
//       rift after the harness-paced draw vs a slower draw.
//  (a2) touch drag yaw: elementFromPoint at canvas centre, yaw after
//       the harness's 2-move drag vs a stepped drag; tap jump.
//  (b)  idea flush: stub fetch like the harness, queue one idea
//       signed out, set token, ONE backendFlush(), then report
//       inserts BY COORDINATE (marks vs idea), queued, online.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const CHROME = process.env.NF_CHROME;
const PORT = 9371; // probe-private; demo21 harness port is 9369
const URL = "file:///home/wbic16/nf-repo/builds/demo21/index.html";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf-probe-"));
const chrome = spawn(CHROME, [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`,
  "about:blank",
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
  await send("Page.navigate", { url: URL });
  await waitFor("!!window.NOVA_FOX3", 30000, "boot");
  await sleep(800);
  console.log("viewport:", await evalJs("window.innerWidth + 'x' + window.innerHeight + ' dpr=' + window.devicePixelRatio"));
  await evalJs("document.getElementById('splash-btn').click()");
  await sleep(300);
  console.log("splash off:", await evalJs("NOVA_FOX3.state.splash") === false);

  // ---- (a1) mouse gesture ----
  await evalJs(`(() => { window.__mv = [];
    document.addEventListener('mousemove', (e) => {
      if (window.__mv.length < 400) window.__mv.push({x: e.clientX, y: e.clientY, mx: e.movementX, my: e.movementY});
    }); return true; })()`);
  console.log("pointerLock before any click:", await evalJs("String(document.pointerLockElement)"));
  await mouse("mousePressed", 400, 300, "left", 1);
  await sleep(300);
  console.log("pointerLock after left press on canvas area:", await evalJs("String(document.pointerLockElement)"));
  await mouse("mouseReleased", 400, 300, "left", 0);
  await sleep(300);
  const triVerts = [[300, 420], [460, 220], [620, 420], [300, 420]];
  const tri = [];
  for (let v = 0; v < triVerts.length - 1; v++) {
    const [x0, y0] = triVerts[v], [x1, y1] = triVerts[v + 1];
    for (let i = 0; i < 14; i++) tri.push([x0 + (x1 - x0) * (i / 14), y0 + (y1 - y0) * (i / 14)]);
  }
  tri.push(triVerts[triVerts.length - 1]);
  console.log("classifyStroke(harness tri pts):",
    await evalJs(`NOVA_FOX3.classifyStroke(${JSON.stringify(tri.map(([x, y]) => ({ x, y })))} )`));
  await evalJs("window.__mv = []");
  await mouse("mousePressed", tri[0][0], tri[0][1], "right", 2);
  for (const [x, y] of tri.slice(1)) { await mouse("mouseMoved", x, y, "none", 2); await sleep(16); }
  await mouse("mouseReleased", tri[tri.length - 1][0], tri[tri.length - 1][1], "right", 0);
  await sleep(400);
  console.log("A1 harness-paced draw: rift =", await evalJs("!!NOVA_FOX3.state.rift"),
    " gestureUsed =", await evalJs("NOVA_FOX3.state.gestureUsed"),
    " mousemoves seen =", await evalJs("window.__mv.length"),
    " first moves =", JSON.stringify(await evalJs("window.__mv.slice(0,4)")));
  // slower, denser draw
  await evalJs("window.__mv = []");
  const tri2 = [];
  for (let v = 0; v < triVerts.length - 1; v++) {
    const [x0, y0] = triVerts[v], [x1, y1] = triVerts[v + 1];
    for (let i = 0; i < 28; i++) tri2.push([x0 + (x1 - x0) * (i / 28), y0 + (y1 - y0) * (i / 28)]);
  }
  tri2.push(triVerts[triVerts.length - 1]);
  await mouse("mousePressed", tri2[0][0], tri2[0][1], "right", 2);
  for (const [x, y] of tri2.slice(1)) { await mouse("mouseMoved", x, y, "none", 2); await sleep(50); }
  await mouse("mouseReleased", tri2[tri2.length - 1][0], tri2[tri2.length - 1][1], "right", 0);
  await sleep(400);
  console.log("A1 slow draw: rift =", await evalJs("!!NOVA_FOX3.state.rift"),
    " gestureUsed =", await evalJs("NOVA_FOX3.state.gestureUsed"),
    " mousemoves seen =", await evalJs("window.__mv.length"));

  // ---- (a2) touch ----
  await send("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 });
  await evalJs("NOVA_FOX3.teleportTo(9, 9)");
  await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
  await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded");
  const cc = await evalJs(`(() => { const r = document.querySelector('#stage canvas').getBoundingClientRect();
    return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }; })()`);
  console.log("canvas centre:", JSON.stringify(cc),
    " elementFromPoint:", await evalJs(`(() => { const el = document.elementFromPoint(${cc.x}, ${cc.y});
      return el ? (el.tagName + '#' + (el.id || '') + '.' + (el.className || '')) : 'null'; })()`));
  await touchEv("touchStart", [[cc.x, cc.y]]); await touchEv("touchEnd", []);
  await sleep(300);
  console.log("touch controls raised:", await evalJs("NOVA_FOX3.touchState().touch"));
  const yaw0 = await evalJs("NOVA_FOX3.state.yaw");
  await touchEv("touchStart", [[cc.x, cc.y]]);
  await touchEv("touchMove", [[cc.x - 60, cc.y]]);
  await touchEv("touchMove", [[cc.x - 130, cc.y]]);
  await touchEv("touchEnd", []);
  console.log("A2 harness drag: yaw", yaw0, "->", await evalJs("NOVA_FOX3.state.yaw"));
  const yaw1 = await evalJs("NOVA_FOX3.state.yaw");
  await touchEv("touchStart", [[cc.x, cc.y]]);
  for (let i = 1; i <= 10; i++) { await touchEv("touchMove", [[Math.round(cc.x - i * 13), cc.y]]); await sleep(50); }
  await touchEv("touchEnd", []);
  console.log("A2 stepped drag: yaw", yaw1, "->", await evalJs("NOVA_FOX3.state.yaw"));
  const jumped0 = await evalJs("NOVA_FOX3.state.jumped");
  const jc = await evalJs(`(() => { const r = document.getElementById('t-jump').getBoundingClientRect();
    return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }; })()`);
  await touchEv("touchStart", [[jc.x, jc.y]]); await sleep(60); await touchEv("touchEnd", []);
  console.log("A2 tap jump: jumped", jumped0, "->", await evalJs("NOVA_FOX3.state.jumped"),
    " (after 300ms)");
  await sleep(700);
  console.log("A2 tap jump +700ms: jumped ->", await evalJs("NOVA_FOX3.state.jumped"));

  // ---- (b) idea flush accounting ----
  await evalJs("NOVA_FOX3.ideaToggle(true)");
  await sleep(200);
  await evalJs(`(() => {
    window.__ideaNet = { inserts: [], selects: [] };
    window.__ideaScroll = "";
    const IDEA_COORD = "1.1.1/1.1.6/1.1.1";
    window.fetch = (url, opts = {}) => {
      const u = String(url);
      const ok = (body) => Promise.resolve(new Response(body, { status: 200 }));
      if (u.includes("/api/v2/version")) return ok("{}");
      const c = new URL(u).searchParams.get("c");
      if (u.includes("/api/v2/select")) { window.__ideaNet.selects.push(c);
        return ok(c === IDEA_COORD ? window.__ideaScroll : ""); }
      if (u.includes("/api/v2/insert")) {
        window.__ideaNet.inserts.push({ coord: c, body: String(opts.body || "") });
        if (c === IDEA_COORD) window.__ideaScroll += String(opts.body || "") + "\\n";
        return ok("");
      }
      return ok("");
    };
    return true;
  })()`);
  console.log("B hasToken:", await evalJs("NOVA_FOX3.hasToken()"),
    " BACKEND.online:", await evalJs("NOVA_FOX3.BACKEND.online"));
  await evalJs("document.getElementById('idea-title').value = 'a bridge of bells'");
  await evalJs("document.getElementById('idea-body').value = 'so the dark water can be crossed by sound'");
  await evalJs("document.getElementById('btn-idea-tell').click()");
  await sleep(400);
  console.log("B queued signed-out:", await evalJs("NOVA_FOX3.ideaState().queued"));
  await evalJs("localStorage.setItem('nova-phox-token', JSON.stringify('e2e-door-token'))");
  await evalJs("NOVA_FOX3.backendFlush()");
  console.log("B after ONE backendFlush: idea inserts =",
    await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.6/1.1.1').length"),
    " log inserts =", await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.1/1.1.1').length"),
    " total inserts =", await evalJs("window.__ideaNet.inserts.length"),
    " queued =", await evalJs("NOVA_FOX3.ideaState().queued"),
    " online =", await evalJs("NOVA_FOX3.BACKEND.online"));
} catch (e) {
  console.log("PROBE ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
