// EE 1616 portal-journey replay v2 — proper virtual key codes (v1 sent vk=0 and
// Chrome mapped the walk key to a strafe; v1's rift/link/tunnel snapshots stand,
// its walks do not). Same journey as v1, plus #comms toast + narration capture.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9472;
const URL = pathToFileURL("/home/wbic16/nf-repo/builds/demo126/index.html").href;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf1616b-"));
const chrome = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required",
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank"], { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
async function wsUrl() { for (let i = 0; i < 60; i++) { try { const r = await fetch(`http://127.0.0.1:${PORT}/json/list`); const l = await r.json(); const p = l.find((t) => t.type === "page"); if (p) return p.webSocketDebuggerUrl; } catch (e) {} await sleep(250); } throw new Error("no devtools"); }
let ws, msgId = 0; const pending = new Map();
function send(method, params = {}) { return new Promise((resolve, reject) => { const id = ++msgId; const timer = setTimeout(() => { pending.delete(id); reject(new Error("CDP timeout " + method)); }, 30000); pending.set(id, { resolve: (v) => { clearTimeout(timer); resolve(v); }, reject: (e) => { clearTimeout(timer); reject(e); } }); ws.send(JSON.stringify({ id, method, params })); }); }
async function ev(expr) { const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true }); if (r.result && r.result.exceptionDetails) throw new Error("eval fail: " + expr.slice(0, 80) + " :: " + JSON.stringify(r.result.exceptionDetails).slice(0, 300)); return r.result ? r.result.result.value : undefined; }
const VK = { KeyW: 87, KeyA: 65, KeyS: 83, KeyD: 68, KeyE: 69, KeyM: 77, ArrowUp: 38, Space: 32,
  Digit1: 49, Digit4: 52, Digit5: 53, Digit6: 54, Digit8: 56, Digit9: 57 };
const KEYNAME = { KeyW: "w", KeyA: "a", KeyS: "s", KeyD: "d", KeyE: "e", KeyM: "m", ArrowUp: "ArrowUp", Space: " ",
  Digit1: "1", Digit4: "4", Digit5: "5", Digit6: "6", Digit8: "8", Digit9: "9" };
async function key(code, type = "keyDown") { await send("Input.dispatchKeyEvent", { type, code, key: KEYNAME[code] || code, windowsVirtualKeyCode: VK[code] || 0, nativeVirtualKeyCode: VK[code] || 0 }); }
async function tap(code) { await key(code, "keyDown"); await sleep(90); await key(code, "keyUp"); }
const out = (label, obj) => console.log(JSON.stringify({ label, ...obj }));

const SNAP = `(() => { const N = window.NOVA_FOX3, s = N.state;
  const comms = document.getElementById('comms');
  let narr = null; try { narr = N.narration ? N.narration.state() : null; } catch (e) {}
  return { realm: s.realm, pos: { x: +s.pos.x.toFixed(2), y: +s.pos.y.toFixed(2), z: +s.pos.z.toFixed(2) },
    yaw: +s.yaw.toFixed(3), pitch: +s.pitch.toFixed(3), hp: s.hp,
    vel: { x: +s.vel.x.toFixed(2), y: +s.vel.y.toFixed(2), z: +s.vel.z.toFixed(2) },
    notes: [...s.notes], notesPlayed: s.notesPlayed, lastPortal: s.lastPortal,
    transit: !!s.transit,
    rift: s.rift ? { end: s.rift.end, x: +s.rift.x.toFixed(2), z: +s.rift.z.toFixed(2), viewOk: s.rift.viewOk, armed: s.rift.armed } : null,
    link: s.riftLink ? { id: s.riftLink.id, crosses: s.riftLink.crosses,
      a: { realm: s.riftLink.a.realmId, x: +s.riftLink.a.x.toFixed(2), z: +s.riftLink.a.z.toFixed(2), landX: +s.riftLink.a.landX.toFixed(2), landZ: +s.riftLink.a.landZ.toFixed(2) },
      b: { realm: s.riftLink.b.realmId, x: +s.riftLink.b.x.toFixed(2), z: +s.riftLink.b.z.toFixed(2), landX: +s.riftLink.b.landX.toFixed(2), landZ: +s.riftLink.b.landZ.toFixed(2) },
      tunnelA: s.riftLink.tunnel ? s.riftLink.tunnel.ends.a : null, tunnelB: s.riftLink.tunnel ? s.riftLink.tunnel.ends.b : null } : null,
    joy: N.joyPos() ? { x: +N.joyPos().x.toFixed(2), y: +N.joyPos().y.toFixed(2), z: +N.joyPos().z.toFixed(2) } : null,
    music: N.musicState(),
    comms: comms ? comms.textContent : null, commsOpacity: comms ? comms.style.opacity : null,
    narrEnded: narr ? narr.ended : null, narrSpeaking: narr ? narr.speaking : null,
    flash: (() => { const f = document.getElementById('flash'); return f ? f.style.opacity : null; })(),
  }; })()`;
async function snap(label) { const s = await ev(SNAP); out(label, s); return s; }

async function walkUntil(cond, timeoutMs, label) {
  const t0 = Date.now(); const trace = [];
  let transitAt = null, crossedAt = null, crossSnap = null;
  await key("KeyW", "keyDown");
  while (Date.now() - t0 < timeoutMs) {
    await sleep(200);
    await ev(`window.NOVA_FOX3.state.hp = 20`);
    const s = await ev(SNAP);
    trace.push({ t: Date.now() - t0, realm: s.realm, x: s.pos.x, z: s.pos.z, transit: s.transit });
    if (s.transit && transitAt === null) transitAt = Date.now() - t0;
    if (cond(s)) { crossedAt = Date.now() - t0; crossSnap = s; break; }
  }
  await key("KeyW", "keyUp");
  out(label, { ms: crossedAt, transitAtMs: transitAt, steps: trace.length,
    path: trace.filter((_, i) => i % 4 === 0 || i === trace.length - 1), crossSnap });
  return { ms: crossedAt, transitAt, trace };
}
async function place(x, z, yaw) {
  await ev(`(() => { const N = window.NOVA_FOX3; N.state.pos.set(${x}, N.state.pos.y, ${z}); N.state.yaw = ${yaw}; N.state.pitch = 0; N.state.hp = 20; })()`);
  await sleep(500);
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
await place(8.5, 8.5, 0);
await snap("P0-nova-arrival");

// ---- A: bridge tune + walk to Ashfall ----
await tap("Digit1"); await sleep(250); await tap("Digit4"); await sleep(250); await tap("Digit9");
await sleep(300); await snap("A-rift-open");
await walkUntil((s) => s.realm === "ashfall", 30000, "A-walk");
await sleep(300); const sA = await snap("A-arrived-ashfall");
out("A-arrival-detail", { joyDist: sA.joy ? +Math.hypot(sA.joy.x - sA.pos.x, sA.joy.z - sA.pos.z).toFixed(2) : null,
  ringRelFox: sA.rift ? { dx: +(sA.rift.x - sA.pos.x).toFixed(2), dz: +(sA.rift.z - sA.pos.z).toFixed(2) } : null });
await sleep(3000); await snap("A-arrival+3s");

// ---- B: return through the standing ring (turn around first) ----
await ev(`window.NOVA_FOX3.state.yaw += Math.PI`); await sleep(300);
await walkUntil((s) => s.realm === "nova", 30000, "B-return-walk");
await sleep(300); await snap("B-back-in-nova");

// ---- C: portal code 168 -> Workshop, then return ----
await place(8.5, 8.5, 0);
await tap("Digit1"); await sleep(200); await tap("Digit6"); await sleep(200); await tap("Digit8");
await sleep(300); await snap("C-168-rift");
await walkUntil((s) => s.realm === "workshop", 30000, "C-walk");
await sleep(300); await snap("C-arrived-workshop");
await ev(`window.NOVA_FOX3.state.yaw += Math.PI`); await sleep(300);
await walkUntil((s) => s.realm === "nova", 30000, "C-return-walk");
await sleep(300); await snap("C-back-in-nova");

// ---- D: realms panel -> Logos (no tune) ----
await place(8.5, 8.5, 0);
const npBefore = (await ev(`window.NOVA_FOX3.state.notesPlayed`));
await tap("KeyM"); await sleep(500);
await ev(`(() => { const row = document.querySelector('[data-portal="logos"]'); if (row) row.click(); return !!row; })()`);
await sleep(400); const sD = await snap("D-panel-rift");
out("D-panel-notes", { before: npBefore, after: sD.notesPlayed });
await walkUntil((s) => s.realm === "logos", 30000, "D-walk");
await sleep(300); await snap("D-arrived-logos");
await ev(`window.NOVA_FOX3.state.yaw += Math.PI`); await sleep(300);
await walkUntil((s) => s.realm === "nova", 30000, "D-return-walk");

// ---- E: diagonal yaw crossing ----
await place(8.5, 8.5, -Math.PI / 4);
await tap("Digit1"); await sleep(200); await tap("Digit4"); await sleep(200); await tap("Digit9");
await sleep(300); const sE = await snap("E-diag-rift");
out("E-diag-detail", { ringRelFox: sE.rift ? { dx: +(sE.rift.x - sE.pos.x).toFixed(2), dz: +(sE.rift.z - sE.pos.z).toFixed(2) } : null,
  tunnelA: sE.link ? sE.link.tunnelA : null });
await walkUntil((s) => s.realm === "ashfall", 25000, "E-diag-walk");
await sleep(300); await snap("E-after-diag-walk");

// ---- F: transit abort (enter bore, turn, walk back out) ----
if ((await ev(`window.NOVA_FOX3.state.realm`)) !== "nova") {
  await ev(`window.NOVA_FOX3.state.yaw += Math.PI`); await sleep(300);
  await walkUntil((s) => s.realm === "nova", 30000, "F-return-walk");
}
await place(8.5, 8.5, 0);
await ev(`window.NOVA_FOX3.state.notes = []`);
await tap("Digit1"); await sleep(200); await tap("Digit4"); await sleep(200); await tap("Digit9");
await sleep(300); await snap("F-rift");
await key("KeyW", "keyDown"); await sleep(3000); await key("KeyW", "keyUp");
await snap("F-in-bore");
await ev(`window.NOVA_FOX3.state.yaw += Math.PI`);
await key("KeyW", "keyDown"); await sleep(3000); await key("KeyW", "keyUp");
await sleep(300); await snap("F-aborted");

// ---- G: key probes ----
await ev(`window.NOVA_FOX3.state.notes = []`);
await tap("KeyE"); await sleep(300);
out("G-keyE-wasd", await ev(`(() => { const s = window.NOVA_FOX3.state; return { notes: [...s.notes], scheme: s.scheme }; })()`));
await ev(`window.NOVA_FOX3.state.notes = []`);
await key("KeyW", "keyDown"); await sleep(120); await key("KeyW", "keyUp"); await sleep(300);
out("G-keyW-tap", await ev(`(() => { const s = window.NOVA_FOX3.state; return { notes: [...s.notes] }; })()`));
await ev(`window.NOVA_FOX3.state.notes = []`);
await tap("Digit1"); await sleep(200); await tap("Digit4"); await sleep(200); await tap("Digit5");
await sleep(400); await snap("G-wrong-tune-145");

console.log("DONE");
process.exit(0);
