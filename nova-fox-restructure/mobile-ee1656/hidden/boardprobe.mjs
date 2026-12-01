#!/usr/bin/env node
// boardprobe.mjs — open the board at 390x844, scroll it to the purse/solver
// sections, measure row overflow, screenshot the scrolled board.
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
async function tapKey(code, vk) { await send("Input.dispatchKeyEvent", { type: "keyDown", code, key: code.startsWith("Key") ? code.slice(3).toLowerCase() : code, windowsVirtualKeyCode: vk }); await sleep(70); await send("Input.dispatchKeyEvent", { type: "keyUp", code, key: code.startsWith("Key") ? code.slice(3).toLowerCase() : code, windowsVirtualKeyCode: vk }); }
const W = 390, H = 844;
const port = 9300 + Math.floor(Math.random() * 600);
const profile = mkdtempSync(join(tmpdir(), "nfbp-"));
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
  if (!ok) throw new Error("no game");
  await sleep(1200);
  const ap = await ev(`(() => { const el = document.getElementById("authprompt"); return el ? getComputedStyle(el).display : "absent"; })()`);
  if (ap === "block") { await clickSelector("#btn-auth-dismiss"); await sleep(450); }
  await clickSelector("#splash-btn"); await sleep(1000);
  if (await ev("!!NOVA_FOX3.state.splash")) { await tapKey("Enter", 13); await sleep(900); }
  const bk = await ev("(NOVA_FOX3.bindings() || {}).board || 'KeyB'");
  await tapKey(bk, 66); await sleep(900);
  const meas = await ev(`(() => {
    const b = document.getElementById("board");
    const out = { display: getComputedStyle(b).display, scrollW: b.scrollWidth, clientW: b.clientWidth, scrollH: b.scrollHeight, clientH: b.clientHeight };
    out.rows = [...b.querySelectorAll(".btnrow")].map(r => ({ sw: r.scrollWidth, cw: r.clientWidth, over: r.scrollWidth - r.clientWidth, kids: [...r.children].map(c => c.id || c.textContent.trim().slice(0, 18)) }));
    const g = (id) => { const el = document.getElementById(id); return el ? Math.round(el.getBoundingClientRect().width) : null; };
    out.widths = { ecoKey: g("eco-key"), handName: g("hand-name"), handAmt: g("hand-amt"), formText: g("form-text"), solverSub: null };
    return out;
  })()`);
  console.log("BOARDMEAS " + JSON.stringify(meas));
  await ev("document.getElementById('board').scrollTop = 99999");
  await sleep(500);
  const r = await send("Page.captureScreenshot", { format: "png" });
  writeFileSync(join(OUT, "before-board-scrolled-390.png"), Buffer.from(r.data, "base64"));
  writeFileSync(join(OUT, "boardmeas-390.json"), JSON.stringify(meas, null, 1));
  console.log("BOARDPROBE DONE");
} finally { try { ws && ws.close(); } catch {} try { chrome.kill(); } catch {} }
srv.close();
