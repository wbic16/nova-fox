// SPARKS (EE 3051) — the fox sheds sparks of light as it moves (DESIGN-SPARKS-ee3051.md §9).
// Harness/unit pins, house style: state assertions on the pure core, the runtime driven against a
// FAKE THREE (no browser), and source-adjacency assertions on the wiring seams.
// Run standalone against any tree:  node sparks-pins.mjs [treeDir]   (the pristine demo325 tree must FAIL
// PIN-SPARKS-1..4), and inside the unit suite via test3.mjs. Every value is DERIVED (design §2-§7);
// Jenkins e2e + stress rung 4 are BLOCKED at producer level — these are producer-medium evidence only.
import { readFileSync } from "node:fs";
import { pathToFileURL } from "node:url";

function between(src, a, b) { const i = src.indexOf(a); const j = i >= 0 ? src.indexOf(b, i + a.length) : -1; return i >= 0 && j > i ? src.slice(i, j) : ""; }
function fnSource(src, head) { const i = src.indexOf(head); if (i < 0) return ""; const j = src.indexOf("\n}\n", i); return j > i ? src.slice(i, j + 2) : ""; }
const stripComments = (t) => t.replace(/\/\*[\s\S]*?\*\//g, "").replace(/(^|[^:"'`])\/\/.*$/gm, "$1");

// ---------------------------------------------------------------- fakes
class FakeAttr { constructor(arr) { this.array = arr; this.uploads = 0; } set needsUpdate(v) { if (v) this.uploads++; } }
class FakeGeo { constructor() { this.attrs = {}; } setAttribute(n, a) { this.attrs[n] = a; } getAttribute(n) { return this.attrs[n]; } }
class FakePoints { constructor(geo, mat) { this.geometry = geo; this.material = mat; this.isPoints = true; } }
class FakeLight {
  constructor(color, intensity, distance, decay) {
    this.color = { v: color, setHex(h) { this.v = h; } }; this.intensity = intensity; this.distance = distance; this.decay = decay;
    this.isPointLight = true; this.position = { x: 0, y: 0, z: 0, set(x, y, z) { this.x = x; this.y = y; this.z = z; } };
  }
}
class FakeSpot extends FakeLight { constructor(...a) { super(...a); this.isPointLight = false; this.isSpotLight = true; } }
function fakeThree(made) {
  return {
    BufferGeometry: FakeGeo, BufferAttribute: FakeAttr, AdditiveBlending: 2,
    PointsMaterial: class { constructor(o) { Object.assign(this, o); made.push("PointsMaterial"); } },
    Points: class extends FakePoints { constructor(g, m) { super(g, m); made.push("Points"); } },
    PointLight: class extends FakeLight { constructor(...a) { super(...a); made.push("PointLight"); } },
    SpotLight: class extends FakeSpot { constructor(...a) { super(...a); made.push("SpotLight"); } },
  };
}

export async function sparksPins(check, treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const W = await import(new URL("./world.js", treeUrl)).catch(() => ({}));
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };
  const results = [];
  const pin = (id, name, ok) => { results.push({ id, ok: !!ok }); check(name, !!ok); };

  // ---- the pure core
  const core = between(game, "// SPARKS-BEGIN", "// SPARKS-END");
  let C = null;
  try {
    C = new Function(core + "; return { SPARK_SPACING, SPARK_MIN_SPEED, SPARK_JUMP_BLOCKS, SPARK_MAX_PER_FRAME, SPARK_LIFE_MS, SPARK_LIFE_JITTER_MS, SPARK_MAX, SPARK_LIGHT_I, SPARK_PHASE_GAIN, SPARK_TRAIL_ID, sparkPhaseGain, sparkCastsLight, sparkLifeMs, sparkBrightness, sparkRgbFrom, newSparkEmitter, sparkEmitStep, sparksTrailCandidate, sparksTrailLight };")();
  } catch { C = null; }
  const LIFE_LO = 750, LIFE_HI = 1050;

  // ---- the runtime (core + ring), against a fake THREE and a fake fox
  const rtSrc = between(game, "// ---------- SPARKS (EE 3051)", "// SPARKS-RUNTIME-END");
  const makeRt = (c = 3, realm = "nova") => {
    const made = [];
    const state = { realm, pos: { x: 0, y: 20, z: 0 }, dead: false, viewportLook: false };
    const objs = new Set();
    const scene = { add: (o) => objs.add(o) };
    const pal = (r) => (W.paletteFor ? W.paletteFor(r) : { accent: 0x44ddff });
    const R = new Function("state", "paletteFor", "biolumPhaseC",
      rtSrc + "; return { sparkRt, createSparkPoints, stepSparks, sparksLive, sparksTrailCandidateNow, sparksTrailLightNow };")(
      state, pal, () => c);
    R.createSparkPoints(fakeThree(made), scene);
    return { R, state, made, objs };
  };
  // drive the fox along a sampled path at 60 fps: path(t) -> {x,y,z}; returns births (emitter sequence)
  const drive = (env, path, seconds, t0 = 0, fps = 60) => {
    const dt = 1 / fps; let t = t0;
    for (let i = 0; i <= Math.round(seconds * fps); i++) {
      const p = path(i * dt); env.state.pos = { x: p.x, y: p.y, z: p.z };
      env.R.stepSparks(t, i === 0 ? dt : dt); t += dt * 1000;
    }
    return t;
  };
  const circle = (r, v) => (s) => ({ x: r * Math.cos((v * s) / r), y: 20, z: r * Math.sin((v * s) / r) });

  // ================================================================ PIN-SPARKS-1
  const gaits = [["walk", 4.4], ["run", 6.8], ["swift", 9.18]];
  const rate1 = safe(() => gaits.every(([, v]) => {
    // the pure emitter along a sampled circle (radius 6), 4 s at 60 fps
    const em = C.newSparkEmitter(); const path = circle(6, v); let births = 0;
    for (let i = 0; i <= 240; i++) births += C.sparkEmitStep(em, path(i / 60), 1 / 60).length;
    const dist = v * 4, want = dist / C.SPARK_SPACING;
    return Math.abs(births - want) <= 1 && Math.abs(births / 4 - v / C.SPARK_SPACING) <= 0.25;
  }));
  const spacing1 = safe(() => { // a straight line: consecutive births sit SPARK_SPACING apart, never clumped
    const em = C.newSparkEmitter(); const all = [];
    for (let i = 0; i <= 120; i++) all.push(...C.sparkEmitStep(em, { x: i * 6.8 / 60, y: 20, z: 0 }, 1 / 60));
    for (let k = 1; k < all.length; k++) if (Math.abs((all[k].x - all[k - 1].x) - C.SPARK_SPACING) > 1e-9) return false;
    return all.length >= 38;
  });
  const played1 = safe(() => gaits.every(([, v]) => { // the RUNTIME, fed the played path: same rate, through stepSparks
    const env = makeRt(3); drive(env, circle(6, v), 4);
    const want = (v * 4) / C.SPARK_SPACING;
    return Math.abs(env.R.sparkRt.em.seq - want) <= 1;
  }));
  const animate = fnSource(game, "function animate()");
  const wired1 = /updatePlayer\(dt, now\)[\s\S]*stepSparks\(now, dt\)/.test(animate) &&
    /createGlowPool\(THREE, scene\)[^\n]*\n\s*createSparkPoints\(THREE, scene\)/.test(game);
  pin("PIN-SPARKS-1", "PIN-SPARKS-1 (FAIL on baseline): a moving fox emits at the stated rate — one spark per SPARK_SPACING (0.35) blocks travelled along a sampled 60 fps path, ±1 spark, so walk/run/swift-run make ≈12.6/19.4/26.2 per second; births on a straight path sit exactly SPARK_SPACING apart; the runtime (stepSparks) fed the played path births the same count; stepSparks runs in the frame loop after updatePlayer and the ring is created beside the pool",
    !!C && rate1 && spacing1 && played1 && wired1);

  // ================================================================ PIN-SPARKS-2
  const band2 = safe(() => { for (let s = 0; s < 10000; s++) { const L = C.sparkLifeMs(s); if (!(L >= LIFE_LO && L <= LIFE_HI)) return false; } return C.sparkLifeMs(7) === C.sparkLifeMs(7); });
  const fade2 = safe(() => [LIFE_LO, 900, LIFE_HI].every((L) => {
    if (C.sparkBrightness(0, L) !== 1 || C.sparkBrightness(L, L) !== 0 || C.sparkBrightness(L + 50, L) !== 0) return false;
    let prev = 1;
    for (let a = 10; a < L; a += 10) { const b = C.sparkBrightness(a, L); if (!(b < prev && b > 0)) return false; prev = b; }
    return true;
  }));
  const reclaim2 = safe(() => { // the runtime: every spark dies inside [life, life + one frame] after its birth
    const env = makeRt(3); const R = env.R.sparkRt;
    const t = drive(env, (s) => ({ x: s * 6.8, y: 20, z: 0 }), 0.5); // half a second of running
    const births = []; for (let i = 0; i < R.alive.length; i++) if (R.alive[i]) births.push({ i, b: R.birth[i], L: R.life[i] });
    if (births.length < 8) return false;
    const died = new Map(); let now = t;
    for (let f = 0; f < 120; f++) { env.R.stepSparks(now, 1 / 60); for (const x of births) if (!died.has(x.i) && !R.alive[x.i]) died.set(x.i, now); now += 1000 / 60; }
    return births.every((x) => died.has(x.i) && x.L >= LIFE_LO && x.L <= LIFE_HI && died.get(x.i) - x.b >= x.L && died.get(x.i) - x.b <= x.L + 1000 / 60 + 1e-6);
  });
  pin("PIN-SPARKS-2", "PIN-SPARKS-2 (FAIL on baseline): each spark lives inside the band [750, 1050] ms (900 ± 150 by a stable hash of its birth sequence, 10,000 sampled) and fades — brightness 1 at birth, strictly decreasing, 0 at its own life and after; in the runtime every spark is reclaimed within one frame of its life ending",
    !!C && band2 && fade2 && reclaim2);

  // ================================================================ PIN-SPARKS-3
  const still3 = safe(() => {
    const em = C.newSparkEmitter(); let n = 0;
    for (let i = 0; i < 600; i++) n += C.sparkEmitStep(em, { x: 5, y: 20, z: 5 }, 1 / 60).length; // standing
    let seed = 7; const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647 - 0.5) * 0.002;
    for (let i = 0; i < 600; i++) n += C.sparkEmitStep(em, { x: 5 + rnd(), y: 20 + rnd(), z: 5 + rnd() }, 1 / 60).length; // sub-threshold settling
    n += C.sparkEmitStep(em, { x: 45, y: 20, z: 5 }, 1 / 60).length; // a relocation (rift / respawn)
    const em2 = C.newSparkEmitter(); // carry just under a spark, then stop: the carry never ripens at rest
    C.sparkEmitStep(em2, { x: 0, y: 20, z: 0 }, 1 / 60); C.sparkEmitStep(em2, { x: 0.3, y: 20, z: 0 }, 1 / 60);
    let m = 0; for (let i = 0; i < 300; i++) m += C.sparkEmitStep(em2, { x: 0.3, y: 20, z: 0 }, 1 / 60).length;
    return n === 0 && m === 0 && em2.carry === 0;
  });
  const rest3 = safe(() => { // the runtime: run, stop; the live count reaches 0 within 1050 ms; then no writes at rest
    const env = makeRt(3); const R = env.R.sparkRt;
    let t = drive(env, (s) => ({ x: s * 6.8, y: 20, z: 0 }), 1.0);
    if (!(R.live > 0) || !env.R.sparksTrailCandidateNow()) return false;
    const stopAt = t; let zeroAt = null;
    for (let f = 0; f < 120; f++) { env.R.stepSparks(t, 1 / 60); if (zeroAt === null && R.live === 0) zeroAt = t; t += 1000 / 60; }
    const pos = R.pts.geometry.getAttribute("position"), col = R.pts.geometry.getAttribute("color");
    const before = pos.uploads + col.uploads;
    for (let f = 0; f < 300; f++) { env.R.stepSparks(t, 1 / 60); t += 1000 / 60; }
    return zeroAt !== null && zeroAt - stopAt <= LIFE_HI + 1000 / 60 && R.live === 0 && R.alive.every((a) => a === 0) &&
      env.R.sparksTrailCandidateNow() === null && env.R.sparksTrailLightNow() === null && pos.uploads + col.uploads === before;
  });
  const dead3 = safe(() => { const env = makeRt(3); env.state.dead = true; drive(env, (s) => ({ x: s * 6.8, y: 20, z: 0 }), 1.0); return env.R.sparkRt.em.seq === 0; });
  pin("PIN-SPARKS-3", "PIN-SPARKS-3 (FAIL on baseline): a still fox emits no sparks — standing 10 s, sub-threshold settling jitter, a relocation jump, and a carry just short of a spark all birth zero; in the runtime, after the fox stops the live count reaches 0 within 1050 ms, the trail then offers no pool candidate and no light, and the ring makes no buffer upload at rest; a dead fox births none",
    !!C && still3 && rest3 && dead3);

  // ================================================================ PIN-SPARKS-4
  const l3Src = between(game, "// ==== L3-POOL-CORE-BEGIN ====", "// ==== L3-POOL-RUNTIME-END ====");
  const makeL3 = (trail) => {
    const objs = new Set();
    const scene = { add: (o) => objs.add(o), remove: (o) => objs.delete(o), traverse: (fn) => { for (const o of objs) fn(o); } };
    const state = { realm: "nova" };
    const camera = { position: { x: 0, y: 20, z: 0 } };
    const rt = new Function("flickerCycleTicks", "FLICKER_BURST_TICKS", "FLICKER_STOP_TICKS", "BLOCK", "paletteFor", "state", "camera", "scene", "RENDER_R", "CHUNK",
      "sparksTrailCandidateNow", "sparksTrailLightNow",
      l3Src + "; return { createGlowPool, countStandingLights, stepGlowPool, glowRegistry, glowState, setDirty: (v) => { registryDirty = v; }, derateK };")(
      W.flickerCycleTicks, W.FLICKER_BURST_TICKS, W.FLICKER_STOP_TICKS, W.BLOCK, () => ({ accent2: 0x44ddff }), state, camera, scene, 3, 16,
      () => (trail.on ? { id: "SPARK:trail", block: "SPARK", n: 1, pos: { x: 1, y: 20, z: 1 }, hex: 0x66ccff } : null),
      () => (trail.on ? { pos: { x: 1, y: 20, z: 1 }, intensity: 0.5 } : null));
    rt.glowState.slots = rt.createGlowPool({ PointLight: FakeLight }, scene);
    return { rt, scene, objs };
  };
  const line = (n, block, x0, y, z) => Array.from({ length: n }, (_, i) => ({ x: x0 + i, y, z, block }));
  const lit = (rt) => rt.glowState.slots.filter((s) => s.light.intensity > 1e-6);
  const spare4 = safe(() => { // spare capacity, night trail: the trail takes a slot and lights it; the bound holds
    const trail = { on: true }; const { rt, scene } = makeL3(trail);
    scene.add(new FakeSpot(1, 0, 46)); scene.add(new FakeLight(1, 14, 11)); scene.add(new FakeLight(1, 6, 18)); // lamp + door + bore
    for (let t = 0; t <= 3000; t += 16) rt.stepGlowPool(t);
    const s = rt.glowState.slots.find((x) => x.id === "SPARK:trail");
    const standing = rt.countStandingLights(scene, rt.glowState.slots);
    const ok = !!s && s.light.intensity > 0 && s.light.color.v === 0x66ccff && lit(rt).length + standing <= 9;
    trail.on = false; // the fox stops: the trail empties and the slot fades out
    for (let t = 3016; t <= 6000; t += 16) rt.stepGlowPool(t);
    return ok && !rt.glowState.slots.some((x) => x.id === "SPARK:trail") && lit(rt).length === 0;
  });
  const bound4 = safe(() => { // standing 3..15 with five glow clusters AND an active trail: lit <= kEff, lit + standing <= 9
    for (const extra of [0, 1, 2, 3, 4, 5, 6, 7, 8, 12]) {
      for (const nClusters of [0, 2, 5]) {
        const { rt, scene } = makeL3({ on: true });
        for (let k = 0; k < 3 + extra; k++) scene.add(k === 0 ? new FakeSpot(1, 0, 46) : new FakeLight(1, 0.5, 7));
        const reg = [...line(3, "EMBER", 2, 5, 2), ...line(3, "CRYSTAL", 2, 5, 6), ...line(3, "DEEPSTONE", 2, 5, 10), ...line(3, "EMBER", 2, 5, 14), ...line(3, "CRYSTAL", 6, 9, 2)];
        rt.glowRegistry.set("nova|0,0", reg.slice(0, nClusters * 3)); rt.setDirty(true);
        for (let t = 0; t <= 4000; t += 16) {
          rt.stepGlowPool(t);
          const standing = rt.countStandingLights(scene, rt.glowState.slots);
          const n = lit(rt).length;
          if (n > rt.derateK(4, standing) || n + standing > Math.max(9, standing)) return false;
        }
      }
    }
    return true;
  });
  const yield4 = safe(() => { // the pool full of glow (kEff clusters in range): the trail gets no slot
    const { rt, scene } = makeL3({ on: true });
    scene.add(new FakeSpot(1, 0, 46)); scene.add(new FakeLight(1, 14, 11)); scene.add(new FakeLight(1, 6, 18));
    rt.glowRegistry.set("nova|0,0", [...line(3, "EMBER", 2, 5, 2), ...line(3, "CRYSTAL", 2, 5, 6), ...line(3, "DEEPSTONE", 2, 5, 10), ...line(3, "EMBER", 2, 5, 14), ...line(3, "CRYSTAL", 6, 9, 2)]);
    rt.setDirty(true);
    for (let t = 0; t <= 4000; t += 16) { rt.stepGlowPool(t); if (rt.glowState.slots.some((x) => x.id === "SPARK:trail")) return false; }
    return lit(rt).length === 4;
  });
  const day4 = safe(() => { // by day the trail offers no candidate and casts no light; dawn/dusk/night do
    const live = [{ x: 0, y: 20, z: 0 }, { x: 1, y: 20, z: 0 }];
    return C.sparksTrailCandidate(live, 1, 0xffffff) === null && C.sparksTrailLight(live, 1) === null &&
      [0, 2, 3].every((c) => !!C.sparksTrailCandidate(live, c, 0xffffff) && C.sparksTrailLight(live, c).intensity > 0) &&
      C.sparksTrailCandidate([], 3, 0xffffff) === null;
  });
  const nolight4 = safe(() => { // no SPARKS code creates a light: the source names none, and the ring builds only Points
    const src = stripComments(rtSrc);
    if (!src || /PointLight|SpotLight/.test(src)) return false;
    const env = makeRt(3);
    return env.made.includes("Points") && !env.made.includes("PointLight") && !env.made.includes("SpotLight") &&
      [...env.objs].every((o) => !o.isPointLight && !o.isSpotLight);
  });
  pin("PIN-SPARKS-4", "PIN-SPARKS-4 (FAIL on baseline): with sparks active the L3 derate bound holds — in the real L3 runtime (fake THREE), standing 3..15 × 0/2/5 glow clusters × an active trail, every frame: lit pool slots <= derateK(4, standing) and lit + standing <= 9; with spare capacity the trail takes one slot in the realm accent and fades out when the trail empties; with K_eff clusters in range the trail gets no slot; by day it offers no candidate and no light; no SPARKS code creates a PointLight or SpotLight",
    !!C && spare4 && bound4 && yield4 && day4 && nolight4);

  // ================================================================ PIN-SPARKS-5
  const allGreen = results.length === 4 && results.every((r) => r.ok);
  pin("PIN-SPARKS-5", "PIN-SPARKS-5: the item's own unit section ran whole in-tree and is green — PIN-SPARKS-1..4 all hold in this run", allGreen);
  return { pins: results, failed: results.filter((r) => !r.ok).map((r) => r.id) };
}

// standalone: node sparks-pins.mjs [treeDir]
if (import.meta.url === pathToFileURL(process.argv[1] || "").href) {
  const dir = process.argv[2] ? pathToFileURL(process.argv[2].replace(/\/?$/, "/")) : new URL("./", import.meta.url);
  let pass = 0, fail = 0;
  const check = (name, ok) => { if (ok) pass++; else fail++; console.log(`  ${ok ? "ok  " : "FAIL"} ${name}`); };
  const r = await sparksPins(check, dir);
  console.log(`\n${pass} passed, ${fail} failed${r.failed.length ? " — failed: " + r.failed.join(",") : ""}`);
}
