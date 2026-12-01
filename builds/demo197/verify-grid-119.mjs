#!/usr/bin/env node
// grid119.mjs — F-GAME-119 GRID driver (EE 1725 scope correction:
// "just make it playable at any reasonable resolution" — Will).
// Runs the built page at every grid point and measures the fixture's
// invariants: zero control/HUD intersections, no desktop extras
// cluster on touch, status text readable and never under buttons,
// drive + menu exit by the presented input alone.
// Usage: node grid119.mjs <treeDir> <outDir>
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { readFileSync, existsSync, statSync, writeFileSync, mkdirSync, mkdtempSync } from "node:fs";
import { join, extname } from "node:path";
import { tmpdir } from "node:os";
const DIR = process.argv[2];
const OUT = process.argv[3] || "/tmp/grid119-out";
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
mkdirSync(OUT, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const UA_MOB = "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.6478.122 Mobile Safari/537.36";
const UA_DESK = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.6478.122 Safari/537.36";
const MIME = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript", ".json": "application/json", ".wasm": "application/wasm", ".png": "image/png", ".jpg": "image/jpeg", ".mp3": "audio/mpeg", ".ogg": "audio/ogg", ".wav": "audio/wav", ".woff2": "font/woff2", ".css": "text/css", ".svg": "image/svg+xml", ".phext": "text/plain" };
const srv = createServer((req, res) => { try { let p = decodeURIComponent(new URL(req.url, "http://x").pathname); if (p === "/") p = "/index.html"; const fp = join(DIR, p); if (!fp.startsWith(DIR) || !existsSync(fp) || !statSync(fp).isFile()) { res.writeHead(404); return res.end("nf"); } res.writeHead(200, { "content-type": MIME[extname(fp)] || "application/octet-stream", "cache-control": "no-store" }); res.end(readFileSync(fp)); } catch (e) { res.writeHead(500); res.end(String(e)); } });
const httpPort = await new Promise((res) => srv.listen(0, "127.0.0.1", () => res(srv.address().port)));
let seq = 0; const pend = new Map(); let ws;
async function send(method, params = {}, timeoutMs = 60000) { const i = ++seq; return new Promise((res, rej) => { const tm = setTimeout(() => { pend.delete(i); rej(new Error("CDP timeout " + method)); }, timeoutMs); pend.set(i, (m) => { clearTimeout(tm); m.error ? rej(new Error(method + ": " + m.error.message)) : res(m.result); }); ws.send(JSON.stringify({ id: i, method, params })); }); }
async function ev(expr) { const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true }); if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text)); return r.result.value; }
async function click(x, y) { await send("Input.dispatchMouseEvent", { type: "mousePressed", x, y, button: "left", clickCount: 1 }); await sleep(70); await send("Input.dispatchMouseEvent", { type: "mouseReleased", x, y, button: "left", clickCount: 1 }); await sleep(200); }
async function clickSelector(sel) { const r = await ev(`(() => { const el = document.querySelector(${JSON.stringify(sel)}); if (!el) return null; const b = el.getBoundingClientRect(); return { x: b.x + b.width / 2, y: b.y + b.height / 2 }; })()`); if (!r) throw new Error("not found " + sel); await click(r.x, r.y); return r; }
async function touchTap(x, y) { await send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [{ x, y, id: 1 }] }); await sleep(90); await send("Input.dispatchTouchEvent", { type: "touchEnd", touchPoints: [] }); await sleep(300); }
async function shot(name) { const r = await send("Page.captureScreenshot", { format: "png" }); writeFileSync(join(OUT, name), Buffer.from(r.data, "base64")); }
const GEOM = `(() => {
  const ids = ["topleft","portrait","hearts","hpnum","realmname","topcenter","titlerow","realm-big","ee-line","objective","topright","questline","scoreline","invline","help","touchui","touchbtns","stick","guide","instrument","bottomright","menu","board"];
  const o = {};
  for (const id of ids) { const el = document.getElementById(id); if (!el) { o[id] = null; continue; } const b = el.getBoundingClientRect(); o[id] = { id, display: getComputedStyle(el).display, x: Math.round(b.x), y: Math.round(b.y), w: Math.round(b.width), h: Math.round(b.height), right: Math.round(b.right), bottom: Math.round(b.bottom) }; }
  const inter = (a, b) => { if (!a || !b || a.display === "none" || b.display === "none" || !a.w || !b.w) return 0; const x = Math.max(0, Math.min(a.right, b.right) - Math.max(a.x, b.x)); const y = Math.max(0, Math.min(a.bottom, b.bottom) - Math.max(a.y, b.y)); return x * y; };
  const pairs = [["realm-big","hearts"],["realm-big","hpnum"],["realm-big","ee-line"],["hearts","ee-line"],["hearts","objective"],["hpnum","objective"],["realmname","objective"],["realmname","ee-line"],["ee-line","objective"],["topleft","topcenter"],["topleft","topright"],["topcenter","topright"],["topleft","touchbtns"],["topcenter","touchbtns"],["topright","touchbtns"],["topright","stick"],["topright","bottomright"],["touchbtns","guide"],["stick","guide"],["touchbtns","instrument"],["touchbtns","bottomright"],["stick","instrument"],["stick","bottomright"],["bottomright","guide"],["bottomright","instrument"],["guide","instrument"],["guide","touchbtns"]];
  o.overlaps = {}; for (const [a,b] of pairs) o.overlaps[a+"_"+b] = inter(o[a], o[b]);
  return o;
})()`;
const GRID = [
  { W: 390, H: 844, coarse: true, name: "390x844-portrait-phone" },
  { W: 844, H: 390, coarse: true, name: "844x390-landscape-phone" },
  { W: 915, H: 412, coarse: true, name: "915x412-landscape-phone-lg" },
  { W: 768, H: 1024, coarse: true, name: "768x1024-tablet-portrait" },
  { W: 1024, H: 768, coarse: true, name: "1024x768-tablet-landscape" },
  { W: 1024, H: 640, coarse: false, name: "1024x640-small-window" },
  { W: 1280, H: 720, coarse: false, name: "1280x720-laptop" },
  { W: 1920, H: 1080, coarse: false, name: "1920x1080-desktop" },
];
async function run(pt) {
  const out = { point: pt.name, W: pt.W, H: pt.H, coarse: pt.coarse, legs: {} };
  const port = 9300 + Math.floor(Math.random() * 600);
  const profile = mkdtempSync(join(tmpdir(), "nfg119-"));
  const chrome = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage", "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required", "--allow-file-access-from-files", `--window-size=${pt.W},${pt.H}`, `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, "about:blank"], { stdio: ["ignore", "ignore", "ignore"] });
  try {
    let tabs = null;
    for (let i = 0; i < 60; i++) { try { tabs = await (await fetch(`http://127.0.0.1:${port}/json`)).json(); break; } catch { await sleep(250); } }
    ws = new WebSocket(tabs.find((t) => t.type === "page").webSocketDebuggerUrl);
    await new Promise((r) => (ws.onopen = r));
    ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && pend.has(d.id)) { pend.get(d.id)(d); pend.delete(d.id); } };
    await send("Runtime.enable"); await send("Page.enable");
    await send("Emulation.setDeviceMetricsOverride", { width: pt.W, height: pt.H, deviceScaleFactor: pt.coarse ? 2 : 1, mobile: pt.coarse });
    await send("Emulation.setUserAgentOverride", { userAgent: pt.coarse ? UA_MOB : UA_DESK });
    if (pt.coarse) await send("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 });
    await send("Page.navigate", { url: `http://127.0.0.1:${httpPort}/index.html` });
    let ok = false;
    for (let i = 0; i < 240; i++) { await sleep(500); try { if (await ev("!!(window.NOVA_FOX3 && NOVA_FOX3.foxPos)")) { ok = true; break; } } catch {} }
    if (!ok) throw new Error("no game at " + pt.name);
    await sleep(1500);
    out.touchEnv = await ev(`({ maxTouchPoints: navigator.maxTouchPoints, coarse: matchMedia("(pointer: coarse)").matches })`);
    const ap = await ev(`(() => { const el = document.getElementById("authprompt"); return el ? getComputedStyle(el).display : "absent"; })()`);
    if (ap === "block") { await clickSelector("#btn-auth-dismiss"); await sleep(450); }
    await clickSelector("#splash-btn"); await sleep(1000);
    if (await ev("!!NOVA_FOX3.state.splash")) { await send("Input.dispatchKeyEvent", { type: "keyDown", code: "Enter", key: "Enter", windowsVirtualKeyCode: 13 }); await sleep(60); await send("Input.dispatchKeyEvent", { type: "keyUp", code: "Enter", key: "Enter", windowsVirtualKeyCode: 13 }); await sleep(900); }
    if (await ev("!!NOVA_FOX3.state.introOpen")) { await send("Input.dispatchKeyEvent", { type: "keyDown", code: "Escape", key: "Escape", windowsVirtualKeyCode: 27 }); await sleep(60); await send("Input.dispatchKeyEvent", { type: "keyUp", code: "Escape", key: "Escape", windowsVirtualKeyCode: 27 }); await sleep(600); }
    const ex0 = await ev("NOVA_FOX3.extrasState ? NOVA_FOX3.extrasState() : document.body.classList.contains('extras')");
    if (!ex0) { await ev("document.getElementById('btn-extras').click()"); await sleep(700); }
    out.extras = await ev("document.body.classList.contains('extras')");
    if (!out.extras) throw new Error("extras failed to turn on at " + pt.name);
    await sleep(600);
    // ---- presentation measurements
    out.helpDisplay = await ev(`(() => { const el = document.getElementById("help"); return el ? getComputedStyle(el).display : "absent"; })()`);
    out.padKeyDisplay = await ev(`(() => { const el = document.querySelector(".notepad .key"); return el ? getComputedStyle(el).display : "absent"; })()`);
    out.toprightMeas = await ev(`(() => { const b = document.getElementById("topright"); return { scrollW: b.scrollWidth, clientW: b.clientWidth, overX: b.scrollWidth - b.clientWidth }; })()`);
    out.hud = await ev(GEOM);
    await shot(`grid-hud-${pt.name}.png`);
    // ---- leg evaluation: presentation
    const badPairs = Object.entries(out.hud.overlaps).filter(([, v]) => v > 0);
    out.legs.L1_zeroIntersections = { pass: badPairs.length === 0, badPairs: Object.fromEntries(badPairs) };
    if (pt.coarse) {
      out.legs.L2_noDesktopExtrasOnTouch = { pass: out.helpDisplay === "none" && out.padKeyDisplay === "none" && (out.hud.bottomright ? out.hud.bottomright.h <= 64 : true), help: out.helpDisplay, padKey: out.padKeyDisplay, bottomrightH: out.hud.bottomright && out.hud.bottomright.h };
    } else {
      out.legs.L2_desktopEquivalents = { pass: true, note: "fine pointer: desktop presentation expected" };
    }
    const obj = out.hud.objective;
    out.legs.L3_textReadable = { pass: out.toprightMeas.overX <= 1 && out.hud.overlaps["topright_touchbtns"] === 0 && out.hud.overlaps["topright_stick"] === 0 && out.hud.overlaps["ee-line_objective"] === 0 && (!obj || obj.display === "none" || (obj.x >= 0 && obj.right <= pt.W)), toprightOverX: out.toprightMeas.overX, objectiveRect: obj };
    // ---- drive
    const p0 = await ev("NOVA_FOX3.foxPos()");
    if (pt.coarse) {
      const stick = await ev(`(() => { const el = document.getElementById("stick"); const b = el.getBoundingClientRect(); return { x: Math.round(b.x + b.width/2), y: Math.round(b.y + b.height/2) }; })()`);
      await send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [{ x: stick.x, y: stick.y, id: 7 }] });
      await sleep(150);
      for (let k = 1; k <= 5; k++) { await send("Input.dispatchTouchEvent", { type: "touchMove", touchPoints: [{ x: stick.x, y: stick.y - k * 9, id: 7 }] }); await sleep(130); }
      await sleep(1600);
      await send("Input.dispatchTouchEvent", { type: "touchEnd", touchPoints: [] });
      await sleep(300);
    } else {
      await send("Input.dispatchKeyEvent", { type: "keyDown", code: "KeyW", key: "w", windowsVirtualKeyCode: 87 });
      await sleep(1900);
      await send("Input.dispatchKeyEvent", { type: "keyUp", code: "KeyW", key: "w", windowsVirtualKeyCode: 87 });
      await sleep(300);
    }
    const p1 = await ev("NOVA_FOX3.foxPos()");
    const dist = Math.round(Math.hypot(p1.x - p0.x, p1.z - p0.z) * 10) / 10;
    // ---- menu open + exit by the presented input
    if (pt.coarse) {
      const bm = await ev(`(() => { const el = document.getElementById("btn-menu"); let b = el.getBoundingClientRect(); if (b.left < 0 || b.right > innerWidth || b.top < 0 || b.bottom > innerHeight) { el.scrollIntoView({ block: "nearest", inline: "center" }); b = el.getBoundingClientRect(); } return { x: Math.round(b.x + b.width/2), y: Math.round(b.y + b.height/2) }; })()`);
      await touchTap(bm.x, bm.y); await sleep(800);
    } else {
      await send("Input.dispatchKeyEvent", { type: "keyDown", code: "Escape", key: "Escape", windowsVirtualKeyCode: 27 });
      await sleep(60);
      await send("Input.dispatchKeyEvent", { type: "keyUp", code: "Escape", key: "Escape", windowsVirtualKeyCode: 27 });
      await sleep(800);
    }
    out.menuDisplay = await ev(`(() => { const el = document.getElementById("menu"); return el ? getComputedStyle(el).display : "absent"; })()`);
    out.menuInfo = await ev(`(() => { const m = document.getElementById("menu"); const b = m.getBoundingClientRect(); const mc = document.getElementById("menu-close"); const c = mc.getBoundingClientRect(); const cx = c.x + c.width/2, cy = c.y + c.height/2; const topEl = document.elementFromPoint(cx, cy); const hitClose = !!topEl && (topEl === mc || mc.contains(topEl)); return { rect: { x: Math.round(b.x), y: Math.round(b.y), w: Math.round(b.width), h: Math.round(b.height), right: Math.round(b.right), bottom: Math.round(b.bottom) }, inViewport: b.left >= -1 && b.top >= -1 && b.right <= innerWidth + 1 && b.bottom <= innerHeight + 1, scrollW: m.scrollWidth, clientW: m.clientWidth, overX: m.scrollWidth - m.clientWidth, closeRect: { x: Math.round(cx), y: Math.round(cy) }, closeOnScreen: c.top >= b.top && c.bottom <= b.bottom && c.left >= b.left && c.right <= b.right && hitClose, hitClose }; })()`);
    await shot(`grid-menu-${pt.name}.png`);
    if (pt.coarse) { await touchTap(out.menuInfo.closeRect.x, out.menuInfo.closeRect.y); } else { await click(out.menuInfo.closeRect.x, out.menuInfo.closeRect.y); }
    await sleep(700);
    out.menuAfterClose = await ev(`(() => { const el = document.getElementById("menu"); return el ? getComputedStyle(el).display : "absent"; })()`);
    out.legs.L4_driveAndMenuExit = { pass: dist >= 1.0 && out.menuDisplay !== "none" && out.menuInfo.inViewport && out.menuInfo.overX <= 1 && out.menuInfo.closeOnScreen && out.menuAfterClose === "none", dist, menuDisplay: out.menuDisplay, menuInViewport: out.menuInfo.inViewport, menuOverX: out.menuInfo.overX, closeOnScreen: out.menuInfo.closeOnScreen, afterClose: out.menuAfterClose };
    // ---- board fit
    const bk = await ev("(NOVA_FOX3.bindings() || {}).board || 'KeyB'");
    await send("Input.dispatchKeyEvent", { type: "keyDown", code: bk, key: bk.startsWith("Key") ? bk.slice(3).toLowerCase() : bk, windowsVirtualKeyCode: 66 });
    await sleep(70);
    await send("Input.dispatchKeyEvent", { type: "keyUp", code: bk, key: bk.startsWith("Key") ? bk.slice(3).toLowerCase() : bk, windowsVirtualKeyCode: 66 });
    await sleep(900);
    out.boardMeas = await ev(`(() => { const b = document.getElementById("board"); const r = b.getBoundingClientRect(); return { display: getComputedStyle(b).display, scrollW: b.scrollWidth, clientW: b.clientWidth, overX: b.scrollWidth - b.clientWidth, inViewport: r.left >= -1 && r.top >= -1 && r.right <= innerWidth + 1 && r.bottom <= innerHeight + 1 }; })()`);
    out.legs.L5_boardFits = { pass: out.boardMeas.display !== "none" && out.boardMeas.overX <= 1 && out.boardMeas.inViewport, board: out.boardMeas };
    await send("Input.dispatchKeyEvent", { type: "keyDown", code: bk, key: bk.startsWith("Key") ? bk.slice(3).toLowerCase() : bk, windowsVirtualKeyCode: 66 });
    await sleep(70);
    await send("Input.dispatchKeyEvent", { type: "keyUp", code: bk, key: bk.startsWith("Key") ? bk.slice(3).toLowerCase() : bk, windowsVirtualKeyCode: 66 });
    await sleep(400);
    const fails = Object.entries(out.legs).filter(([, v]) => !v.pass).map(([k]) => k);
    out.verdict = fails.length ? "FAIL " + fails.join(",") : "PASS";
    console.log("GRID " + pt.name + " " + out.verdict);
  } catch (e) {
    out.verdict = "ERROR " + e.message;
    console.log("GRID " + pt.name + " ERROR " + e.message);
  } finally { try { ws && ws.close(); } catch {} try { chrome.kill(); } catch {} }
  writeFileSync(join(OUT, `grid-report-${pt.name}.json`), JSON.stringify(out, null, 1));
  return out;
}
const results = [];
for (const pt of GRID) results.push(await run(pt));
writeFileSync(join(OUT, "grid-summary.json"), JSON.stringify(results.map(r => ({ point: r.point, verdict: r.verdict, legs: Object.fromEntries(Object.entries(r.legs || {}).map(([k, v]) => [k, v.pass])) })), null, 1));
console.log("GRID ALL DONE");
srv.close();
