#!/usr/bin/env node
// telem-proof.mjs — F-GAME-116/117 proof driver (EE 1657).
// Boots demo153 in headless Chromium (CDP), plays with REAL key
// events using the gamers' steering (decomposed against yaw, jump
// when stuck — the shape of nova-fox-mcp's nf_move_to), and lets the
// game's own telemetry emitter report to the PRODUCTION gateway.
// The page runs from a local origin, so Chrome is launched with
// --disable-web-security: the gateway's CORS posture (game origin
// only) is production-correct and stays untouched; the flag is a
// property of this driver, named here and in the run record.
// Modes: clean | shaft.  Usage: node telem-proof.mjs <mode>
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import { join, extname } from "node:path";

const MODE = process.argv[2];
const DIR = "/home/wbic16/nf-telemetry/builds/demo153";
const PORT = 9773, CDP = 9774;
const MIME = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript", ".json": "application/json", ".png": "image/png", ".mp3": "audio/mpeg", ".wasm": "application/wasm" };
const srv = createServer(async (req, res) => {
  try {
    let p = decodeURIComponent(new URL(req.url, "http://x").pathname);
    if (p === "/") p = "/index.html";
    const data = await readFile(join(DIR, p));
    res.writeHead(200, { "Content-Type": MIME[extname(p)] || "application/octet-stream" });
    res.end(data);
  } catch { res.writeHead(404); res.end("nf"); }
});
await new Promise((r) => srv.listen(PORT, "127.0.0.1", r));

const chrome = spawn("/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome", [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required", "--disable-web-security",
  "--window-size=1280,800",
  `--remote-debugging-port=${CDP}`, `--user-data-dir=/tmp/telem-proof-profile-${MODE}`, "about:blank",
], { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const note = (k, v) => console.log("NOTE", k, JSON.stringify(v));
let wsUrl = null;
for (let i = 0; i < 50 && !wsUrl; i++) {
  try {
    const list = await (await fetch(`http://127.0.0.1:${CDP}/json/list`)).json();
    wsUrl = list.find((t) => t.type === "page")?.webSocketDebuggerUrl;
  } catch {}
  if (!wsUrl) await sleep(200);
}
const ws = new WebSocket(wsUrl);
await new Promise((r) => (ws.onopen = r));
let mid = 0; const pend = new Map(); const errs = [];
ws.onmessage = (m) => {
  const d = JSON.parse(m.data);
  if (d.id && pend.has(d.id)) { pend.get(d.id)(d); pend.delete(d.id); }
  if (d.method === "Runtime.exceptionThrown") errs.push((d.params.exceptionDetails.exception?.description || "").slice(0, 140));
};
const send = (method, params = {}) => new Promise((res) => { const id = ++mid; pend.set(id, res); ws.send(JSON.stringify({ id, method, params })); });
const ev = async (expr) => {
  const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
  if (r.result?.exceptionDetails) return "EVAL-ERR: " + (r.result.exceptionDetails.exception?.description || "").slice(0, 160);
  return r.result?.result?.value;
};
const keyEv = (type, code) => send("Input.dispatchKeyEvent", { type, key: code, code, text: code.length === 1 ? code : "" });
const tap = async (code, ms = 80) => { await keyEv("keyDown", code); await sleep(ms); await keyEv("keyUp", code); };
const held = new Set();
async function holdSet(want) {
  for (const c of [...held]) if (!want.has(c)) { await keyEv("keyUp", c); held.delete(c); }
  for (const c of want) if (!held.has(c)) { await keyEv("keyDown", c); held.add(c); }
}
async function releaseAll() { for (const c of [...held]) { await keyEv("keyUp", c); held.delete(c); } }
const readState = () => ev(`(() => { const NF = window.NOVA_FOX3; if (!NF) return null;
  const st = NF.state, p = NF.foxPos();
  return { pos: p, yaw: st.yaw, hp: st.hp, dead: !!st.dead, splash: !!st.splash, realm: st.realm,
           telem: window.NF_TELEM ? NF_TELEM.state() : null }; })()`);

async function moveTo(x, z, { timeoutMs = 90000, radius = 1.2, untilYBelow = null } = {}) {
  const t1 = Date.now(); let last = null, stuckT = 0, s = await readState();
  while (Date.now() - t1 < timeoutMs) {
    s = await readState(); const p = s.pos;
    const dist = Math.hypot(x - p.x, z - p.z);
    if (untilYBelow !== null && p.y < untilYBelow) break;
    if (untilYBelow === null && dist < radius) break;
    if (s.dead || s.splash) break;
    const dx = x - p.x, dz = z - p.z, sn = Math.sin(s.yaw), cs = Math.cos(s.yaw);
    const fwd = -(dx * sn + dz * cs), str = dx * cs - dz * sn; const want = new Set();
    if (fwd > 0.3) want.add("ArrowUp"); else if (fwd < -0.3) want.add("ArrowDown");
    if (str > 0.3) want.add("ArrowRight"); else if (str < -0.3) want.add("ArrowLeft");
    if (last && Math.hypot(p.x - last.x, p.z - last.z) < 0.05 && want.size) { if (++stuckT % 5 === 0) await tap("Space", 120); } else stuckT = 0;
    await holdSet(want); last = p;
    await sleep(150);
  }
  await releaseAll();
  const end = await readState();
  return { arrived: Math.hypot(x - end.pos.x, z - end.pos.z) < radius + 0.6, dead: end.dead, pos: end.pos, hp: end.hp, telem: end.telem };
}

await send("Runtime.enable"); await send("Page.enable");
await send("Page.addScriptToEvaluateOnNewDocument", { source: `localStorage.setItem("nova-phox-telemetry-class", "CLAUDE-PLAYED"); localStorage.setItem("nf.scheme", "wasd");
window.__telemLog = [];
const __of = window.fetch;
window.fetch = async (u, o) => { try { const r = await __of(u, o); if (String(u).includes("/api/v2/telemetry")) { try { window.__telemLog.push([r.status, (await r.clone().text()).slice(0, 90), r.status === 422 ? String(o && o.body || "").slice(0, 900) : ""]); } catch { window.__telemLog.push([r.status, "?"]); } } return r; } catch (e) { if (String(u).includes("/api/v2/telemetry")) window.__telemLog.push(["REJECT", String(e).slice(0, 90)]); throw e; } };` });
await send("Page.navigate", { url: `http://127.0.0.1:${PORT}/index.html` });
for (let i = 0; i < 240; i++) { if (await ev("!!(window.NOVA_FOX3 && NOVA_FOX3.foxPos)")) break; await sleep(500); }
// nf_begin's flow: dismiss the sign-in card if shown, click Begin,
// Enter if the splash persists, Escape a covering intro.
const card = await ev(`!!document.querySelector("#btn-auth-dismiss") && document.getElementById("authprompt") && getComputedStyle(document.getElementById("authprompt")).display !== "none"`);
if (card) { await ev(`document.querySelector("#btn-auth-dismiss").click()`); await sleep(450); }
await ev(`document.querySelector("#splash-btn") && document.querySelector("#splash-btn").click()`);
await sleep(800);
let s = await readState();
if (s.splash) { await tap("Enter"); await sleep(800); s = await readState(); }
note("begin", { pos: s.pos, hp: s.hp, splash: s.splash, telem: s.telem });

if (MODE === "clean") {
  const w = await moveTo(14, 12, { timeoutMs: 60000 });
  note("walk", w);
  await sleep(18000);
  note("final", await readState());
} else if (MODE === "shaft") {
  const leg1 = await moveTo(45, 31, { timeoutMs: 180000, untilYBelow: 9 });
  note("leg1-surface-to-shaft", leg1);
  if (!leg1.dead && leg1.pos && leg1.pos.y < 9) {
    const leg2 = await moveTo(60.5, 35.5, { timeoutMs: 120000, radius: 1.6 });
    note("leg2-hall", leg2);
  }
  await sleep(3000);
  note("final", await readState());
} else {
  note("fatal", "unknown mode " + MODE);
}
note("telemLog", await ev("window.__telemLog || []"));
note("pageErrors", errs.slice(0, 5));
await send("Page.close");
await sleep(600);
chrome.kill("SIGTERM"); srv.close();
process.exit(0);
