// PORT-SPARKS (EE 4879) — sparks blind, then dissipate to normal
// (Will, 2026-12-12). PIN-PSPK-*: these execute the tree's REAL spark
// core and runtime (SPARKS block extracted from game3.js; fake THREE,
// fake fox), birth ONE spark, and follow that spark's colour frame by
// frame. runPortSparks(gameUrl) -> { pins: [{ id, ok, note }] }.
// Against a pristine tree PIN-PSPK-1..3 FAIL by name; PIN-PSPK-G holds.
import { readFileSync } from "node:fs";

function between(src, a, b) { const i = src.indexOf(a); const j = i >= 0 ? src.indexOf(b, i + a.length) : -1; return i >= 0 && j > i ? src.slice(i, j) : ""; }

function fakeThree(made) {
  class BufferAttribute { constructor(arr, n) { this.array = arr; this.itemSize = n; this.needsUpdate = false; } }
  class BufferGeometry { constructor() { this.attrs = {}; } setAttribute(k, a) { this.attrs[k] = a; } getAttribute(k) { return this.attrs[k]; } }
  class PointsMaterial { constructor(o) { Object.assign(this, o); made.push(["PointsMaterial", o]); } }
  class Points { constructor(g, m) { this.geometry = g; this.material = m; made.push(["Points"]); } }
  return { BufferAttribute, BufferGeometry, PointsMaterial, Points, AdditiveBlending: "additive" };
}

const ACCENT = 0x44ddff; // a coloured accent: its lifted light is NOT white, so "white-hot" is visible
const NIGHT = 3, DAY = 1;

function makeRt(game, c) {
  const rtSrc = between(game, "// ---------- SPARKS (EE 3051)", "// SPARKS-RUNTIME-END");
  if (!rtSrc) throw new Error("no SPARKS runtime");
  const made = [], objs = [];
  const state = { realm: "nova", pos: { x: 0, y: 20, z: 0 }, dead: false, viewportLook: false };
  const R = new Function("state", "paletteFor", "biolumPhaseC",
    rtSrc + "; return { sparkRt, createSparkPoints, stepSparks, sparkPhaseGain, sparkBrightness, sparkRgbFrom, sparkEmitStep, newSparkEmitter, sparksTrailLight, SPARK_SPACING, SPARK_LIFE_MS, SPARK_LIFE_JITTER_MS, SPARK_LIGHT_I, SPARK_FULL_COUNT };")(
    state, () => ({ accent: ACCENT }), () => c);
  R.createSparkPoints(fakeThree(made), { add: (o) => objs.push(o) });
  return { R, state, made, objs };
}

// Birth exactly one spark at time t0, then hold the fox still and record
// that spark's colour every 1000/60 ms until it is reclaimed (plus slack).
function oneSpark(env, t0, frames = 90) {
  const { R, state } = env;
  const rt = R.sparkRt, dt = 1 / 60, step = 1000 / 60;
  state.pos = { x: 0, y: 20, z: 0 };
  R.stepSparks(t0 - step, dt);                          // the emitter takes its first position
  state.pos = { x: R.SPARK_SPACING * 1.01, y: 20, z: 0 }; // one spark's worth of travel in one frame
  const before = Array.from(rt.alive);
  R.stepSparks(t0, dt);
  const idx = [...rt.alive].findIndex((a, i) => a && !before[i]);
  if (idx < 0) throw new Error("no birth");
  const samples = [];
  for (let f = 0; f <= frames; f++) {
    const now = t0 + f * step;
    if (f > 0) R.stepSparks(now, dt); // still: no births
    samples.push({ age: now - t0, rgb: [rt.col[idx * 3], rt.col[idx * 3 + 1], rt.col[idx * 3 + 2]], alive: !!rt.alive[idx], life: rt.life[idx] });
  }
  return samples;
}

export async function runPortSparks(gameUrl) {
  const game = readFileSync(gameUrl, "utf8");
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const blindMs = (() => { const m = game.match(/const SPARK_BLIND_MS = (\d+(?:\.\d+)?);/); return m ? Number(m[1]) : null; })();

  // PIN-PSPK-1 (the blind): at birth the spark is white-hot and past full
  // light — every channel above 1 at night (saturates under additive
  // blending) and above 1 even by day, all three channels equal (white),
  // where the normal accent glow is not white and peaks at 1 x gain.
  try {
    const out = [];
    for (const c of [NIGHT, DAY]) {
      const env = makeRt(game, c);
      const s0 = oneSpark(env, 10000)[0];
      const [r, g, b] = s0.rgb;
      out.push({ c, rgb: s0.rgb.map((v) => +v.toFixed(3)) });
      if (!(Math.min(r, g, b) > 1) || Math.max(r, g, b) - Math.min(r, g, b) > 1e-6) { pin("PIN-PSPK-1: a spark is born blinding — white-hot, every channel past full light, night and day", false, JSON.stringify(out)); throw 0; }
    }
    pin("PIN-PSPK-1: a spark is born blinding — white-hot, every channel past full light, night and day", true, JSON.stringify(out));
  } catch (e) { if (e !== 0) pin("PIN-PSPK-1: a spark is born blinding", false, String(e)); }

  // PIN-PSPK-2 (dissipates to normal, bounded): a named blind window
  // SPARK_BLIND_MS, 0 < it < the 750 ms life floor; inside it the spark is
  // brighter than its normal glow and strictly dimming; from it on, the
  // colour IS the normal glow exactly (accent x sparkBrightness x gain);
  // the light only ever falls; at end of life it is 0 and reclaimed.
  try {
    const env = makeRt(game, NIGHT);
    const { R } = env;
    const gain = R.sparkPhaseGain(NIGHT), acc = R.sparkRgbFrom(ACCENT);
    const S = oneSpark(env, 20000);
    const life = S[0].life;
    const sum = (v) => v[0] + v[1] + v[2];
    const normal = (age) => acc.map((v) => v * R.sparkBrightness(age, life) * gain);
    const bounded = blindMs !== null && blindMs > 0 && blindMs < R.SPARK_LIFE_MS - R.SPARK_LIFE_JITTER_MS;
    let ok = bounded, why = bounded ? "" : `SPARK_BLIND_MS=${blindMs}`;
    for (let i = 0; ok && i < S.length; i++) {
      const s = S[i];
      if (i > 0 && S[i - 1].alive && sum(s.rgb) > sum(S[i - 1].rgb) + 1e-9) { ok = false; why = `brightened at ${s.age}`; }
      if (!s.alive) { if (sum(s.rgb) !== 0) { ok = false; why = `dead slot lit at ${s.age}`; } continue; }
      const n = normal(s.age);
      if (s.age < blindMs) { if (!(sum(s.rgb) > sum(n) + 1e-6)) { ok = false; why = `not blinding at ${s.age}`; } }
      else if (s.rgb.some((v, k) => Math.abs(v - n[k]) > 1e-5)) { ok = false; why = `not normal at ${s.age}: ${s.rgb} vs ${n}`; }
    }
    const last = S[S.length - 1];
    if (ok && (last.alive || last.age < life)) { ok = false; why = "not reclaimed"; }
    pin(`PIN-PSPK-2: the blind dissipates to the normal glow within SPARK_BLIND_MS (${blindMs} ms), then fades out and is reclaimed`, ok, why);
  } catch (e) { pin("PIN-PSPK-2: the blind dissipates to the normal glow within SPARK_BLIND_MS", false, String(e)); }

  // PIN-PSPK-3 (no leftover): after the spark dies every colour in the
  // ring is 0 and nothing is live; a later spark blinds again exactly as
  // the first did (no accumulated brightness); the only scene object is
  // the one Points ring (no overlay), its material additive.
  try {
    const env = makeRt(game, NIGHT);
    const a = oneSpark(env, 30000);
    const ringDark = env.R.sparkRt.col.every((v) => v === 0) && env.R.sparkRt.live === 0;
    const b = oneSpark(env, 60000);
    const again = a[0].rgb.every((v, k) => Math.abs(v - b[0].rgb[k]) < 1e-9) && Math.min(...b[0].rgb) > 1;
    const oneObj = env.objs.length === 1 && env.made.filter((m) => m[0] === "Points").length === 1;
    pin("PIN-PSPK-3: no leftover — the ring goes fully dark after the blind spark dies, a later spark blinds the same again, and no overlay object exists",
      ringDark && again && oneObj, JSON.stringify({ ringDark, again, oneObj, first: a[0].rgb, second: b[0].rgb }));
  } catch (e) { pin("PIN-PSPK-3: no leftover", false, String(e)); }

  // PIN-PSPK-G (GUARD, holds on both trees): the shipped SPARKS stand —
  // sparkBrightness is still 1 at birth and (1-age/life)^2 after, the
  // emitter's spacing, the trail light's intensity formula, and the
  // ring's additive PointsMaterial are unchanged.
  try {
    const env = makeRt(game, NIGHT);
    const { R } = env;
    const L = 900;
    const curve = R.sparkBrightness(0, L) === 1 && R.sparkBrightness(L, L) === 0 &&
      Math.abs(R.sparkBrightness(450, L) - 0.25) < 1e-12 && R.SPARK_SPACING === 0.35;
    const em = R.newSparkEmitter();
    R.sparkEmitStep(em, { x: 0, y: 0, z: 0 }, 1 / 60);
    const births = R.sparkEmitStep(em, { x: 1.05, y: 0, z: 0 }, 1 / 60).length;
    const live = Array.from({ length: 10 }, () => ({ x: 0, y: 0, z: 0 }));
    const tl = R.sparksTrailLight(live, NIGHT);
    const light = tl && Math.abs(tl.intensity - R.SPARK_LIGHT_I * Math.min(1, 10 / R.SPARK_FULL_COUNT) * R.sparkPhaseGain(NIGHT)) < 1e-12;
    const mat = env.made.find((m) => m[0] === "PointsMaterial");
    const additive = mat && mat[1].blending === "additive" && mat[1].vertexColors === true;
    pin("PIN-PSPK-G (guard): the shipped SPARKS curve, rate, trail light and additive ring are unchanged",
      curve && births === 3 && light && additive, JSON.stringify({ curve, births, light, additive }));
  } catch (e) { pin("PIN-PSPK-G (guard)", false, String(e)); }

  return { pins };
}
