#!/usr/bin/env node
// touch2.mjs — F-GAME-119 leg-4 probe: touch-only play at phone viewports.
// Stick drag (move), t-jump tap (verb), btn-menu tap (open menu by touch).
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { readFileSync, existsSync, statSync, writeFileSync, mkdirSync, mkdtempSync } from "node:fs";
import { join, extname } from "node:path";
import { tmpdir } from "node:os";
const DIR = "/home/wbic16/nf-ship-ee1654/builds/demo153";
const OUT = "/home/wbic16/nf-mobile-diag/shots";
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
async function centerOf(sel) { return ev(`(() => { const el = document.querySelector(${JSON.stringify(sel)}); if (!el) return null; const b = el.getBoundingClientRect(); return { x: Math.round(b.x + b.width / 2), y: Math.round(b.y + b.height / 2), w: Math.round(b.width), h: Math.round(b.height) }; })()`); }

async function run(W, H) {
  const tag = String(W); const out = { viewport: tag };
  const port = 9300 + Math.floor(Math.random() * 600);
  const profile = mkdtempSync(join(tmpdir(), "nft2-"));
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
    await sleep(1200);
    const ap = await ev(`(() => { const el = document.getElementById("authprompt"); return el ? getComputedStyle(el).display : "absent"; })()`);
    if (ap === "block") { await clickSelector("#btn-auth-dismiss"); await sleep(450); }
    await clickSelector("#splash-btn"); await sleep(1000);
    let sp = await ev("!!NOVA_FOX3.state.splash");
    if (sp) { await send("Input.dispatchKeyEvent", { type: "keyDown", code: "Enter", key: "Enter", windowsVirtualKeyCode: 13 }); await sleep(60); await send("Input.dispatchKeyEvent", { type: "keyUp", code: "Enter", key: "Enter", windowsVirtualKeyCode: 13 }); await sleep(900); }
    out.entered = await ev("({splash: !!NOVA_FOX3.state.splash, realm: NOVA_FOX3.state.realm})");
    // --- stick drag: push up (forward) for ~1.8s
    const stick = await centerOf("#stick");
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
    // --- verb tap: t-jump, sample fox y for a rise
    const jump = await centerOf("#t-jump");
    const y0 = (await ev("NOVA_FOX3.foxPos()")).y;
    await touchTap(jump.x, jump.y);
    let yMax = y0;
    for (let k = 0; k < 8; k++) { await sleep(110); const y = (await ev("NOVA_FOX3.foxPos()")).y; if (y > yMax) yMax = y; }
    out.jumpTap = { btn: jump, y0: Math.round(y0 * 100) / 100, yMax: Math.round(yMax * 100) / 100, rose: yMax > y0 + 0.15 };
    // --- menu by touch: tap #btn-menu (in #bottomright, inside TOUCH_UI exceptions it is a button)
    const bm = await centerOf("#btn-menu");
    await touchTap(bm.x, bm.y);
    await sleep(700);
    out.menuByTouch = await ev(`(() => { const el = document.getElementById("menu"); return el ? getComputedStyle(el).display : "absent"; })()`);
    // close by touch: tap the menu's own back button if present, else tap btn-menu again
    const back = await ev(`(() => { const els = [...document.querySelectorAll("#menu button, #menu .menuitem")]; const t = els.find(e => /back to the world/i.test(e.textContent || "")); if (!t) return null; const b = t.getBoundingClientRect(); return { x: Math.round(b.x + b.width / 2), y: Math.round(b.y + b.height / 2), text: t.textContent.trim().slice(0, 40) }; })()`);
    out.menuBackBtn = back;
    if (back) { await touchTap(back.x, back.y); await sleep(600); }
    out.menuAfterCloseTap = await ev(`(() => { const el = document.getElementById("menu"); return el ? getComputedStyle(el).display : "absent"; })()`);
    // --- panel internal overflow: open board via its bound key, measure
    const bk = await ev("(NOVA_FOX3.bindings() || {}).board || 'KeyB'");
    await send("Input.dispatchKeyEvent", { type: "keyDown", code: bk, key: bk.startsWith("Key") ? bk.slice(3).toLowerCase() : bk, windowsVirtualKeyCode: 66 });
    await sleep(70);
    await send("Input.dispatchKeyEvent", { type: "keyUp", code: bk, key: bk.startsWith("Key") ? bk.slice(3).toLowerCase() : bk, windowsVirtualKeyCode: 66 });
    await sleep(800);
    out.boardOverflow = await ev(`(() => { const b = document.getElementById("board"); if (!b) return null; const rows = [...b.querySelectorAll(".btnrow")].map(r => ({ sw: r.scrollWidth, cw: r.clientWidth, over: r.scrollWidth - r.clientWidth })); const key = document.getElementById("eco-key"); return { display: getComputedStyle(b).display, scrollW: b.scrollWidth, clientW: b.clientWidth, scrollH: b.scrollHeight, clientH: b.clientHeight, ecoKeyW: key ? key.getBoundingClientRect().width : null, btnrows: rows }; })()`);
    writeFileSync(join(OUT, `touchprobe-${tag}.json`), JSON.stringify(out, null, 1));
    console.log("TOUCH2 " + tag + " " + JSON.stringify(out).slice(0, 700));
  } finally { try { ws && ws.close(); } catch {} try { chrome.kill(); } catch {} }
}
await run(390, 844);
await run(360, 800);
srv.close();
console.log("TOUCH2 ALL DONE");
