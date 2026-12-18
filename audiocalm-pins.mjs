// FIX-AUDIO (EE 5330): PIN-AC-* -- F-GAME-151 ("total immersion doesn't
// mean 'annoying audio'") and F-GAME-152 ("sounds need to be generally
// pleasing"), Will, 2026-12-16 21:28 CST.
//
// STRUCTURAL pins only. They prove the change exists -- rate caps, level
// caps, variation present -- on the changed cue definitions. They do NOT
// prove pleasing: both fixtures are HUMAN-EARS checks (the PIN-MELT-10
// class) and close only on Will's played verdict.
//
// runAudioCalm(gameUrl) reads ONE tree's game3.js (and music.js beside it).
// On this tree all pass; on the pristine baseline every leg (1-4) FAILS
// by name and the GUARD passes.
import { readFileSync } from "node:fs";

const between = (s, a, b) => { const i = s.indexOf(a); if (i < 0) return ""; const j = s.indexOf(b, i + a.length); return j < 0 ? "" : s.slice(i, j); };

export async function runAudioCalm(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const g = readFileSync(gameUrl, "utf8");
  const music = readFileSync(new URL("./music.js", gameUrl), "utf8");
  const blk = between(g, "// AUDIO-CALM-BEGIN", "// AUDIO-CALM-END");
  let A = null;
  try {
    if (blk) A = new Function(blk + "\nreturn { CUE_MERGE_S, CUE_WINDOW_S, CUE_MAX_PER_WINDOW, CUE_NOISE_ATTACK_S, CUE_AIR_HZ, CUE_VARIANTS, CUE_LIMIT, COIN_RING_MIN_S, COIN_RING_PAIRS, cueGateDecide, cueVariant, coinRingDecide };")();
  } catch { A = null; }
  const sfxBody = between(g, "const sfx = {", "// ---------- music (MW-1/MW-2");
  const impact = between(sfxBody, "  impactSound(material, action, force, opts = {}) {", "  giverVoice(giverId, phase) {");
  const noise = between(sfxBody, "  noise({", "  // Row 105 (W-2): the two primitives");
  const coin = between(sfxBody, "  coinDrop(n) {", "  creditFanfare() {");
  const melody = between(sfxBody, "  melody(notes, { gap = 150 } = {}) {", "  impactSound(");

  // Leg 1: the RATE CAP -- one contact, one voice; a burst is capped.
  pin("PIN-AC-1: the impact cue's rate cap stands -- the same material x action inside CUE_MERGE_S (0.05 s) is ONE voice (the landed strike's 55/45/57/58 and the auto-capture's 85/126 stacks), at most CUE_MAX_PER_WINDOW (3) impact voices in CUE_WINDOW_S (0.15 s) with A2 (the fox reached) never capped, and impactSound asks the gate before it plays",
    (() => {
      if (!A) return false;
      const log = { last: {}, times: [] };
      const a = A.cueGateDecide(log, "M1|A1", 1.000).play, b = A.cueGateDecide(log, "M1|A1", 1.010).play; // strike stack: merged
      const c = A.cueGateDecide(log, "M1|A3", 1.012).play, d = A.cueGateDecide(log, "M1|A3", 1.015).play; // recoil stack: merged
      const e = A.cueGateDecide(log, "M2|A4", 1.020).play;  // third distinct voice in the window
      const f = A.cueGateDecide(log, "M5|A7", 1.030).play;  // fourth: over the cap
      const hurt = A.cueGateDecide(log, "M1|A2", 1.032).play; // the fox reached: never rate-capped
      const h = A.cueGateDecide(log, "M1|A1", 1.200).play;  // later: a new contact
      return A.CUE_MERGE_S === 0.05 && A.CUE_MAX_PER_WINDOW === 3 && A.CUE_WINDOW_S === 0.15 &&
        a && !b && c && !d && e && !f && hurt && h &&
        impact.indexOf("cueGateDecide(this.cueLog") >= 0 && impact.indexOf("cueGateDecide(this.cueLog") < impact.indexOf("this.noise(");
    })());

  // Leg 2: the LEVEL CAPS -- soft onset, air ceiling, cue-bus limiter.
  pin("PIN-AC-2: the cue level caps stand -- noise bursts ramp in from 0 over the action's attack (>= CUE_NOISE_ATTACK_S) instead of starting at full level, cue noise is low-passed at CUE_AIR_HZ (6500), and every kit voice but the wind rides the cue bus through a DynamicsCompressor (CUE_LIMIT -12 dB, ratio 12) into the master; the music bus joins at the master",
    !!A && A.CUE_NOISE_ATTACK_S === 0.004 && A.CUE_AIR_HZ === 6500 &&
      A.CUE_LIMIT.threshold === -12 && A.CUE_LIMIT.ratio === 12 &&
      noise.includes("g.gain.setValueAtTime(0, t);") && noise.includes("linearRampToValueAtTime(peak, t + Math.max(CUE_NOISE_ATTACK_S") &&
      noise.includes('air.type = "lowpass"; air.frequency.value = CUE_AIR_HZ;') && !noise.includes("g.gain.value = peak;") &&
      impact.includes("attack: r.attack") &&
      sfxBody.includes("this.cueLimiter = this.ctx.createDynamicsCompressor();") && sfxBody.includes("this.cueBus.connect(this.cueLimiter).connect(this.master);") &&
      (sfxBody.match(/connect\(this\.master\)/g) || []).length === 2 && // the cue bus itself and the wind, no other voice
      g.includes("this.bus.connect(this.duck); this.duck.connect(sfx.master);"));

  // Leg 3: VARIATION present -- a repeat is not one sample looped.
  pin("PIN-AC-3: variation is present on the repeating cues -- an unpitched impact walks CUE_VARIANTS (at least 3 distinct values, each within 5%) on its filter and body while pitched notes keep the realm pitch, and the coin ring rotates COIN_RING_PAIRS (3 pairs)",
    !!A && new Set(A.CUE_VARIANTS).size >= 3 && A.CUE_VARIANTS.every((v) => Math.abs(v - 1) <= 0.05) &&
      A.cueVariant(0) !== A.cueVariant(1) && A.cueVariant(A.CUE_VARIANTS.length) === A.cueVariant(0) &&
      impact.includes("const vary = r.pitchHz ? 1 : cueVariant(this.cueN++);") && impact.includes("freq: r.filterFreq * vary") &&
      A.COIN_RING_PAIRS.length === 3 &&
      JSON.stringify(A.coinRingDecide(null, 0, 0).pair) !== JSON.stringify(A.coinRingDecide(null, 0, 1).pair) &&
      coin.includes("const f = ring.pair[i % 2];"));

  // Leg 4: the SPACED and SOFTENED repeaters -- coin ring and chip melody.
  pin("PIN-AC-4: the repeating chimes are spaced and softened -- the coin ring sounds at most once per COIN_RING_MIN_S (15 s; it rang on every 5 s economy tick) with its octave partial at 0.012, and the chip melody keeps its square voice at 0.11 over a triangle octave layer",
    !!A && A.COIN_RING_MIN_S === 15 &&
      A.coinRingDecide(100, 105, 1).ring === false && A.coinRingDecide(100, 115, 1).ring === true &&
      coin.includes("coinRingDecide(this.coinRingAt, this.ctx.currentTime, this.coinRings)") &&
      coin.includes('this.tone(f * 2, { type: "sine", peak: 0.012, decay: 0.22, delay: i * 0.06 });') &&
      melody.includes('this.tone(f, { type: "square", peak: 0.11,') && melody.includes('this.tone(f * 2, { type: "triangle", peak: 0.05,'));

  // GUARD: baseline-invariant shipped code only. The sense mapping still
  // means what it meant: the material and action tables, the recipe's
  // force law, m4Touch's route to impactSound, and the music bus.
  pin("PIN-AC-G (GUARD): the sense-cue channel still means what it meant -- IMPACT_MATERIALS M1-M8 and IMPACT_ACTIONS A1-A7 stand verbatim, impactRecipe keeps its force law (gain 0.05 + 0.30 f), m4Touch still plays sfx.impactSound(a.material, a.action, a.force, a.opts), coinDrop and creditFanfare still exist, and the music bus stays MUSIC_BUS_GAIN 0.20 into sfx.master",
    ['M1: { name: "flesh",   filterType: "lowpass",  baseFreq: 240,  bodyHz: 92,', 'M2: { name: "wood",    filterType: "bandpass", baseFreq: 640,',
      'M3: { name: "stone",   filterType: "bandpass", baseFreq: 980,', 'M4: { name: "metal",   filterType: "highpass", baseFreq: 2100,',
      'M5: { name: "glass",   filterType: "highpass", baseFreq: 2600,', 'M6: { name: "earth",   filterType: "lowpass",  baseFreq: 380,',
      'M7: { name: "melt",    filterType: "bandpass", baseFreq: 520,', 'M8: { name: "glimmer", filterType: "bandpass", baseFreq: 1750,',
      'A1: { name: "strike",    attack: 0.004, decay: 0.12, body: 0.30 },', 'A2: { name: "hitTaken",  attack: 0.009, decay: 0.24, body: 0.58 },',
      'A3: { name: "recoil",    attack: 0.005, decay: 0.10, body: 0.42 },', 'A4: { name: "placement", attack: 0.006, decay: 0.09, body: 0.50 },',
      'A5: { name: "landing",   attack: 0.007, decay: 0.20, body: 0.85 },', 'A6: { name: "melt",      attack: 0.120, decay: 1.20, body: 0.35 },',
      'A7: { name: "pickup",    attack: 0.003, decay: 0.06, body: 0.18 },'].every((s) => g.includes(s)) &&
      g.includes("gain: 0.05 + 0.30 * f, brightness,") &&
      g.includes("const r = sfx.impactSound(a.material, a.action, a.force, a.opts);") &&
      g.includes("  coinDrop(n) {") && g.includes("  creditFanfare() {") &&
      music.includes("export const MUSIC_BUS_GAIN = 0.20;") && g.includes("this.duck.connect(sfx.master);"));

  return { pins };
}
