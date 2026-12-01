import pathlib
root=pathlib.Path.home()/"nf-ee1555-hum/builds/demo106"
def rep(p, old, new, n=1):
    t=p.read_text(); assert t.count(old)==n, (p, old[:60], t.count(old)); p.write_text(t.replace(old,new))
# world.js pure core appended
w=root/"world.js"; t=w.read_text()
assert "humGateAllowed" not in t
w.write_text(t.rstrip()+"\n\n"+'''
// F-GAME-87 (EE 1555, Will EE ~1580): Joy's procedural hum — pure core.
// She hums along in reaction to Fox's movements/actions, generated on
// the fly, coupled by TIME DELTA: his recent inter-action intervals
// set her phrase timing. No recorded hum asset, no canned loop.
export const HUM_ROOT_HZ = 293.66; // D4 — Joy's root is D
export const HUM_SCALE_SEMITONES = [0, 2, 4, 7, 9]; // D major pentatonic: D E F# A B
export const HUM_DELTA_MIN_MS = 180;
export const HUM_DELTA_MAX_MS = 900;
export const HUM_DANCE_ACTIONS = 8;
export const DANCE_CUE_CAP = 2;
export function humNoteHz(step) {
  const i = ((step % 10) + 10) % 10;
  const semi = HUM_SCALE_SEMITONES[i % 5] + 12 * Math.floor(i / 5);
  return HUM_ROOT_HZ * Math.pow(2, semi / 12);
}
export function humMedianDeltaMs(timestamps) {
  if (!timestamps || timestamps.length < 2) return 450;
  const deltas = [];
  for (let i = 1; i < timestamps.length; i++) deltas.push(timestamps[i] - timestamps[i - 1]);
  const recent = deltas.slice(-5).sort((a, b) => a - b);
  const mid = recent[Math.floor(recent.length / 2)];
  return Math.min(HUM_DELTA_MAX_MS, Math.max(HUM_DELTA_MIN_MS, mid));
}
export function humPhraseStep(timestamps, nowMs) {
  if (!timestamps || timestamps.length === 0) return { active: false, spacingMs: 450, settleMs: 900, nextNoteAtMs: 0, noteLengthMs: 360, phraseLength: 0 };
  const spacingMs = humMedianDeltaMs(timestamps);
  const settleMs = spacingMs * 2;
  const last = timestamps[timestamps.length - 1];
  const active = nowMs - last <= settleMs;
  return { active, spacingMs, settleMs, nextNoteAtMs: last + spacingMs, noteLengthMs: Math.round(spacingMs * 0.8), phraseLength: Math.min(8, Math.max(3, Math.round(2400 / spacingMs))) };
}
export function humGateAllowed(g) {
  return !!(g && g.live && g.started && !g.dead && !g.speaking && g.lastActionAtMs > 0 && (g.nowMs - g.lastActionAtMs) <= g.settleMs);
}
export function danceCueAllowed(g) {
  return !!(g && g.episodeActions >= HUM_DANCE_ACTIONS && !g.firedThisEpisode && g.sessionShown < DANCE_CUE_CAP);
}
''')
g=root/"game3.js"
rep(g, '"BEAT-fall": "Fall home, fox.",', '"BEAT-fall": "Fall home, fox.",\n  "BEAT-dance": "dance. music.",')
# sfx hum voice after pluck method
rep(g, """  step() {
    this.stepAlt = !this.stepAlt;""", """  humTone(freq, { peak = 0.06, decay = 0.5 } = {}) {
    // F-GAME-87: Joy's hum voice — sine-led, lowpassed, soft attack/release.
    if (!this.ctx || this.muted) return;
    const t = this.ctx.currentTime;
    const osc = this.ctx.createOscillator(); osc.type = "sine"; osc.frequency.setValueAtTime(freq, t);
    const osc2 = this.ctx.createOscillator(); osc2.type = "triangle"; osc2.frequency.setValueAtTime(freq * 2, t);
    const filt = this.ctx.createBiquadFilter(); filt.type = "lowpass"; filt.frequency.value = 900;
    const gn = this.ctx.createGain();
    gn.gain.setValueAtTime(0, t);
    gn.gain.linearRampToValueAtTime(peak, t + 0.09);
    gn.gain.exponentialRampToValueAtTime(0.0001, t + decay);
    const g2 = this.ctx.createGain(); g2.gain.value = 0.25;
    osc.connect(filt); osc2.connect(g2).connect(filt); filt.connect(gn).connect(this.master);
    osc.start(t); osc2.start(t); osc.stop(t + decay + 0.05); osc2.stop(t + decay + 0.05);
  },
  step() {
    this.stepAlt = !this.stepAlt;""")
# hum glue after banterLive decl
rep(g, "let banterLive = false;", """let banterLive = false;
// F-GAME-87 (EE 1555): Joy hums along — module state, never persisted.
let humActionTimes = [];
let humNextNoteAt = 0;
let humNoteStep = 0;
let humEpisodeActions = 0;
let humEpisodeActive = false;
let humDanceFiredEpisode = false;
let danceCuesShown = 0;
function humNoteFoxAction(now = performance.now()) {
  humActionTimes.push(now);
  if (humActionTimes.length > 12) humActionTimes.shift();
  if (!humEpisodeActive) { humEpisodeActive = true; humEpisodeActions = 0; humDanceFiredEpisode = false; humNextNoteAt = 0; }
  humEpisodeActions++;
}
function humTick(now) {
  const sched = humPhraseStep(humActionTimes, now);
  if (!sched.active) { humEpisodeActive = false; return; }
  const gate = humGateAllowed({ live: banterLive, started: !state.splash, dead: state.dead, speaking: !!(typeof narration !== "undefined" && narration && narration.speakingId), lastActionAtMs: humActionTimes.length ? humActionTimes[humActionTimes.length - 1] : 0, nowMs: now, settleMs: sched.settleMs });
  if (!gate) return;
  if (danceCueAllowed({ episodeActions: humEpisodeActions, firedThisEpisode: humDanceFiredEpisode, sessionShown: danceCuesShown })) {
    humDanceFiredEpisode = true; danceCuesShown++;
    playBeat("BEAT-dance");
    toast(BEAT_LINES["BEAT-dance"], 4000);
  }
  if (now >= humNextNoteAt) {
    sfx.humTone(humNoteHz(humNoteStep++), { peak: 0.06, decay: Math.max(0.25, sched.noteLengthMs / 1000) });
    humNextNoteAt = now + sched.spacingMs;
  }
}""")
# action seams
rep(g, "if (Math.sin(prevPhase) > 0 && Math.sin(state.bobPhase) <= 0) sfx.step();", "if (Math.sin(prevPhase) > 0 && Math.sin(state.bobPhase) <= 0) { sfx.step(); humNoteFoxAction(); }")
rep(g, "    state.jumped++;\n    sfx.jump();", "    state.jumped++;\n    sfx.jump(); humNoteFoxAction();")
# tryStrike swing noise (appears twice? tryStrike and tryShapeStrike both have same line) - handle both individually via contexts
t=g.read_text()
# tryStrike: after showSwing in tryStrike block - use charged context
rep(g, "  state.swingCharged = charged;\n  showSwing();", "  state.swingCharged = charged;\n  showSwing(); humNoteFoxAction();")
rep(g, "function tryChisel() {\n  if (state.dead) return false;", "function tryChisel() {\n  if (state.dead) return false;\n  humNoteFoxAction();")
# tryShapeStrike: its showSwing preceded by shape counters
rep(g, "  state.shapeLastMs = now; state.shapeWindowCount++;\n  showSwing();", "  state.shapeLastMs = now; state.shapeWindowCount++;\n  showSwing(); humNoteFoxAction();")
rep(g, "  sfx.pluck(n - 1);", "  sfx.pluck(n - 1); humNoteFoxAction();")
rep(g, "  banterObserveTick(now);", "  banterObserveTick(now);\n  humTick(now);")
# build3
b=root/"build3.py"; rep(b, '    "BEAT-death", "BEAT-fall",', '    "BEAT-death", "BEAT-fall", "BEAT-dance",')
# test imports + pins
tt=root/"test3.mjs"
rep(tt, "  REALM_TERRAIN, deltaRiver, ITEM_SPOTS, ARRIVAL,", "  REALM_TERRAIN, deltaRiver, HUM_ROOT_HZ, HUM_SCALE_SEMITONES, HUM_DELTA_MIN_MS, HUM_DELTA_MAX_MS, HUM_DANCE_ACTIONS, DANCE_CUE_CAP, humNoteHz, humMedianDeltaMs, humPhraseStep, humGateAllowed, danceCueAllowed, ITEM_SPOTS, ARRIVAL,")
pins='''
// ---------- F-GAME-87 (EE 1555): humming cue "dance. music." ----------
{
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  check("F-GAME-87 pin: BEAT-dance line verbatim in BEAT_LINES", game.includes('"BEAT-dance": "dance. music."'));
  check("F-GAME-87 pin: dance beat fires playBeat(\\"BEAT-dance\\") inside humTick", game.slice(game.indexOf("function humTick"), game.indexOf("function humTick") + 1200).includes('playBeat("BEAT-dance")'));
  check("F-GAME-87 pin: hum voice is synthesized (sfx.humTone, sine + lowpass)", game.includes("humTone(freq") && game.includes('filt.type = "lowpass"'));
  check("F-GAME-87 pin: action seams timestamp Fox (footstep, jump, strike, chisel, shape, note)", game.includes("sfx.step(); humNoteFoxAction();") && game.includes("sfx.jump(); humNoteFoxAction();") && game.includes("showSwing(); humNoteFoxAction();") && game.includes("function tryChisel() {\\n  if (state.dead) return false;\\n  humNoteFoxAction();") && game.includes("sfx.pluck(n - 1); humNoteFoxAction();"));
  check("F-GAME-87 pin: scale rooted at D (D4 root, first semitone 0)", HUM_ROOT_HZ === 293.66 && HUM_SCALE_SEMITONES[0] === 0 && Math.abs(humNoteHz(0) - 293.66) < 0.01);
  const base = { live: true, started: true, dead: false, speaking: false, lastActionAtMs: 1000, nowMs: 1500, settleMs: 900 };
  check("F-GAME-87 pin: gate allows post-handover in-game alive silent-narration recent action", humGateAllowed(base));
  check("F-GAME-87 pin: gate silent pre-handover", !humGateAllowed({ ...base, live: false }));
  check("F-GAME-87 pin: gate silent in menu/not-started", !humGateAllowed({ ...base, started: false }));
  check("F-GAME-87 pin: gate silent in death state", !humGateAllowed({ ...base, dead: true }));
  check("F-GAME-87 pin: gate silent while narration speaking", !humGateAllowed({ ...base, speaking: true }));
  check("F-GAME-87 pin: gate silent beyond settle window", !humGateAllowed({ ...base, nowMs: 5000 }));
  const fast = humPhraseStep([0, 300, 600, 900], 900);
  const slow = humPhraseStep([0, 800, 1600, 2400], 2400);
  check("F-GAME-87 pin: delta coupling — 300ms actions give ~300ms spacing", Math.abs(fast.spacingMs - 300) < 1);
  check("F-GAME-87 pin: delta coupling — 800ms actions give ~800ms spacing, materially wider", Math.abs(slow.spacingMs - 800) < 1 && slow.spacingMs > fast.spacingMs * 2);
  check("F-GAME-87 pin: delta clamped at range ends", humPhraseStep([0, 50, 100], 100).spacingMs === HUM_DELTA_MIN_MS && humPhraseStep([0, 5000, 10000], 10000).spacingMs === HUM_DELTA_MAX_MS && HUM_DELTA_MIN_MS === 180 && HUM_DELTA_MAX_MS === 900);
  check("F-GAME-87 pin: hum off with no actions", humPhraseStep([], 1000).active === false);
  check("F-GAME-87 pin: hum on after actions begin", humPhraseStep([1000, 1300], 1400).active === true);
  check("F-GAME-87 pin: hum settles off after actions cease beyond tail", humPhraseStep([1000, 1300], 1300 + 601).active === false);
  check("F-GAME-87 pin: dance refused before 8 accompanied actions", !danceCueAllowed({ episodeActions: 7, firedThisEpisode: false, sessionShown: 0 }));
  check("F-GAME-87 pin: dance allowed at 8 accompanied actions", danceCueAllowed({ episodeActions: 8, firedThisEpisode: false, sessionShown: 0 }));
  check("F-GAME-87 pin: dance refused second time in same episode", !danceCueAllowed({ episodeActions: 12, firedThisEpisode: true, sessionShown: 1 }));
  check("F-GAME-87 pin: dance refused beyond 2 per session, cap is 2", DANCE_CUE_CAP === 2 && HUM_DANCE_ACTIONS === 8 && !danceCueAllowed({ episodeActions: 9, firedThisEpisode: false, sessionShown: 2 }));
  check("F-GAME-87 pin: dance counter module-level and never persisted", game.includes("let danceCuesShown = 0;") && !/LS\\.set\\([^)]*danceCuesShown/.test(game) && !/localStorage[^;]*danceCuesShown/.test(game));
  const build = readFileSync(new URL("./build3.py", import.meta.url), "utf8");
  check("F-GAME-87 pin: EXPECTED_BEATS includes BEAT-dance", build.includes('"BEAT-dance"'));
}
'''
rep(tt, '\nconsole.log(`\\n${pass} passed, ${fail} failed`);', pins+'\nconsole.log(`\\n${pass} passed, ${fail} failed`);')
print("ok")
