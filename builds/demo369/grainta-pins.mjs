// Row 65 Ta (EE 4066) — the grain field's packing class rendered as shape:
// PIN-GRAIN-TA-1..7 (DIAGNOSIS-ROW-65-TA-ee3272.md). Run standalone:
//   node grainta-pins.mjs [treeDir] [baselineDir]
// The baseline tree (demo368) must FAIL all seven by name (it has no plate law
// and no plate block); the new tree must PASS all seven. Also run inside test3.mjs.
// HUMAN-EYES evidence (how the plates look) is not claimable here.
import { readFileSync, existsSync } from "node:fs";
import { fileURLToPath, pathToFileURL } from "node:url";

const between = (src, a, b) => { const i = src.indexOf(a), j = src.indexOf(b); return i >= 0 && j > i ? src.slice(i, j) : ""; };
const stripC = (t) => t.replace(/\/\*[\s\S]*?\*\//g, "").replace(/\/\/.*$/gm, "");

// A stub THREE just wide enough for createGrainPlates: records what was built.
function stubThree() {
  class Attr { constructor(a, n) { this.array = a; this.itemSize = n; this.needsUpdate = false; } setUsage() { return this; } }
  class Geo { constructor() { this.attrs = {}; this.range = [0, Infinity]; } setAttribute(k, a) { this.attrs[k] = a; } getAttribute(k) { return this.attrs[k]; }
    setIndex(a) { this.index = a; } setDrawRange(s, c) { this.range = [s, c]; } }
  class Color { setRGB(r, g, b, cs) { Object.assign(this, { r, g, b, cs }); return this; } }
  class Lambert { constructor(o) { Object.assign(this, o); this.kind = "lambert"; this.userData = {}; } }
  class Mesh { constructor(g, m) { this.geometry = g; this.material = m; } }
  return { BufferGeometry: Geo, BufferAttribute: Attr, Color, MeshLambertMaterial: Lambert, Mesh, DynamicDrawUsage: 35048, SRGBColorSpace: "srgb" };
}
// A stub chunk geometry: one top face per (x, z) in [x0, x0+16) x [z0, z0+16) at top y, plus one side face (never a plate).
function stubChunkGeo(x0, z0, top) {
  const v = [], n = [];
  for (let x = x0; x < x0 + 16; x++) for (let z = z0; z < z0 + 16; z++) {
    v.push([x, top, z], [x + 1, top, z], [x, top, z + 1], [x + 1, top, z + 1]); for (let k = 0; k < 4; k++) n.push(1);
  }
  v.push([x0, top - 1, z0], [x0, top, z0], [x0, top - 1, z0 + 1], [x0, top, z0 + 1]); for (let k = 0; k < 4; k++) n.push(0);
  for (let x = x0; x < x0 + 16; x++) for (let z = z0; z < z0 + 16; z++) { // a platform layer over the whole chunk, above the sand surface: never a plate
    v.push([x, top + 3, z], [x + 1, top + 3, z], [x, top + 3, z + 1], [x + 1, top + 3, z + 1]); for (let k = 0; k < 4; k++) n.push(1);
  }
  const pos = { count: v.length, getX: (i) => v[i][0], getY: (i) => v[i][1], getZ: (i) => v[i][2] };
  const nor = { count: n.length, getY: (i) => n[i] };
  return { getAttribute: (k) => (k === "position" ? pos : k === "normal" ? nor : null) };
}

export async function grainTaPins(check, treeUrl) {
  const W = await import(new URL("./world.js", treeUrl).href);
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  // The plate law lives in game3.js's GRAIN-TA block (world.js stands byte-exact): evaluate that
  // block against the real world.js laws, with inert stand-ins for the runtime-only names.
  const blkSrc = between(game, "// GRAIN-TA-GAME-BEGIN", "// GRAIN-TA-GAME-END");
  const LAW = ["grainPlateMeasure", "grainPlateSide", "sandGrainPlateAt", "grainPlateVerb", "grainPlateStep"];
  const L = (() => { try {
    if (!blkSrc) return {};
    const names = ["GRAIN_MOBILITY", "sandGrainGlintAt", "sandGrainPacking", "THREE", "scene", "state", "sub", "chunkStore", "isSandBearingAt", "chiselYield", "BLOCK",
      "grainDriftOffsets", "grainOffsetKey", "CHUNK", "GRAIN_CARRIER_RADIUS", "xsGrainW", "applyDarkBase", "setDarkBaseUniforms"];
    const vals = [W.GRAIN_MOBILITY, W.sandGrainGlintAt, W.sandGrainPacking, null, null, {}, {}, new Map(), () => false, () => ({}), {}, W.grainDriftOffsets, () => "", 16, 2, [1, 1, 1], () => {}, () => {}];
    return new Function(...names, blkSrc + "; return { " + LAW.join(", ") + ", GRAIN_PLATE_SIDE_MIN, GRAIN_PLATE_SIDE_MAX, GRAIN_PLATE_STEPS };")(...vals);
  } catch { return {}; } })();
  const has = (n) => typeof W[n] === "function" || typeof L[n] === "function";
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };
  const realms = ["nova", "ashfall", "elven", "delta", "halycon", "willow", "plain"];

  check("PIN-GRAIN-TA-1 (the shape is the packing class): grainPlateSide is strictly increasing over classes 0..3, equals MIN + (MAX-MIN)(1 - GRAIN_MOBILITY[pack]) — shape and drift read ONE law — and runs from the loose fleck (0.25) to the packed plate (0.8)",
    safe(() => {
      if (!has("grainPlateSide") || !has("grainPlateMeasure")) return false;
      const s = [0, 1, 2, 3].map((p) => L.grainPlateSide(p));
      for (let p = 0; p < 4; p++) {
        if (Math.abs(L.grainPlateMeasure(p) - (1 - W.GRAIN_MOBILITY[p])) > 1e-12) return false;
        if (Math.abs(s[p] - (L.GRAIN_PLATE_SIDE_MIN + (L.GRAIN_PLATE_SIDE_MAX - L.GRAIN_PLATE_SIDE_MIN) * (1 - W.GRAIN_MOBILITY[p]))) > 1e-12) return false;
      }
      return s[0] < s[1] && s[1] < s[2] && s[2] < s[3] && s[0] === 0.25 && s[3] === 0.8 && L.GRAIN_PLATE_SIDE_MAX < 1;
    }));

  check("PIN-GRAIN-TA-2 (the plates are the grains' own): over >= 4000 addresses x 4 ticks x 7 realms, sandGrainPlateAt > 0 exactly where the carrier glints (sandGrainGlintAt), and then equals grainPlateSide(that cell's packing class)",
    safe(() => {
      if (!has("sandGrainPlateAt")) return false;
      let n = 0, lit = 0;
      for (const r of realms) for (const t of [0, 6000, 30000, 72000]) {
        const offs = W.grainDriftOffsets(r, t);
        for (let x = -12; x < 12; x++) for (let z = -12; z < 12; z++) {
          const y = 5 + ((x + z) & 3), side = L.sandGrainPlateAt(r, x, y, z, t, offs), g = W.sandGrainGlintAt(r, x, y, z, t, offs);
          if ((side > 0) !== (g > 0)) return false;
          if (side > 0) { lit++; if (side !== L.grainPlateSide(W.sandGrainPacking(r, x, y, z))) return false; }
          n++;
        }
      }
      return n >= 4000 && lit > 0;
    }));

  check("PIN-GRAIN-TA-3 (GROK-1C verbs only): grainPlateVerb returns only FILL / SHRINK / HOLD; grainPlateStep FILLs 0 -> MAX and SHRINKs MAX -> 0 monotonically in exactly GRAIN_PLATE_STEPS steps, never overshoots a target, and HOLDs at it",
    safe(() => {
      if (!has("grainPlateVerb") || !has("grainPlateStep")) return false;
      const N = L.GRAIN_PLATE_STEPS, M = L.GRAIN_PLATE_SIDE_MAX;
      let c = 0, k = 0; while (c < M) { const nx = L.grainPlateStep(c, M); if (!(nx > c) || L.grainPlateVerb(c, M) !== "FILL") return false; c = nx; k++; if (k > 50) return false; }
      if (k !== N || c !== M || L.grainPlateVerb(c, M) !== "HOLD" || L.grainPlateStep(c, M) !== M) return false;
      k = 0; while (c > 0) { const nx = L.grainPlateStep(c, 0); if (!(nx < c) || L.grainPlateVerb(c, 0) !== "SHRINK") return false; c = nx; k++; if (k > 50) return false; }
      if (k !== N || c !== 0) return false;
      for (const [a, b] of [[0, 0.25], [0.8, 0.47], [0.3, 0.635], [0.47, 0.47]]) { const s = L.grainPlateStep(a, b); if (b >= a ? s > b : s < b) return false; }
      const verbs = new Set(); for (const a of [0, 0.2, 0.5, 0.8]) for (const b of [0, 0.25, 0.8]) verbs.add(L.grainPlateVerb(a, b));
      return [...verbs].every((v) => v === "FILL" || v === "SHRINK" || v === "HOLD") && verbs.size === 3;
    }));

  check("PIN-GRAIN-TA-4 (Ti on the shape): the plate field changes as the wind carries it — at tick 72000 >= 1 loose cell's plate differs from tick 0 in every realm — while every packed (class 3) cell's plate is the same at every tick (packed ground holds its plate still)",
    safe(() => {
      if (!has("sandGrainPlateAt")) return false;
      for (const r of realms) {
        let moved = 0;
        for (let x = 0; x < 40; x++) for (let z = 0; z < 40; z++) {
          const pk = W.sandGrainPacking(r, x, 6, z), p0 = L.sandGrainPlateAt(r, x, 6, z, 0);
          for (const t of [6000, 30000, 72000]) {
            const pt = L.sandGrainPlateAt(r, x, 6, z, t);
            if (pk === 3 && pt !== p0) return false;
            if (t === 72000 && pk < 3 && pt !== p0) moved++;
          }
        }
        if (moved < 1) return false;
      }
      return true;
    }));

  check("PIN-GRAIN-TA-5 (the real step draws them): the real stepGrainPlates, against a stubbed scene and chunk — one mesh added to the live scene once; after GRAIN_PLATE_STEPS+1 steps every drawn quad is a flat square on the top face whose side equals sandGrainPlateAt for its cell; set glass, side faces and a platform top above the sand surface draw nothing; after the wind carries the field, plates FILL and SHRINK (counted) and the quads follow; a call inside 120 ms does no work",
    safe(() => {
      const blk = between(game, "// GRAIN-TA-GAME-BEGIN", "// GRAIN-TA-GAME-END");
      if (!blk || !has("sandGrainPlateAt")) return false;
      const T = stubThree(), added = [], scene = { add: (m) => added.push(m) };
      const state = { realm: "nova", pos: { x: 8, z: 8 } };
      const TOP = 6, glassAt = (x, z) => x === 3 && z === 4; // one set-glass cell in the window
      const sub = { groundHeightAt: () => TOP - 1 };
      const chiselYield = (s, r, x, y, z) => ({ block: glassAt(x, z) ? 99 : 1 });
      const chunkStore = new Map(); chunkStore.set("nova|0,0", { group: { children: [{ geometry: stubChunkGeo(0, 0, TOP) }] } });
      chunkStore.set("nova|9,9", { group: { children: [{ geometry: stubChunkGeo(144, 144, TOP) }] } }); // outside the carrier window
      chunkStore.set("ashfall|0,0", { group: { children: [{ geometry: stubChunkGeo(0, 0, TOP) }] } }); // another realm's chunk
      const db = []; const applyDarkBase = (m) => { m.userData.darkBase = { u: {}, realmId: "nova", live: true }; db.push(m); return m; };
      const names = ["THREE", "scene", "state", "sub", "chunkStore", "isSandBearingAt", "chiselYield", "BLOCK", "sandGrainPacking", "grainDriftOffsets",
        "grainOffsetKey", "CHUNK", "GRAIN_CARRIER_RADIUS", "GRAIN_MOBILITY", "sandGrainGlintAt", "xsGrainW", "applyDarkBase", "setDarkBaseUniforms"];
      const vals = [T, scene, state, sub, chunkStore, () => true, chiselYield, { GLASS: 99 }, W.sandGrainPacking, W.grainDriftOffsets,
        (offs) => offs.map((o) => o.dx + "," + o.dz).join("|"), 16, 2, W.GRAIN_MOBILITY, W.sandGrainGlintAt, [0.9, 0.8, 0.7], applyDarkBase, () => {}];
      const { stepGrainPlates, grainPlateStats, grainPlateRt } = new Function(...names, blk + "; return { stepGrainPlates, grainPlateStats, grainPlateRt };")(...vals);
      const quads = (R) => { const out = []; const P = R.pos; const n = R.mesh.geometry.range[1] / 6;
        for (let q = 0; q < n; q++) { const o = q * 12; out.push({ x0: P[o], x1: P[o + 3], z0: P[o + 2], z1: P[o + 8], y: [P[o + 1], P[o + 4], P[o + 7], P[o + 10]] }); } return out; };
      const expectAt = (tick) => { const offs = W.grainDriftOffsets("nova", tick), m = new Map();
        for (let x = 0; x < 16; x++) for (let z = 0; z < 16; z++) { if (glassAt(x, z)) continue; const s = L.sandGrainPlateAt("nova", x, TOP, z, tick, offs); if (s > 0) m.set(x + "," + z, s); } return m; };
      const settle = (t0) => { let t = t0; for (let i = 0; i <= L.GRAIN_PLATE_STEPS + 1; i++) { stepGrainPlates(t); t += 120; } return t; };
      const matches = (tick) => {
        const want = expectAt(tick), got = quads(grainPlateRt);
        if (got.length !== want.size) return false;
        for (const q of got) {
          const side = q.x1 - q.x0, cx = Math.floor(q.x0 + side / 2), cz = Math.floor(q.z0 + side / 2);
          if (Math.abs((q.z1 - q.z0) - side) > 1e-4) return false; // square
          if (!q.y.every((y) => Math.abs(y - (TOP + 0.004)) < 1e-4)) return false; // flat, on the top face
          const s = want.get(cx + "," + cz); if (!(s > 0) || Math.abs(side - s) > 1e-4) return false;
        }
        return true;
      };
      // tick 0 window (now 0 .. 0 + steps*120 ms stays inside one tick-key at the start of time)
      let t = settle(0);
      if (added.length !== 1 || added[0] !== grainPlateRt.mesh || grainPlateRt.mesh.material.kind !== "lambert" || db.length !== 1) return false;
      if (grainPlateRt.mesh.material.color.cs !== "srgb" || grainPlateRt.mesh.material.color.r !== 0.9) return false; // the carrier's S-EARTH weights
      if (!matches(Math.floor((t - 120) / 50))) return false;
      const n0 = grainPlateRt.mesh.geometry.range[1];
      stepGrainPlates(t - 60); // inside 120 ms: no work
      if (grainPlateRt.mesh.geometry.range[1] !== n0) return false;
      const f0 = grainPlateRt.fills, s0 = grainPlateRt.shrinks;
      t = settle(3600000); // tick 72000: the wind has carried the field
      const st = grainPlateStats();
      if (!(grainPlateRt.fills > f0) || !(grainPlateRt.shrinks > s0)) return false;
      if (!matches(Math.floor((t - 120) / 50))) return false;
      return added.length === 1 && st.drawn === quads(grainPlateRt).length && st.byClass.reduce((a, b) => a + b, 0) === st.drawn;
    }));

  check("PIN-GRAIN-TA-6 (wired to the player's surface): the frame loop calls stepGrainPlates right after stepGrains; the plates are a lit MeshLambertMaterial in the live `scene` (not a HUD glyph, no DOM, no other feature's mesh) coloured by the carrier's xsGrainW and floored by applyDarkBase; grainPlates is readable in play",
    safe(() => {
      const blk = stripC(between(game, "// GRAIN-TA-GAME-BEGIN", "// GRAIN-TA-GAME-END"));
      return /stepGrains\(now\);[^\n]*\n\s*stepGrainPlates\(now\);/.test(game) &&
        /new T\.MeshLambertMaterial\(/.test(blk) && /createGrainPlates\(THREE, scene\)/.test(blk) && /xsGrainW/.test(blk) && /applyDarkBase\(mat,/.test(blk) &&
        !/document\.|hud|HUD|\.innerHTML|ctx2d|getContext/.test(blk) &&
        /grainPlates: \(\) => grainPlateStats\(\)/.test(game);
    }));

  check("PIN-GRAIN-TA-7 (GUARD, nothing else moved): the plate block writes no scroll / override / eco / local store and no chunk colour; the carrier (GRAIN-CARRIER block, stepGrains) and the grain fold in tintChunkGroup are left as they were — the plates are drawn beside them, not in them (world.js itself stands byte-exact under P10 / P9 / PIN-GRAIN-10 / PIN-SLEEP-7 / PIN-KF-8 / PIN-GUARDIAN-8)",
    safe(() => {
      const blk = stripC(between(game, "// GRAIN-TA-GAME-BEGIN", "// GRAIN-TA-GAME-END"));
      if (!blk || /queueEcoLine|setOverride|persistEco|localStorage|BACKEND\.|xsBaseColors|tintChunkGroup|rec\.base/.test(blk)) return false;
      const carrier = between(game, "// GRAIN-CARRIER-BEGIN", "function stepThermal(now)");
      return carrier.length > 0 && !/grainPlate|GRAIN_PLATE/.test(carrier) &&
        !/grainPlate|GRAIN_PLATE/.test(between(game, "function tintChunkGroup(group)", "rec.base0 = Float32Array.from(rec.base)"));
    }));
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const dir = pathToFileURL((process.argv[2] ? process.argv[2] : fileURLToPath(new URL("./", import.meta.url))).replace(/\/?$/, "/"));
  let pass = 0, fail = 0;
  const check = (name, cond) => { if (cond) { pass++; console.log("  ok  " + name); } else { fail++; console.log("  FAIL  " + name); } };
  await grainTaPins(check, dir);
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
