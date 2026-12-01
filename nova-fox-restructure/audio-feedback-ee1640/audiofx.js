// Nova Fox — audio feedback profiles (EE 1641, F-GAME-106..109).
// AUDIO-FEEDBACK-DESIGN.md (design.6duml 1.2.10): Will (EE ~1660) —
// "audio feedback is our main improvement for go-live - hops and
// interactions feel genuine."
//
// The hum engine's discipline (F-GAME-87), generalized: every
// repeated verb gets a PROFILE — pure numbers derived from the
// action's own parameters (takeoff speed, impact speed, the
// surface under the fox, the dance's beat count, a per-verb
// sequence counter) — and game3.js's sfx kit plays the profile.
// Deterministic: the same parameters always profile the same, so
// unit pins and replays agree. No Math.random in here, no DOM,
// no clock, no storage — the collectibles.js module discipline.
// One looped sample reads fake within three hops; a profile
// derived from the hop itself does not.

// The dance pitches ride Joy's own scale (world.js HUM_ROOT_HZ /
// HUM_SCALE_SEMITONES: D major pentatonic, root D4) — a dancing
// fox lands on the notes Joy hums.
export const AFX_DANCE_ROOT_HZ = 293.66; // D4, HUM_ROOT_HZ
export const AFX_PENTA = [0, 2, 4, 7, 9];

// A small deterministic hash of a sequence counter: consecutive
// instances step through a fixed, varied pattern — never the
// same stamp twice in a row, never chaos.
export function afxHash(n) {
  let x = (Math.floor(Math.abs(n)) * 2654435761) >>> 0;
  x ^= x >>> 13; x = (x * 1597334677) >>> 0; x ^= x >>> 16;
  return x >>> 0;
}
// A centred step in [-1, 1] from the sequence hash, at `steps`
// granularity — the per-instance nudge every profile draws from.
export function afxStep(seq, steps = 5) {
  const r = afxHash(seq) % steps;
  return (r - (steps - 1) / 2) / ((steps - 1) / 2);
}

const afxClamp = (v, lo, hi) => Math.max(lo, Math.min(hi, v));

// The surface under the fox, from the world's own BLOCK table
// (passed in, so this module imports nothing): what a landing
// sounds like is priced by what was landed on.
export function surfaceClassFromBlock(block, BLOCK) {
  if (!BLOCK || typeof block !== "number") return "earth";
  const is = (name) => BLOCK[name] !== undefined && block === BLOCK[name];
  if (is("SANDSTONE") || is("SAND")) return "sand";
  if (is("CRYSTAL") || is("GLASS")) return "glass";
  if (is("WOOD") || is("PLANKS") || is("LOG")) return "wood";
  if (is("SNOW")) return "snow";
  if (is("STONE") || is("BEDROCK") || is("DEEPSTONE") || is("BASALT") ||
      is("REDROCK") || is("BRICK") || is("VAULT") || is("SHALE")) return "stone";
  return "earth"; // GRASS, DIRT, ASH, MOSS, LEAF, SCAR, EMBER, the rest
}

// Liftoff: pitch rises with the takeoff speed; the sequence step
// keeps five hops from sounding stamped from one die.
export function hopLiftProfile({ vy = 8.8, seq = 0 } = {}) {
  const semi = afxClamp((vy - 8.8) * 0.35, -2, 3) + afxStep(seq, 5) * 1.5;
  return {
    hz: 300 * Math.pow(2, semi / 12),
    peak: 0.13,
    slide: 150 + afxClamp((vy - 8.8) * 8, -40, 60),
  };
}

// Landing: EVERY landing profiles (the shipped gate — sound only
// past impact 9 — left ordinary hops mute; F-GAME-106 leg 1).
// Energy follows the impact; the surface prices the thump and
// the noise; a dance landing is quieter and pitches on the
// pentatonic step of the dance's beat count.
export const AFX_SURFACE_LAND = {
  sand:  { thump: 118, noise: 150,  peak: 0.10 },
  stone: { thump: 205, noise: 430,  peak: 0.16 },
  wood:  { thump: 162, noise: 300,  peak: 0.13 },
  glass: { thump: 660, noise: 1800, peak: 0.07 },
  snow:  { thump: 98,  noise: 130,  peak: 0.08 },
  earth: { thump: 148, noise: 220,  peak: 0.13 },
};
export function hopLandProfile({ impact = 0, surface = "earth", dance = false, seq = 0 } = {}) {
  const base = AFX_SURFACE_LAND[surface] || AFX_SURFACE_LAND.earth;
  const energy = afxClamp(Math.abs(impact) / 14, 0.25, 1.4);
  let thump = base.thump * (1 + afxStep(seq, 3) * 0.04);
  let peak = base.peak * energy;
  if (dance) {
    peak *= 0.55; // quiet enough to dance to (F-GAME-106 leg 5)
    const semi = AFX_PENTA[Math.abs(Math.floor(seq)) % AFX_PENTA.length];
    thump = AFX_DANCE_ROOT_HZ * Math.pow(2, semi / 12) / 2;
  }
  return {
    thumpHz: thump,
    noiseHz: base.noise,
    peak,
    decay: 0.09 + 0.05 * energy,
    surface,
    dance: !!dance,
  };
}

// Steps: the shipped pair (500/380 alternating) becomes a family —
// the surface sets the base, the stride phase alternates it, the
// sequence steps it. `rate` carries the same profile to the
// fox-step asset's playbackRate when the asset is loaded.
export const AFX_SURFACE_STEP = {
  sand:  { freq: 300,  peak: 0.06 },
  stone: { freq: 700,  peak: 0.11 },
  wood:  { freq: 480,  peak: 0.09 },
  glass: { freq: 1200, peak: 0.06 },
  snow:  { freq: 240,  peak: 0.05 },
  earth: { freq: 440,  peak: 0.10 },
};
export function stepProfile({ surface = "earth", alt = false, seq = 0 } = {}) {
  const base = AFX_SURFACE_STEP[surface] || AFX_SURFACE_STEP.earth;
  const freq = base.freq * (alt ? 0.78 : 1) * (1 + afxStep(seq, 3) * 0.03);
  return { freq, peak: base.peak, rate: afxClamp(freq / 440, 0.7, 1.6), surface };
}

// The swing and the hit: small per-instance steps around the
// shipped voices (2000 / 1400 Hz) — the kind's identity pitch in
// monsterHurt is NEVER profiled (F-GAME-35: no kind plays
// another's); only the strike's own noise moves.
export function swingProfile({ charged = false, seq = 0 } = {}) {
  return {
    freq: 2000 * (charged ? 0.8 : 1) * (1 + afxStep(seq, 5) * 0.03),
    peak: charged ? 0.10 : 0.08,
  };
}
export function hitProfile({ landed = 1, seq = 0 } = {}) {
  return {
    freq: 1400 * (1 + afxStep(seq, 5) * 0.04),
    peak: 0.3,
    landed,
  };
}

// A Homecoming meeting (F-GAME-109): two pentatonic steps pitched
// from the met character's own registry id — the same traveler
// sounds the same on every return; two travelers differ.
export function meetProfile(id, variant = "first") {
  const s = String(id == null ? "" : id);
  let h = 0;
  for (let i = 0; i < s.length; i++) h = ((h * 31) + s.charCodeAt(i)) >>> 0;
  const a = AFX_PENTA[h % AFX_PENTA.length];
  const b = AFX_PENTA[(h >> 3) % AFX_PENTA.length];
  return { semiA: a, semiB: b === a ? AFX_PENTA[(h + 2) % AFX_PENTA.length] : b, first: variant === "first" };
}
