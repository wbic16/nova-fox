#!/usr/bin/env node
// mobile-diag.mjs — F-GAME-119 diagnosis: boot demo153 at phone viewports with
// touch emulation + mobile UA, enter via the game's own Begin path, screenshot
// HUD / Menu / board, dump element geometry. Read-only wrt the game tree.
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { readFileSync, existsSync, statSync, writeFileSync, mkdirSync } from "node:fs";
import { join, extname } from "node:path";
import { tmpdir } from "node:os";
import { mkdtempSync } from "node:fs";

const DIR = "/home/wbic16/nf-ship-ee1654/builds/demo153";
const OUT = "/home/wbic16/nf-mobile-diag/shots";
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
mkdirSync(OUT, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const UA = "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.6478.122 Mobile Safari/537.36";

const MIME = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript", ".json": "application/json", ".wasm": "application/wasm", ".png": "image/png", ".jpg": "image/jpeg", ".mp3": "audio/mpeg", ".ogg": "audio/ogg", ".wav": "audio/wav", ".woff2": "font/woff2", ".css": "text/css", ".svg": "image/svg+xml", ".phext": "text/plain" };
const srv = createServer((req, res) => {
  try {
    let p = decodeURIComponent(new URL(req.url, "http://x").pathname);
    if (p === "/") p = "/index.html";
    const fp = join(DIR, p);
    if (!fp.startsWith(DIR) || !existsSync(fp) || !statSync(fp).isFile()) { res.writeHead(404); return res.end("nf"); }
    res.writeHead(200, { "content-type": MIME[extname(fp)] || "application/octet-stream", "cache-control": "no-store" });
    res.end(readFileSync(fp));
  } catch (e) { res.writeHead(500); res.end(String(e)); }
});
const httpPort = await new Promise((res) => srv.listen(0, "127.0.0.1", () => res(srv.address().port)));

let seq = 0; const pend = new Map(); let ws; const diag = [];
async function send(method, params = {}, timeoutMs = 60000) {
  const i = ++seq;
  return new Promise((res, rej) => {
    const tm = setTimeout(() => { pend.delete(i); rej(new Error("CDP timeout " + method)); }, timeoutMs);
    pend.set(i, (m) => { clearTimeout(tm); m.error ? rej(new Error(method + ": " + m.error.message)) : res(m.result); });
    ws.send(JSON.stringify({ id: i, method, params }));
  });
}
async function ev(expr) {
  const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  return r.result.value;
}
const VK = { Space: 32, Enter: 13, Escape: 27 };
for (let i = 0; i < 26; i++) VK["Key" + String.fromCharCode(65 + i)] = 65 + i;
for (let i = 0; i <= 9; i++) VK["Digit" + i] = 48 + i;
function keyText(code) { if (code.startsWith("Key")) return code.slice(3).toLowerCase(); if (code.startsWith("Digit")) return code.slice(5); return { Space: " ", Enter: "Enter", Escape: "Escape" }[code] || code; }
async function key(type, code) { await send("Input.dispatchKeyEvent", { type, code, key: keyText(code), windowsVirtualKeyCode: VK[code] || 0 }); }
async function tap(code, ms = 70) { await key("keyDown", code); await sleep(ms); await key("keyUp", code); }
async function click(x, y) {
  await send("Input.dispatchMouseEvent", { type: "mousePressed", x, y, button: "left", clickCount: 1 });
  await sleep(70);
  await send("Input.dispatchMouseEvent", { type: "mouseReleased", x, y, button: "left", clickCount: 1 });
  await sleep(200);
}
async function clickSelector(sel) {
  const r = await ev(`(() => { const el = document.querySelector(${JSON.stringify(sel)}); if (!el) return null; const b = el.getBoundingClientRect(); return { x: b.x + b.width / 2, y: b.y + b.height / 2, w: b.width, h: b.height, display: getComputedStyle(el).display }; })()`);
  if (!r) throw new Error("element not found: " + sel);
  await click(r.x, r.y); return r;
}
async function touchTap(x, y) {
  await send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [{ x, y, id: 1 }] });
  await sleep(90);
  await send("Input.dispatchTouchEvent", { type: "touchEnd", touchPoints: [] });
  await sleep(250);
}
async function shot(name) {
  const r = await send("Page.captureScreenshot", { format: "png" });
  writeFileSync(join(OUT, name), Buffer.from(r.data, "base64"));
  console.log("SHOT " + name);
}
const GEOM = `(() => {
  const vw = innerWidth, vh = innerHeight;
  const out = [];
  const els = document.querySelectorAll("body *");
  for (const el of els) {
    const cs = getComputedStyle(el);
    if (cs.display === "none" || cs.visibility === "hidden") continue;
    const b = el.getBoundingClientRect();
    if (b.width === 0 || b.height === 0) continue;
    if (b.bottom < 0 || b.top > vh || b.right < 0 || b.left > vw) continue;
    const ownText = [...el.childNodes].filter(n => n.nodeType === 3).map(n => n.textContent.trim()).join(" ").slice(0, 60);
    out.push({ tag: el.tagName, id: el.id || null, cls: (el.className && typeof el.className === "string") ? el.className.slice(0, 60) : null,
      pos: cs.position, x: Math.round(b.x), y: Math.round(b.y), w: Math.round(b.width), h: Math.round(b.height),
      right: Math.round(b.right), bottom: Math.round(b.bottom), font: cs.fontSize, text: ownText || null });
  }
  return { vw, vh, dpr: devicePixelRatio, count: out.length, els: out.slice(0, 220) };
})()`;

async function runViewport(W, H) {
  const tag = String(W);
  const port = 9300 + Math.floor(Math.random() * 600);
  const profile = mkdtempSync(join(tmpdir(), "nfdiag-"));
  const chrome = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
    "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required",
    "--allow-file-access-from-files", `--window-size=${W},${H}`,
    `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, "about:blank"], { stdio: ["ignore", "ignore", "ignore"] });
  try {
    let tabs = null;
    for (let i = 0; i < 60; i++) { try { tabs = await (await fetch(`http://127.0.0.1:${port}/json`)).json(); break; } catch { await sleep(250); } }
    if (!tabs) throw new Error("chromium debugging endpoint never came up");
    ws = new WebSocket(tabs.find((t) => t.type === "page").webSocketDebuggerUrl);
    await new Promise((r) => (ws.onopen = r));
    ws.onmessage = (m) => {
      const d = JSON.parse(m.data);
      if (d.id && pend.has(d.id)) { pend.get(d.id)(d); pend.delete(d.id); return; }
      if (d.method === "Runtime.exceptionThrown") diag.push({ v: W, k: "exception", v2: (d.params.exceptionDetails.exception?.description || d.params.exceptionDetails.text || "").slice(0, 200) });
      if (d.method === "Runtime.consoleAPICalled" && d.params.type === "error") diag.push({ v: W, k: "console-error", v2: d.params.args.map((a) => a.value ?? a.description).join(" ").slice(0, 200) });
    };
    await send("Runtime.enable"); await send("Page.enable");
    await send("Emulation.setDeviceMetricsOverride", { width: W, height: H, deviceScaleFactor: 2, mobile: true });
    await send("Emulation.setUserAgentOverride", { userAgent: UA });
    await send("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 });
    await send("Page.navigate", { url: `http://127.0.0.1:${httpPort}/index.html` });
    let ok = false;
    for (let i = 0; i < 240; i++) { await sleep(500); try { if (await ev("!!(window.NOVA_FOX3 && NOVA_FOX3.foxPos)")) { ok = true; break; } } catch {} }
    if (!ok) throw new Error("NOVA_FOX3 never appeared at " + W);
    await sleep(1500);
    const report = { viewport: { W, H }, steps: [] };
    // touch capability as the page sees it
    report.touchEnv = await ev(`({ ontouchstart: "ontouchstart" in window, maxTouchPoints: navigator.maxTouchPoints, coarse: matchMedia("(pointer: coarse)").matches, ua: navigator.userAgent, vw: innerWidth, vh: innerHeight })`);
    console.log("TOUCHENV " + tag + " " + JSON.stringify(report.touchEnv));
    // Begin path (mirrors nova-fox-mcp nf_begin)
    const s0 = await ev(`(() => { const st = NOVA_FOX3.state; const ap = document.getElementById("authprompt"); return { splash: !!st.splash, introOpen: !!st.introOpen, realm: st.realm, authprompt: ap ? getComputedStyle(ap).display : "absent" }; })()`);
    report.steps.push({ s0 });
    if (s0.authprompt === "block") { try { await clickSelector("#btn-auth-dismiss"); report.steps.push("dismissed-auth-card"); await sleep(450); } catch (e) { report.steps.push("auth-dismiss-failed: " + e.message); } }
    try { await clickSelector("#splash-btn"); report.steps.push("clicked-splash-btn"); } catch (e) { report.steps.push("splash-btn-failed: " + e.message); }
    await sleep(900);
    let s = await ev(`(() => { const st = NOVA_FOX3.state; return { splash: !!st.splash, introOpen: !!st.introOpen, realm: st.realm, hp: st.hp, pos: NOVA_FOX3.foxPos() }; })()`);
    if (s.splash) { await tap("Enter"); await sleep(900); s = await ev(`(() => { const st = NOVA_FOX3.state; return { splash: !!st.splash, introOpen: !!st.introOpen, realm: st.realm, hp: st.hp, pos: NOVA_FOX3.foxPos() }; })()`); }
    if (s.introOpen) { await tap("Escape"); await sleep(600); s = await ev(`(() => { const st = NOVA_FOX3.state; return { splash: !!st.splash, introOpen: !!st.introOpen, realm: st.realm, hp: st.hp, pos: NOVA_FOX3.foxPos() }; })()`); }
    report.afterBegin = s;
    console.log("BEGIN " + tag + " " + JSON.stringify(s));
    // Will's screenshot shows extras ON (realm-big title + #help key wall
    // visible) — that state persists in his controls store. Reproduce it
    // through the game's own extras toggle button.
    const ex0 = await ev("NOVA_FOX3.extrasState ? NOVA_FOX3.extrasState() : document.body.classList.contains('extras')");
    if (!ex0) { try { await clickSelector("#btn-extras"); report.steps.push("extras-toggled-on"); } catch (e) { report.steps.push("extras-toggle-failed: " + e.message); } }
    await sleep(700);
    report.extras = await ev("document.body.classList.contains('extras')");
    console.log("EXTRAS " + tag + " " + report.extras);
    await sleep(800);
    // (a) HUD
    writeFileSync(join(OUT, `geom-hud-${tag}.json`), JSON.stringify(await ev(GEOM), null, 1));
    await shot(`before-hud-${tag}.png`);
    // touch playability probe: find joystick-ish element, drag on it, measure movement
    const joy = await ev(`(() => {
      const cands = [...document.querySelectorAll("[id*=joy i], [id*=stick i], [class*=joy i], [class*=stick i], [id*=touch i], [class*=touch i]")].map(el => { const b = el.getBoundingClientRect(); const cs = getComputedStyle(el); return { id: el.id || null, cls: typeof el.className === "string" ? el.className.slice(0,50) : null, display: cs.display, x: Math.round(b.x), y: Math.round(b.y), w: Math.round(b.width), h: Math.round(b.height) }; });
      return cands;
    })()`);
    report.touchCandidates = joy;
    console.log("TOUCHCANDS " + tag + " " + JSON.stringify(joy).slice(0, 600));
    const p0 = await ev("NOVA_FOX3.foxPos()");
    const jc = joy.find(j => j.display !== "none" && j.w >= 60 && j.h >= 60);
    if (jc) {
      const cx = jc.x + jc.w / 2, cy = jc.y + jc.h / 2;
      await send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [{ x: cx, y: cy, id: 1 }] });
      for (let k = 1; k <= 6; k++) { await send("Input.dispatchTouchEvent", { type: "touchMove", touchPoints: [{ x: cx, y: cy - k * 8, id: 1 }] }); await sleep(120); }
      await sleep(1500);
      await send("Input.dispatchTouchEvent", { type: "touchEnd", touchPoints: [] });
      await sleep(400);
    }
    const p1 = await ev("NOVA_FOX3.foxPos()");
    report.touchMove = { usedJoystick: jc || null, from: p0, to: p1, dist: p0 && p1 ? Math.round(Math.hypot(p1.x - p0.x, p1.z - p0.z) * 10) / 10 : null };
    console.log("TOUCHMOVE " + tag + " " + JSON.stringify(report.touchMove).slice(0, 400));
    // (b) Menu via Escape
    await tap("Escape", 80); await sleep(800);
    const menuOpen = await ev(`(() => { const el = document.getElementById("menu"); return el ? getComputedStyle(el).display : "absent"; })()`);
    report.menuDisplay = menuOpen;
    writeFileSync(join(OUT, `geom-menu-${tag}.json`), JSON.stringify(await ev(GEOM), null, 1));
    await shot(`before-menu-${tag}.png`);
    await tap("Escape", 80); await sleep(600);
    // (c) Board via its bound key
    const binds = await ev("NOVA_FOX3.bindings()");
    report.boardKey = binds.board || "KeyB";
    await tap(report.boardKey, 80); await sleep(800);
    const boardOpen = await ev(`(() => { const el = document.getElementById("board"); return el ? getComputedStyle(el).display : "absent"; })()`);
    report.boardDisplay = boardOpen;
    writeFileSync(join(OUT, `geom-board-${tag}.json`), JSON.stringify(await ev(GEOM), null, 1));
    await shot(`before-board-${tag}.png`);
    await tap(report.boardKey, 80); await sleep(400);
    writeFileSync(join(OUT, `report-${tag}.json`), JSON.stringify(report, null, 1));
    console.log("DONE " + tag + " menu=" + menuOpen + " board=" + boardOpen);
  } finally {
    try { ws && ws.close(); } catch {}
    try { chrome.kill(); } catch {}
  }
}

await runViewport(390, 844);
await runViewport(360, 800);
writeFileSync(join(OUT, "diag.json"), JSON.stringify(diag.slice(-20), null, 1));
srv.close();
console.log("ALL DONE");
