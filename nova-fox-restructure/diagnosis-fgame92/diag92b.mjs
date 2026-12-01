// F-GAME-92 diagnosis replay v2 — deferred frequency read (AudioParam.value is the
// 440 default until the setValueAtTime event applies; v1's freq capture was invalid,
// its counts/timing were not). Pairs sine(f)+triangle(2f) at the same start instant
// = humTone's fingerprint. Same boss->stone path as v1.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9462;
const URL = pathToFileURL("/home/wbic16/nf-repo/builds/demo126/index.html").href;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf92b-"));
const chrome = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required",
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank"], { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
async function wsUrl() { for (let i = 0; i < 60; i++) { try { const r = await fetch(`http://127.0.0.1:${PORT}/json/list`); const l = await r.json(); const p = l.find((t) => t.type === "page"); if (p) return p.webSocketDebuggerUrl; } catch (e) {} await sleep(250); } throw new Error("no devtools"); }
let ws, msgId = 0; const pending = new Map();
function send(method, params = {}) { return new Promise((resolve, reject) => { const id = ++msgId; const timer = setTimeout(() => { pending.delete(id); reject(new Error("CDP timeout " + method)); }, 30000); pending.set(id, { resolve: (v) => { clearTimeout(timer); resolve(v); }, reject: (e) => { clearTimeout(timer); reject(e); } }); ws.send(JSON.stringify({ id, method, params })); }); }
async function ev(expr) { const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true }); if (r.result && r.result.exceptionDetails) throw new Error("eval fail: " + expr.slice(0, 60) + " :: " + JSON.stringify(r.result.exceptionDetails).slice(0, 300)); return r.result ? r.result.result.value : undefined; }
async function key(code, type = "keyDown", vk = 0) { await send("Input.dispatchKeyEvent", { type, code, key: code.replace(/^Key/, "").toLowerCase(), windowsVirtualKeyCode: vk }); }
const HUMF = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21].map((s) => 293.66 * Math.pow(2, s / 12));
const WHF = [0, 2, 4, 7, 8.5].map((s) => 784 * Math.pow(2, s / 12));
function analyze(osc) {
  const used = new Set(); const hum = [], whistle = [];
  const sines = osc.map((o, i) => ({ ...o, i })).filter((o) => o.ty === "sine");
  const tris = osc.map((o, i) => ({ ...o, i })).filter((o) => o.ty === "triangle");
  for (const s of sines) {
    const pair = tris.find((t) => !used.has(t.i) && Math.abs(t.t - s.t) < 5 && Math.abs(t.f - 2 * s.f) / s.f < 0.02);
    if (pair && HUMF.some((f) => Math.abs(s.f - f) / f < 0.01)) { used.add(pair.i); hum.push(s); }
  }
  // whistle bursts: groups of >=4 sine notes at WHF freqs, 240ms spacing
  const wnotes = sines.filter((s) => WHF.some((f) => Math.abs(s.f - f) / f < 0.01));
  return { hum, wnotes, total: osc.length,
    byFreq: osc.reduce((a, o) => { const k = o.ty + ":" + Math.round(o.f); a[k] = (a[k] || 0) + 1; return a; }, {}) };
}
async function sample(label) {
  const s = await ev(`(() => { const o = window.__osc.splice(0); const N = window.NOVA_FOX3;
    return { osc: o, narr: N.narration.state(), winds: N.battleState().winds, pos: N.foxPos(), quest: N.sub.questDone }; })()`);
  const a = analyze(s.osc);
  console.log(JSON.stringify({ label, pos: s.pos, quest: s.quest, winds: s.winds, narrEnded: s.narr.ended,
    oscTotal: a.total, humNotes: a.hum.length, humFreqs: a.hum.map((o) => Math.round(o.f)),
    humGapsMs: a.hum.slice(1).map((o, i) => Math.round(o.t - a.hum[i].t)).slice(0, 30),
    whistleFreqSines: a.wnotes.map((o) => Math.round(o.f)), byFreq: a.byFreq }));
  return s;
}
async function movePattern(seconds) {
  const t0 = Date.now(); await key("KeyW", "keyDown", 87); let n = 0;
  while (Date.now() - t0 < seconds * 1000) { await sleep(700); n++;
    if (n % 6 === 0) await ev(`window.NOVA_FOX3.state.yaw += Math.PI`);
    if (n % 2 === 0) { await key("KeyF", "keyDown", 70); await key("KeyF", "keyUp", 70); }
    if (n % 4 === 0) { await key("Space", "keyDown", 32); await key("Space", "keyUp", 32); }
    await ev(`window.NOVA_FOX3.state.hp = 20`); }
  await key("KeyW", "keyUp", 87);
}
ws = new WebSocket(await wsUrl());
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && pending.has(d.id)) { const p = pending.get(d.id); pending.delete(d.id); d.error ? p.reject(new Error(JSON.stringify(d.error))) : p.resolve(d); } };
await send("Page.enable"); await send("Runtime.enable");
await send("Page.addScriptToEvaluateOnNewDocument", { source: `
  window.__osc = []; window.__refs = [];
  const os = OscillatorNode.prototype.start;
  OscillatorNode.prototype.start = function(when) { try { window.__refs.push({ osc: this, t: performance.now(), ty: this.type, done: false }); } catch(e) {} return os.call(this, when); };
  setInterval(() => { const now = performance.now();
    for (const r of window.__refs) { if (!r.done && now - r.t > 60) { r.done = true; try { window.__osc.push({ t: r.t, f: r.osc.frequency.value, ty: r.ty }); } catch(e) {} } }
    window.__refs = window.__refs.filter(r => !r.done || now - r.t < 2000);
  }, 40);
`});
await send("Page.navigate", { url: URL });
for (let i = 0; i < 40; i++) { await sleep(500); if (await ev(`!!window.NOVA_FOX3`)) break; }
await sleep(6000);
await key("ArrowUp", "keyDown", 38); await key("ArrowUp", "keyUp", 38); await sleep(400);
await ev(`document.getElementById('splash') && document.getElementById('splash').click()`); await sleep(600);
await ev(`const d = document.getElementById('guide-dismiss'); if (d) d.click();`); await sleep(600);
await sample("setup");
await ev(`(() => { const N = window.NOVA_FOX3; const g = N.sub.monsters.find(m => m.kind === 'guardian'); g.hp = 3; if (g.boss) g.boss.state = 'exposed'; N.state.pos.set(52.5, 5, 39.5); N.state.yaw = -Math.PI/2; N.state.hp = 20; })()`);
for (let i = 0; i < 40; i++) {
  await ev(`(() => { const N = window.NOVA_FOX3; const g = N.sub.monsters.find(m => m.kind === 'guardian'); if (g.boss) g.boss.state = 'exposed'; N.state.pos.set(52.5, 5, 39.5); N.state.yaw = -Math.PI/2; N.state.hp = 20; })()`);
  await key("KeyF", "keyDown", 70); await key("KeyF", "keyUp", 70); await sleep(350);
  if (!(await ev(`window.NOVA_FOX3.bossState().alive`))) break;
}
await sample("after guardian kill");
await ev(`window.NOVA_FOX3.state.pos.set(59, 5, 35); window.NOVA_FOX3.state.hp = 20`);
await sleep(2500); await sample("quest fanfare window");
await sleep(10000); await sample("phase A: still in Hall 10s");
await movePattern(24); await sample("phase B: moving in Hall 24s");
await ev(`window.NOVA_FOX3.unstick()`); await sleep(800);
await movePattern(20); await sample("phase C: moving on Nova surface 20s");
// phase E: keep moving, click the top-bar sound toggle (the only mute) mid-pattern
await key("KeyW", "keyDown", 87);
await ev(`document.getElementById('btn-sound').click()`);
for (let i = 0; i < 12; i++) { await sleep(700); if (i % 2 === 0) { await key("KeyF", "keyDown", 70); await key("KeyF", "keyUp", 70); } await ev(`window.NOVA_FOX3.state.hp = 20`); }
await key("KeyW", "keyUp", 87);
console.log("btn-sound label now:", await ev(`document.getElementById('btn-sound').textContent`));
await sample("phase E: moving after sound toggle clicked");
try { chrome.kill(); } catch (e) {}
process.exit(0);
