#!/usr/bin/env node
// verify-119.mjs — INDEPENDENT verifier for F-GAME-119 on demo155.
// Fresh measurements: HUD overlaps, #help display (extras ON), board
// horizontal overflow, menu row heights + exit row position, touch-only
// drive (stick drag, jump tap, menu open AND close by tap).
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { readFileSync, existsSync, statSync, writeFileSync, mkdirSync, mkdtempSync } from "node:fs";
import { join, extname } from "node:path";
import { tmpdir } from "node:os";
const DIR = "/home/wbic16/nf-mobile-wt/builds/demo155";
const OUT = "/home/wbic16/nf-mobile-diag/verify-shots";
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
mkdirSync(OUT, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const UA = "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.6478.122 Mobile Safari/537.36";
const MIME = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript", ".json": "application/json", ".wasm": "application/wasm", ".png": "image/png", ".jpg": "image/jpeg", ".mp3": "audio/mpeg", ".ogg": "audio/ogg", ".wav": "audio/wav", ".woff2": "font/woff2", ".css": "text/css", ".svg": "image/svg+xml", ".phext": "text/plain" };
const srv = createServer((req, res) => { try { let p = decodeURIComponent(new URL(req.url, "http://x").pathname); if (p === "/") p = "/index.html"; const fp = join(DIR, p); if (!fp.startsWith(DIR) || !existsSync(fp) || !statSync(fp).isFile()) { res.writeHead(404); return res.end("nf"); } res.writeHead(200, { "content-type": MIME[extname(fp)] || "application/octet-stream", "cache-control": "no-store" }); res.end(readFileSync(fp)); } catch (e) { res.writeHead(500); res.end(String(e)); } });
const httpPort = await new Promise((res) => srv.listen(0, "127.0.0.1", () => res(srv.address().port)));
let seq = 0; const pend = new Map(); let ws;
async function send(method, params = {}, timeoutMs = 60000) { const i = ++seq; return new Promise((res, rej) => { const tm = setTimeout(() => { pend.delete(i); rej(new Error("CDP timeout " + method)); }, timeoutMs); pend.set(i, (m) => { clearTimeout(tm); m.error ? rej(new Error(method + ": " + m.error.message)) : res(m.result); }); ws.send(JSON.stringify({ id: i, method, params })); }); }
async function ev(expr) { const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true }); if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text)); return r.result.value; }
async function click(x, y) { await send("Input.dispatchMouseEvent", { type: "mousePressed", x, y, button: "left", clickCount: 1 }); await sleep(70); await send("Input.dispatchMouseEvent", { type: "mouseReleased", x, y, button: "left", clickCount: 1 }); await sleep(200); }
async function clickSelector(sel) { const r = await ev(`(() => { const el = document.querySelector(${JSON.stringify(sel)}); if (!el) return null; const b = el.getBoundingClientRect(); return { x: b.x + b.width / 2, y: b.y + b.height / 2 }; })()`); if (!r) throw new Error("not found " + sel); await click(r.x, r.y); return r; }
async function touchTap(x, y) { await send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [{ x, y, id: 1 }] }); await sleep(90); await send("Input.dispatchTouchEvent", { type: "touchEnd", touchPoints: [] }); await sleep(300); }
async function shot(name) { const r = await send("Page.captureScreenshot", { format: "png" }); writeFileSync(join(OUT, name), Buffer.from(r.data, "base64")); console.log("SHOT " + name); }
const GEOM = `(() => {
  const ids = ["topleft","portrait","hearts","hpnum","realmname","topcenter","titlerow","realm-big","ee-line","objective","topright","help","touchbtns","stick","guide","instrument","bottomright","bottombar","menu","menu-close","board"];
  const o = {};
  for (const id of ids) { const el = document.getElementById(id); if (!el) { o[id] = null; continue; } const b = el.getBoundingClientRect(); o[id] = { id, display: getComputedStyle(el).display, x: Math.round(b.x), y: Math.round(b.y), w: Math.round(b.width), h: Math.round(b.height), right: Math.round(b.right), bottom: Math.round(b.bottom) }; }
  const inter = (a, b) => { if (!a || !b || a.display === "none" || b.display === "none" || !a.w || !b.w) return 0; const x = Math.max(0, Math.min(a.right, b.right) - Math.max(a.x, b.x)); const y = Math.max(0, Math.min(a.bottom, b.bottom) - Math.max(a.y, b.y)); return x * y; };
  const pairs = [["realm-big","hearts"],["realm-big","hpnum"],["realm-big","ee-line"],["hearts","ee-line"],["hearts","objective"],["hpnum","objective"],["realmname","objective"],["realmname","ee-line"],["topleft","topcenter"],["topleft","topright"],["topcenter","topright"],["touchbtns","topright"],["touchbtns","guide"],["stick","guide"],["touchbtns","instrument"],["bottomright","guide"],["bottomright","instrument"]];
  o.overlaps = {}; for (const [a,b] of pairs) o.overlaps[a+"_"+b] = inter(o[a], o[b]);
  return o;
})()`;
async function run(W, H) {
  const tag = String(W); const out = { viewport: { W, H } };
  const port = 9300 + Math.floor(Math.random() * 600);
  const profile = mkdtempSync(join(tmpdir(), "nfv119-"));
  const chrome = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage", "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required", "--allow-file-access-from-files", `--window-size=${W},${H}`, `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, "about:blank"], { stdio: ["ignore", "ignore", "ignore"] });
  try {
    let tabs = null;
    for (let i = 0; i < 60; i++) { try { tabs = await (await fetch(`http://127.0.0.1:${port}/json`)).json(); break; } catch { await sleep(250); } }
    ws = new WebSocket(tabs.find((t) => t.type === "page").webSocketDebuggerUrl);
    await new Promise((r) => (ws.onopen = r));
    ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && pend.has(d.id)) { pend.get(d.id)(d); pend.delete(d.id); } };
    await send("Runtime.enable"); await send("Page.enable");
    await send("Emulation.setDeviceMetricsOverride", { width: W, height: H, deviceScaleFactor: 2, mobile: true });
    await send("Emulation.setUserAgentOverride", { userAgent: UA });
    await send("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 });
    await send("Page.navigate", { url: `http://127.0.0.1:${httpPort}/index.html` });
    let ok = false;
    for (let i = 0; i < 240; i++) { await sleep(500); try { if (await ev("!!(window.NOVA_FOX3 && NOVA_FOX3.foxPos)")) { ok = true; break; } } catch {} }
    if (!ok) throw new Error("no game at " + tag);
    await sleep(1500);
    out.touchEnv = await ev(`({ maxTouchPoints: navigator.maxTouchPoints, coarse: matchMedia("(pointer: coarse)").matches, ua: navigator.userAgent })`);
    const ap = await ev(`(() => { const el = document.getElementById("authprompt"); return el ? getComputedStyle(el).display : "absent"; })()`);
    if (ap === "block") { await clickSelector("#btn-auth-dismiss"); await sleep(450); }
    await clickSelector("#splash-btn"); await sleep(1000);
    if (await ev("!!NOVA_FOX3.state.splash")) { await send("Input.dispatchKeyEvent", { type: "keyDown", code: "Enter", key: "Enter", windowsVirtualKeyCode: 13 }); await sleep(60); await send("Input.dispatchKeyEvent", { type: "keyUp", code: "Enter", key: "Enter", windowsVirtualKeyCode: 13 }); await sleep(900); }
    if (await ev("!!NOVA_FOX3.state.introOpen")) { await send("Input.dispatchKeyEvent", { type: "keyDown", code: "Escape", key: "Escape", windowsVirtualKeyCode: 27 }); await sleep(60); await send("Input.dispatchKeyEvent", { type: "keyUp", code: "Escape", key: "Escape", windowsVirtualKeyCode: 27 }); await sleep(600); }
    out.entered = await ev("({splash: !!NOVA_FOX3.state.splash, introOpen: !!NOVA_FOX3.state.introOpen, realm: NOVA_FOX3.state.realm, hp: NOVA_FOX3.state.hp})");
    // extras ON through the game's own toggle (Will's surface).
    // NOTE: #btn-extras sits in the phone layout's horizontally scrolling
    // #bottomright row and its centre can be off-viewport, so a coordinate
    // click misses it (first verifier run: extras stayed off, realm-big
    // display:none — that run was vacuous for legs 1-2 and is superseded).
    // Invoke the button's own click handler directly — same handler, same
    // state path (state.extras + body.extras + saveCtlPrefs).
    const ex0 = await ev("NOVA_FOX3.extrasState ? NOVA_FOX3.extrasState() : document.body.classList.contains('extras')");
    out.extrasBefore = ex0;
    if (!ex0) { await ev("document.getElementById('btn-extras').click()"); await sleep(700); }
    out.extras = await ev("document.body.classList.contains('extras')");
    out.extrasState = await ev("NOVA_FOX3.extrasState()");
    if (!out.extras) throw new Error("extras failed to turn on at " + tag);
    await sleep(600);
    out.helpDisplayExtrasOn = await ev(`(() => { const el = document.getElementById("help"); return el ? getComputedStyle(el).display : "absent"; })()`);
    out.hud = await ev(GEOM);
    await shot(`verify-hud-${tag}.png`);
    // --- touch-only: stick drag
    const stick = await ev(`(() => { const el = document.getElementById("stick"); const b = el.getBoundingClientRect(); return { x: Math.round(b.x + b.width/2), y: Math.round(b.y + b.height/2), w: Math.round(b.width), h: Math.round(b.height) }; })()`);
    out.stick = stick;
    const p0 = await ev("NOVA_FOX3.foxPos()");
    await send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [{ x: stick.x, y: stick.y, id: 7 }] });
    await sleep(150);
    for (let k = 1; k <= 5; k++) { await send("Input.dispatchTouchEvent", { type: "touchMove", touchPoints: [{ x: stick.x, y: stick.y - k * 9, id: 7 }] }); await sleep(130); }
    await sleep(1600);
    const pMid = await ev("NOVA_FOX3.foxPos()");
    await send("Input.dispatchTouchEvent", { type: "touchEnd", touchPoints: [] });
    await sleep(300);
    out.stickMove = { from: p0, to: pMid, dist: Math.round(Math.hypot(pMid.x - p0.x, pMid.z - p0.z) * 10) / 10 };
    // --- touch-only: jump verb tap
    const jump = await ev(`(() => { const el = document.getElementById("t-jump"); const b = el.getBoundingClientRect(); return { x: Math.round(b.x + b.width/2), y: Math.round(b.y + b.height/2), bx: Math.round(b.x), by: Math.round(b.y), w: Math.round(b.width), h: Math.round(b.height) }; })()`);
    const y0 = (await ev("NOVA_FOX3.foxPos()")).y;
    await touchTap(jump.x, jump.y);
    let yMax = y0;
    for (let k = 0; k < 8; k++) { await sleep(110); const y = (await ev("NOVA_FOX3.foxPos()")).y; if (y > yMax) yMax = y; }
    out.jumpTap = { btn: jump, y0: Math.round(y0 * 100) / 100, yMax: Math.round(yMax * 100) / 100, rose: yMax > y0 + 0.15 };
    // --- touch-only: menu open by tap on #btn-menu
    const bm = await ev(`(() => { const el = document.getElementById("btn-menu"); const b = el.getBoundingClientRect(); return { x: Math.round(b.x + b.width/2), y: Math.round(b.y + b.height/2) }; })()`);
    await touchTap(bm.x, bm.y); await sleep(800);
    out.menuDisplayAfterTap = await ev(`(() => { const el = document.getElementById("menu"); return el ? getComputedStyle(el).display : "absent"; })()`);
    out.menuGeom = await ev(GEOM);
    out.menuItems = await ev(`(() => { const m = document.getElementById("menu"); const rows = [...m.querySelectorAll(".menuitem")].map(r => Math.round(r.getBoundingClientRect().height)); const mc = document.getElementById("menu-close"); const b = mc.getBoundingClientRect(); return { scrollH: m.scrollHeight, clientH: m.clientHeight, rows, closeRect: { x: Math.round(b.x + b.width/2), y: Math.round(b.y + b.height/2), bx: Math.round(b.x), by: Math.round(b.y), w: Math.round(b.width), h: Math.round(b.height), right: Math.round(b.right), bottom: Math.round(b.bottom), text: mc.textContent.trim() }, closeOnScreen: b.top >= 0 && b.bottom <= innerHeight && b.left >= 0 && b.right <= innerWidth }; })()`);
    await shot(`verify-menu-${tag}.png`);
    // --- touch-only: menu CLOSE by tapping its back row (#menu-close)
    const cr = out.menuItems.closeRect;
    await touchTap(cr.x, cr.y); await sleep(700);
    out.menuDisplayAfterCloseTap = await ev(`(() => { const el = document.getElementById("menu"); return el ? getComputedStyle(el).display : "absent"; })()`);
    // --- board: open via its bound key (measurement leg, as producer/boardprobe did)
    const bk = await ev("(NOVA_FOX3.bindings() || {}).board || 'KeyB'");
    await send("Input.dispatchKeyEvent", { type: "keyDown", code: bk, key: bk.startsWith("Key") ? bk.slice(3).toLowerCase() : bk, windowsVirtualKeyCode: 66 });
    await sleep(70);
    await send("Input.dispatchKeyEvent", { type: "keyUp", code: bk, key: bk.startsWith("Key") ? bk.slice(3).toLowerCase() : bk, windowsVirtualKeyCode: 66 });
    await sleep(900);
    out.boardDisplay = await ev(`(() => { const el = document.getElementById("board"); return el ? getComputedStyle(el).display : "absent"; })()`);
    out.boardMeas = await ev(`(() => { const b = document.getElementById("board"); const rows = [...b.querySelectorAll(".btnrow")].map(r => r.scrollWidth - r.clientWidth); const key = document.getElementById("eco-key"); return { scrollW: b.scrollWidth, clientW: b.clientWidth, overX: b.scrollWidth - b.clientWidth, scrollH: b.scrollHeight, clientH: b.clientHeight, maxRowOver: rows.length ? Math.max(...rows) : null, ecoKeyW: key ? Math.round(key.getBoundingClientRect().width) : null }; })()`);
    out.boardGeom = await ev(GEOM);
    await shot(`verify-board-${tag}.png`);
    writeFileSync(join(OUT, `verify-report-${tag}.json`), JSON.stringify(out, null, 1));
    console.log("VERIFY " + tag + " " + JSON.stringify({ help: out.helpDisplayExtrasOn, overlaps: out.hud.overlaps, stick: out.stickMove.dist, jump: out.jumpTap, menu: out.menuDisplayAfterTap, menuRows: out.menuItems.rows, closeRect: out.menuItems.closeRect, closeOnScreen: out.menuItems.closeOnScreen, afterClose: out.menuDisplayAfterCloseTap, board: out.boardMeas }));
  } finally { try { ws && ws.close(); } catch {} try { chrome.kill(); } catch {} }
}
await run(390, 844);
await run(360, 800);
srv.close();
console.log("VERIFY ALL DONE");
