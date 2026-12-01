// F-GAME-92 diagnosis replay — demo126 (EE 1603 tree), hub-side, read-only wrt the tree.
// Boots the shipped index.html in headless Chromium (Playwright build), instruments
// WebAudio oscillator starts (frequency/type/time), kills the guardian through the
// game's own tryStrike path (hp/exposure scaffolded), collects the Deep Stone via
// proximity (the real animate-loop checkQuest path), then samples three phases:
// A still in Hall, B moving in Hall, C moving on the Nova surface after unstick,
// D moving with the Esc menu open. Prints per-phase note-class counts.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";

const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9461;
const URL = pathToFileURL("/home/wbic16/nf-repo/builds/demo126/index.html").href;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf92-"));
const chrome = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank"],
  { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
async function wsUrl() {
  for (let i = 0; i < 60; i++) {
    try { const r = await fetch(`http://127.0.0.1:${PORT}/json/list`); const l = await r.json();
      const p = l.find((t) => t.type === "page"); if (p) return p.webSocketDebuggerUrl; } catch (e) {}
    await sleep(250);
  } throw new Error("no devtools");
}
let ws, msgId = 0; const pending = new Map();
function send(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++msgId; const timer = setTimeout(() => { pending.delete(id); reject(new Error("CDP timeout " + method)); }, 30000);
    pending.set(id, { resolve: (v) => { clearTimeout(timer); resolve(v); }, reject: (e) => { clearTimeout(timer); reject(e); } });
    ws.send(JSON.stringify({ id, method, params }));
  });
}
async function ev(expr) {
  const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
  if (r.result && r.result.exceptionDetails) throw new Error("eval fail: " + expr.slice(0, 60) + " :: " + JSON.stringify(r.result.exceptionDetails).slice(0, 300));
  return r.result ? r.result.result.value : undefined;
}
async function key(code, type = "keyDown", vk = 0) {
  await send("Input.dispatchKeyEvent", { type, code, key: code.replace(/^Key/, "").toLowerCase(), windowsVirtualKeyCode: vk });
}
const HUM = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21].map((s) => 293.66 * Math.pow(2, s / 12));
const WHISTLE = [0, 2, 4, 7, 8.5].map((s) => 784 * Math.pow(2, s / 12));
function classify(osc) {
  const out = { hum: [], whistle: [], square: 0, total: osc.length, otherSine: 0 };
  for (const o of osc) {
    if (o.ty === "square") { out.square++; continue; }
    if (o.ty !== "sine") continue;
    if (HUM.some((f) => Math.abs(o.f - f) / f < 0.01)) out.hum.push(o);
    else if (WHISTLE.some((f) => Math.abs(o.f - f) / f < 0.01)) out.whistle.push(o);
    else out.otherSine++;
  }
  return out;
}
async function sample(label) {
  const s = await ev(`(() => { const o = window.__osc.splice(0); const N = window.NOVA_FOX3;
    return { osc: o, narr: N.narration.state(), battle: N.battleState(), boss: N.bossState(),
      pos: N.foxPos(), quest: N.sub.questDone, monsters: N.monstersNear().map(m=>m.kind+":"+m.hp),
      banterLive: N.banter.state().live, guide: (N.guideCurrent()||{}).id || null,
      music: (()=>{ try { const m=N.musicState(); return m.trackId+":"+m.state; } catch(e){ return "?"; } })() }; })()`);
  const c = classify(s.osc);
  const humGaps = c.hum.slice(1).map((o, i) => Math.round(o.t - c.hum[i].t));
  console.log(JSON.stringify({ label, t: new Date().toISOString(), pos: s.pos, quest: s.quest, boss: s.boss,
    monsters: s.monsters, banterLive: s.banterLive, guide: s.guide, music: s.music,
    narrEnded: s.narr.ended, narrSpeaking: s.narr.speaking, narrPending: s.narr.pending,
    winds: s.battle.winds, oscTotal: c.total, humNotes: c.hum.length, humFreqs: c.hum.map((o) => Math.round(o.f)),
    humGapsMs: humGaps.slice(0, 40), whistleNotes: c.whistle.length, whistleFreqs: c.whistle.map((o) => Math.round(o.f)),
    squareNotes: c.square, otherSine: c.otherSine }));
  return s;
}
async function movePattern(seconds, label) {
  const t0 = Date.now();
  await key("KeyW", "keyDown", 87);
  let flip = 0, f = 0, j = 0;
  while (Date.now() - t0 < seconds * 1000) {
    await sleep(700);
    if (++flip % 6 === 0) await ev(`window.NOVA_FOX3.state.yaw += Math.PI`);
    if (++f % 2 === 0) { await key("KeyF", "keyDown", 70); await key("KeyF", "keyUp", 70); }
    if (++j % 4 === 0) { await key("Space", "keyDown", 32); await key("Space", "keyUp", 32); }
    await ev(`window.NOVA_FOX3.state.hp = 20`);
  }
  await key("KeyW", "keyUp", 87);
  await sample(label);
}

ws = new WebSocket(await wsUrl());
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && pending.has(d.id)) { const p = pending.get(d.id); pending.delete(d.id); d.error ? p.reject(new Error(JSON.stringify(d.error))) : p.resolve(d); } };
await send("Page.enable"); await send("Runtime.enable");
await send("Page.addScriptToEvaluateOnNewDocument", { source: `
  window.__osc = [];
  const os = OscillatorNode.prototype.start;
  OscillatorNode.prototype.start = function(when) { try { window.__osc.push({ t: performance.now(), f: this.frequency.value, ty: this.type }); } catch(e) {} return os.call(this, when); };
`});
await send("Page.navigate", { url: URL });
for (let i = 0; i < 40; i++) { await sleep(500); if (await ev(`!!window.NOVA_FOX3`)) break; }
await sleep(6000);
console.log("booted; boss:", JSON.stringify(await ev(`window.NOVA_FOX3.bossState()`)),
  "monsters:", JSON.stringify(await ev(`window.NOVA_FOX3.monstersNear().map(m=>m.kind)`)));
// unlock audio + dismiss splash + guide dismiss (banter goes live — the explore-on-your-own path)
await key("ArrowUp", "keyDown", 38); await key("ArrowUp", "keyUp", 38); await sleep(400);
await ev(`document.getElementById('splash') && document.getElementById('splash').click()`); await sleep(600);
await ev(`const d = document.getElementById('guide-dismiss'); if (d) d.click();`); await sleep(600);
await sample("setup (splash+guide dismissed)");
// teleport beside the guardian, scaffold hp/exposure, strike through the real path
await ev(`(() => { const N = window.NOVA_FOX3; const g = N.sub.monsters.find(m => m.kind === 'guardian');
  g.hp = 3; if (g.boss) g.boss.state = 'exposed';
  N.state.pos.set(52.5, 5, 39.5); N.state.yaw = -Math.PI/2; N.state.hp = 20; return g.boss; })()`);
for (let i = 0; i < 40; i++) {
  await ev(`(() => { const N = window.NOVA_FOX3; const g = N.sub.monsters.find(m => m.kind === 'guardian');
    if (g.boss) g.boss.state = 'exposed'; N.state.pos.set(52.5, 5, 39.5); N.state.yaw = -Math.PI/2; N.state.hp = 20; })()`);
  await key("KeyF", "keyDown", 70); await key("KeyF", "keyUp", 70);
  await sleep(350);
  const b = await ev(`window.NOVA_FOX3.bossState()`);
  if (i % 5 === 0 || !b.alive) console.log("strike", i, JSON.stringify(b));
  if (!b.alive) break;
}
await sample("after guardian kill");
// walk onto the Deep Stone (real checkQuest path in animate())
await ev(`window.NOVA_FOX3.state.pos.set(59, 5, 35); window.NOVA_FOX3.state.hp = 20`);
await sleep(2500);
await sample("after Deep Stone proximity (quest fanfare window)");
await sleep(12000);
await sample("phase A: still in Hall, +12s");
await movePattern(36, "phase B: moving in Hall, 36s");
console.log("unstick:", JSON.stringify(await ev(`window.NOVA_FOX3.unstick()`)));
await sleep(1000); await sample("arrived at Arrival");
await movePattern(30, "phase C: moving on Nova surface, 30s");
// phase D: Esc menu open while the movement pattern continues
await key("KeyW", "keyDown", 87);
await key("Escape", "keyDown", 27); await key("Escape", "keyUp", 27);
await sleep(10000);
await key("KeyW", "keyUp", 87);
const menuShown = await ev(`document.getElementById('menu').style.display`);
console.log("menu display during phase D:", menuShown);
await sample("phase D: Esc menu open, moving, 10s");
try { chrome.kill(); } catch (e) {}
process.exit(0);
