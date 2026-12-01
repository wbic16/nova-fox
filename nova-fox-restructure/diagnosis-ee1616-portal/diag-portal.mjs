// EE 1616 portal-journey played-path replay — demo126 (EE 1603 ship), read-only.
// Walks the whole portal journey through the game's own keys/physics:
// bridge tune -> ring -> tunnel transit -> arrival -> return; portal code 168;
// the realms-panel path; a diagonal-yaw crossing; a transit abort.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9471;
const URL = pathToFileURL("/home/wbic16/nf-repo/builds/demo126/index.html").href;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf1616-"));
const chrome = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required",
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank"], { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
async function wsUrl() { for (let i = 0; i < 60; i++) { try { const r = await fetch(`http://127.0.0.1:${PORT}/json/list`); const l = await r.json(); const p = l.find((t) => t.type === "page"); if (p) return p.webSocketDebuggerUrl; } catch (e) {} await sleep(250); } throw new Error("no devtools"); }
let ws, msgId = 0; const pending = new Map();
function send(method, params = {}) { return new Promise((resolve, reject) => { const id = ++msgId; const timer = setTimeout(() => { pending.delete(id); reject(new Error("CDP timeout " + method)); }, 30000); pending.set(id, { resolve: (v) => { clearTimeout(timer); resolve(v); }, reject: (e) => { clearTimeout(timer); reject(e); } }); ws.send(JSON.stringify({ id, method, params })); }); }
async function ev(expr) { const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true }); if (r.result && r.result.exceptionDetails) throw new Error("eval fail: " + expr.slice(0, 80) + " :: " + JSON.stringify(r.result.exceptionDetails).slice(0, 300)); return r.result ? r.result.result.value : undefined; }
async function key(code, type = "keyDown") { await send("Input.dispatchKeyEvent", { type, code, key: code.replace(/^Digit/, ""), windowsVirtualKeyCode: 0 }); }
async function tap(code) { await key(code, "keyDown"); await sleep(90); await key(code, "keyUp"); }
const out = (label, obj) => console.log(JSON.stringify({ label, ...obj }));

const SNAP = `(() => { const N = window.NOVA_FOX3, s = N.state;
  const toastEl = document.getElementById('toast');
  return { realm: s.realm, pos: { x: +s.pos.x.toFixed(2), y: +s.pos.y.toFixed(2), z: +s.pos.z.toFixed(2) },
    yaw: +s.yaw.toFixed(3), pitch: +s.pitch.toFixed(3),
    vel: { x: +s.vel.x.toFixed(2), y: +s.vel.y.toFixed(2), z: +s.vel.z.toFixed(2) },
    notes: [...s.notes], notesPlayed: s.notesPlayed, lastPortal: s.lastPortal,
    transit: !!s.transit, transitCrossed: s.transit ? !!s.transit.crossed : null,
    rift: s.rift ? { end: s.rift.end, x: +s.rift.x.toFixed(2), z: +s.rift.z.toFixed(2), viewOk: s.rift.viewOk, armed: s.rift.armed } : null,
    link: s.riftLink ? { id: s.riftLink.id, crosses: s.riftLink.crosses,
      a: { realm: s.riftLink.a.realmId, x: +s.riftLink.a.x.toFixed(2), z: +s.riftLink.a.z.toFixed(2), landX: +s.riftLink.a.landX.toFixed(2), landZ: +s.riftLink.a.landZ.toFixed(2) },
      b: { realm: s.riftLink.b.realmId, x: +s.riftLink.b.x.toFixed(2), z: +s.riftLink.b.z.toFixed(2), landX: +s.riftLink.b.landX.toFixed(2), landZ: +s.riftLink.b.landZ.toFixed(2) },
      tunnel: s.riftLink.tunnel ? { ends: { a: s.riftLink.tunnel.ends.a, b: s.riftLink.tunnel.ends.b } } : null } : null,
    joy: N.joyPos() ? { x: +N.joyPos().x.toFixed(2), y: +N.joyPos().y.toFixed(2), z: +N.joyPos().z.toFixed(2) } : null,
    music: N.musicState ? N.musicState() : null,
    toast: toastEl ? toastEl.textContent : null,
    flash: (() => { const f = document.getElementById('flash'); return f ? f.style.opacity : null; })(),
  }; })()`;

async function snap(label) { const s = await ev(SNAP); out(label, s); return s; }

// Walk forward (real key in the keys set) until cond(snap) or timeout; returns trace.
async function walkUntil(cond, timeoutMs, label) {
  const t0 = Date.now(); const trace = [];
  await key("KeyW", "keyDown");
  let crossedAt = null, transitAt = null;
  while (Date.now() - t0 < timeoutMs) {
    await sleep(200);
    const s = await ev(SNAP);
    trace.push({ t: Date.now() - t0, realm: s.realm, x: s.pos.x, z: s.pos.z, transit: s.transit });
    if (s.transit && transitAt === null) transitAt = Date.now() - t0;
    if (cond(s)) { crossedAt = Date.now() - t0; break; }
  }
  await key("KeyW", "keyUp");
  out(label, { ms: crossedAt, transitAtMs: transitAt, trace });
  return { ms: crossedAt, transitAt, trace };
}

ws = new WebSocket(await wsUrl());
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && pending.has(d.id)) { const p = pending.get(d.id); pending.delete(d.id); d.error ? p.reject(new Error(JSON.stringify(d.error))) : p.resolve(d); } };
await send("Page.enable"); await send("Runtime.enable");
await send("Page.navigate", { url: URL });
for (let i = 0; i < 40; i++) { await sleep(500); if (await ev(`!!window.NOVA_FOX3`)) break; }
await sleep(6000);
await key("ArrowUp", "keyDown"); await key("ArrowUp", "keyUp"); await sleep(400);
await ev(`document.getElementById('splash') && document.getElementById('splash').click()`); await sleep(600);
await ev(`const d = document.getElementById('guide-dismiss'); if (d) d.click();`); await sleep(600);
// Stand at Nova Arrival, facing -z (yaw 0), still.
await ev(`(() => { const N = window.NOVA_FOX3; N.state.pos.set(8.5, N.state.pos.y, 8.5); N.state.yaw = 0; N.state.pitch = 0; })()`);
await sleep(800);
await snap("P0-at-nova-arrival");

// ---- Phase A: bridge tune 1,4,9 via the real number keys ----
const tA = Date.now();
await tap("Digit1"); await sleep(250); await snap("A-after-note1");
await tap("Digit4"); await sleep(250);
await tap("Digit9");
await sleep(300);
out("A-tune-ms", { ms: Date.now() - tA });
const sA = await snap("A-rift-open");
out("A-ring-offset", { dx: +(sA.rift.x - sA.pos.x).toFixed(2), dz: +(sA.rift.z - sA.pos.z).toFixed(2),
  dist: +Math.hypot(sA.rift.x - sA.pos.x, sA.rift.z - sA.pos.z).toFixed(2) });

// Walk through: ring -> tunnel -> Ashfall.
const wA = await walkUntil((s) => s.realm === "ashfall", 30000, "A-walk-trace");
await sleep(400);
const sA2 = await snap("A-arrived-ashfall");
out("A-arrival", { joyDist: sA2.joy ? +Math.hypot(sA2.joy.x - sA2.pos.x, sA2.joy.z - sA2.pos.z).toFixed(2) : null,
  returnRingBehind: sA2.rift ? { dx: +(sA2.rift.x - sA2.pos.x).toFixed(2), dz: +(sA2.rift.z - sA2.pos.z).toFixed(2) } : null });
await sleep(2500); await snap("A-arrival+2.5s-music");

// ---- Phase B: return — turn around and walk back through the standing ring ----
await ev(`window.NOVA_FOX3.state.yaw += Math.PI`);
await sleep(300);
await walkUntil((s) => s.realm === "nova", 30000, "B-return-trace");
await sleep(400);
await snap("B-back-in-nova");

// ---- Phase C: portal code 168 (Workshop) via number keys ----
await ev(`(() => { const N = window.NOVA_FOX3; N.state.yaw = 0; })()`);
await tap("Digit1"); await sleep(200); await tap("Digit6"); await sleep(200); await tap("Digit8");
await sleep(300); await snap("C-168-rift-open");
await walkUntil((s) => s.realm === "workshop", 30000, "C-walk-trace");
await sleep(400); await snap("C-arrived-workshop");
// Return from the Workshop via its standing ring.
await ev(`window.NOVA_FOX3.state.yaw += Math.PI`); await sleep(300);
await walkUntil((s) => s.realm === "nova", 30000, "C-return-trace");
await sleep(400); await snap("C-back-in-nova");

// ---- Phase D: realms panel path — M, click the Logos row, no tune at all ----
const notesBefore = (await snap("D-before-panel")).notesPlayed;
await tap("KeyM"); await sleep(500);
await ev(`(() => { const row = document.querySelector('[data-portal="logos"]'); if (row) row.click(); return !!row; })()`);
await sleep(400);
const sD = await snap("D-panel-rift-open");
out("D-panel", { notesPlayedBefore: notesBefore, notesPlayedAfter: sD.notesPlayed });
await walkUntil((s) => s.realm === "logos", 30000, "D-walk-trace");
await sleep(400); await snap("D-arrived-logos");

// ---- Phase E: diagonal yaw — tune played facing NE (yaw -PI/4), walk straight ----
// Back to Nova first via the standing return ring.
await ev(`window.NOVA_FOX3.state.yaw += Math.PI`); await sleep(300);
await walkUntil((s) => s.realm === "nova", 30000, "E-return-trace");
await ev(`(() => { const N = window.NOVA_FOX3; N.state.yaw = -Math.PI / 4; })()`);
await sleep(300);
await tap("Digit1"); await sleep(200); await tap("Digit4"); await sleep(200); await tap("Digit9");
await sleep(300);
const sE = await snap("E-diagonal-rift");
out("E-diagonal", { ringOffset: sE.rift ? { dx: +(sE.rift.x - sE.pos.x).toFixed(2), dz: +(sE.rift.z - sE.pos.z).toFixed(2) } : null,
  tunnelEndA: sE.link && sE.link.tunnel ? sE.link.tunnel.ends.a : null });
await walkUntil((s) => s.realm === "ashfall", 25000, "E-diagonal-walk");
await sleep(400); await snap("E-after-diagonal-walk");

// ---- Phase F: transit abort — enter the bore, walk back out ----
await ev(`(() => { const N = window.NOVA_FOX3; if (N.state.realm !== 'nova') { N.state.yaw += Math.PI; } })()`);
await sleep(200);
if ((await snap("F-pre")).realm !== "nova") {
  await walkUntil((s) => s.realm === "nova", 30000, "F-return-trace");
}
await ev(`(() => { const N = window.NOVA_FOX3; N.state.yaw = 0; N.state.notes = []; })()`);
await tap("Digit1"); await sleep(200); await tap("Digit4"); await sleep(200); await tap("Digit9");
await sleep(300); await snap("F-rift-open");
await key("KeyW", "keyDown"); await sleep(2600); await key("KeyW", "keyUp");
await snap("F-in-bore");
await ev(`window.NOVA_FOX3.state.yaw += Math.PI`);
await key("KeyW", "keyDown"); await sleep(2600); await key("KeyW", "keyUp");
await sleep(400); await snap("F-walked-back-out");

// ---- Phase G: key-swallow probes (fresh note buffer) ----
await ev(`(() => { const N = window.NOVA_FOX3; N.state.notes = []; })()`);
await tap("KeyE"); await sleep(300);
out("G-keyE", await ev(`(() => { const s = window.NOVA_FOX3.state; return { notes: [...s.notes], scheme: s.scheme }; })()`));
await ev(`(() => { const N = window.NOVA_FOX3; N.state.notes = []; })()`);
await key("KeyW", "keyDown"); await sleep(120); await key("KeyW", "keyUp"); await sleep(300);
out("G-keyW-tap", await ev(`(() => { const s = window.NOVA_FOX3.state; return { notes: [...s.notes] }; })()`));
// A wrong third note: 1,4,5 — where does it go?
await ev(`(() => { const N = window.NOVA_FOX3; N.state.notes = []; })()`);
await tap("Digit1"); await sleep(200); await tap("Digit4"); await sleep(200); await tap("Digit5");
await sleep(400); await snap("G-wrong-tune-145");

console.log("DONE");
process.exit(0);
