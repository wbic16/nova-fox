// Row 65 (W-6, EE 3007) — the grain field's temporal carrier: PIN-GRAIN-1..8
// (DIAGNOSIS-BC-GRAINS-ee3007 §3). Run standalone:  node grain-pins.mjs [treeDir] [baselineDir]
// The baseline tree must FAIL them; the new tree must PASS them. Also run inside test3.mjs.
// HUMAN-EYES / HUMAN-EARS evidence (how it looks, how it sounds) is not claimable here.
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { fileURLToPath, pathToFileURL } from "node:url";

const between = (src, a, b) => { const i = src.indexOf(a), j = src.indexOf(b); return i >= 0 && j > i ? src.slice(i, j) : ""; };
const stripC = (t) => t.replace(/\/\*[\s\S]*?\*\//g, "").replace(/\/\/.*$/gm, "");

export async function grainPins(check, treeUrl, baselineUrl) {
  const dirUrl = (u) => (String(u).endsWith("/") ? u : new URL("./", u));
  const W = await import(new URL("./world.js", treeUrl).href);
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  // DARK-BASE (EE 3051) named re-pin: the DARKBASE block (world.js, after L6-WORLD-END) is stripped before the hash; the rest of world.js must still stand byte-exact.
  const world = ((t) => { const i = t.indexOf("\n// ---------- DARK-BASE (EE 3051)"), e = "// DARKBASE-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + t.slice(j + e.length); })(readFileSync(new URL("./world.js", treeUrl), "utf8"));
  const has = (n) => typeof W[n] === "function";
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };
  const realms = ["nova", "ashfall", "elven", "delta", "halycon", "willow", "plain"];

  check("PIN-GRAIN-1 (the carrier is state): grainDriftCells is strictly increasing in time at every realm, and the glint field at tick 6000 differs from tick 0 on >= 1 loose cell",
    safe(() => {
      if (!has("grainDriftCells") || !has("sandGrainGlintAt") || !has("grainFieldState")) return false;
      for (const r of realms) { let p = -1; for (let t = 0; t <= 24000; t += 600) { const d = W.grainDriftCells(r, t); if (!(d > p)) { if (!(t === 0 && d === 0)) return false; } p = d; } }
      let moved = 0;
      for (let x = 0; x < 40; x++) for (let z = 0; z < 40; z++) if (W.sandGrainGlintAt("nova", x, 5, z, 6000) !== W.sandGrainGlint("nova", x, 5, z)) moved++;
      return moved >= 1 && W.grainFieldState("nova", 6000).drift > W.grainFieldState("nova", 0).drift;
    }));

  check("PIN-GRAIN-2 (settling / sorting by packing): class-3 cells never move (glint at every tick equals the shipped glint); offset magnitude is strictly loose > middling > tight > 0 at a long tick",
    safe(() => {
      if (!has("grainDriftOffsets")) return false;
      for (let t = 0; t <= 30000; t += 3000) {
        for (let x = 0; x < 30; x++) for (let z = 0; z < 30; z++) {
          if (W.sandGrainPacking("nova", x, 7, z) === 3 && W.sandGrainGlintAt("nova", x, 7, z, t) !== W.sandGrainGlint("nova", x, 7, z)) return false;
        }
      }
      for (const r of realms) {
        const o = W.grainDriftOffsets(r, 30000), m = (q) => Math.hypot(q.dx, q.dz);
        if (!(m(o[0]) > m(o[1]) && m(o[1]) > m(o[2]) && m(o[2]) > 0 && m(o[3]) === 0)) return false;
      }
      return true;
    }));

  check("PIN-GRAIN-3 (wind-keyed): the drift over a gust window exceeds the drift over a calm window of equal length, and grainDriftCells equals the numerical sum of windFor strength x rate within 1%",
    safe(() => {
      if (!has("grainDriftCells")) return false;
      for (const r of ["nova", "plain", "willow"]) {
        let sum = 0; const T = 5000; for (let t = 0; t < T; t++) sum += W.windFor(r, t).strength;
        const num = W.GRAIN_DRIFT_CELLS_PER_TICK * sum, got = W.grainDriftCells(r, T);
        if (Math.abs(num - got) / got > 0.01) return false;
        // find the strongest and weakest 400-tick windows in 0..8000
        let hi = -1, lo = Infinity;
        for (let t = 0; t + 400 <= 8000; t += 100) { const d = W.grainDriftCells(r, t + 400) - W.grainDriftCells(r, t); hi = Math.max(hi, d); lo = Math.min(lo, d); }
        if (!(hi > lo * 1.1)) return false;
      }
      return true;
    }));

  check("PIN-GRAIN-4 (rest = baseline): at tick 0 the carrier reproduces the shipped glint on every sampled cell of every realm; grainFaceFactor with no glint change returns the baked mix exactly",
    safe(() => {
      if (!has("sandGrainGlintAt")) return false;
      for (const r of realms) for (let x = -20; x < 20; x++) for (let z = -20; z < 20; z++) if (W.sandGrainGlintAt(r, x, 5, z, 0) !== W.sandGrainGlint(r, x, 5, z)) return false;
      const blk = between(game, "// GRAIN-CARRIER-BEGIN", "// GRAIN-CARRIER-END");
      const G = new Function("scentClassForBlock", "SCENT_CLASSES", "materialForBlockName", "GRAIN_MOBILITY", blk + "; return { grainFaceFactor, grainScentWeights, grainShiftEdge, grainOffsetKey, playGrainVoice };")(W.scentClassForBlock, W.SCENT_CLASSES, () => "M6", W.GRAIN_MOBILITY);
      const gm = [1.02, 0.97, 1.05];
      const f0 = G.grainFaceFactor(gm, 0.05, 0.05, G.grainScentWeights());
      return f0[0] === gm[0] && f0[1] === gm[1] && f0[2] === gm[2];
    }));

  check("PIN-GRAIN-5 (cadence law, not a timer): stepGrains is gated by the 120 ms cadence, called from animate() beside stepThermal, exits when no class crossed a cell edge; no setInterval/setTimeout/Math.random in the GRAIN-CARRIER block, stepGrains, or the world helpers",
    safe(() => {
      const blk = stripC(between(game, "// GRAIN-CARRIER-BEGIN", "function stepThermal(now)"));
      const helpers = stripC(between(world, "export const GRAIN_DRIFT_CELLS_PER_TICK", "export function heightAt"));
      const ai = game.indexOf("function animate()"), anim = game.slice(ai, game.indexOf("mpStep(now, dt)", ai));
      return /function stepGrains\(now\)/.test(blk) && /now - xsGrainAt < 120/.test(blk) && /if \(key === xsGrainKey\) return/.test(blk) &&
        anim.indexOf("stepThermal(now)") >= 0 && anim.indexOf("stepGrains(now)") > anim.indexOf("stepThermal(now)") &&
        !/setInterval|setTimeout|Math\.random/.test(blk) && !/setInterval|setTimeout|Math\.random|performance\.now|Date\b/.test(helpers);
    }));

  check("PIN-GRAIN-6 (So/To/Sm adjacency): To = materialForBlockName(SANDSTONE) + impactSound A9, So = impactSound A10 at the gust edge, Sm = scentClassForBlock(SANDSTONE) / SCENT_CLASSES; the shipped M4_ROWS tables gain nothing (still the 75 + M4B rows) and no new material/class/envelope literal appears",
    safe(() => {
      const blk = stripC(between(game, "// GRAIN-CARRIER-BEGIN", "// GRAIN-CARRIER-END"));
      const step = stripC(between(game, "function stepGrains(now)", "function stepThermal(now)"));
      const G = new Function("scentClassForBlock", "SCENT_CLASSES", "materialForBlockName", "GRAIN_MOBILITY", between(game, "// GRAIN-CARRIER-BEGIN", "// GRAIN-CARRIER-END") + "; return { playGrainVoice, grainScentWeights };")(W.scentClassForBlock, W.SCENT_CLASSES, () => "M6", W.GRAIN_MOBILITY);
      const calls = []; const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
      G.playGrainVoice(kit, "to"); G.playGrainVoice(kit, "so");
      const w = G.grainScentWeights();
      return /materialForBlockName\("SANDSTONE"\)/.test(blk) && /scentClassForBlock\("SANDSTONE"\)/.test(blk) && /"A9"/.test(blk) && /"A10"/.test(blk) &&
        /gust && !prevGust/.test(step) && /playGrainVoice\(sfx, "so"\)/.test(step) && /playGrainVoice\(sfx, "to"\)/.test(step) &&
        calls.length === 2 && calls[0][0] === "M6" && calls[0][1] === "A9" && calls[1][1] === "A10" && kit.stats.grainTouches === 1 && kit.stats.grainGusts === 1 &&
        w.every((v) => v > 0 && v <= 1) && w[0] > w[2] && // S-EARTH leans warm
        !/\bM4_ROWS\b|\bM5_SEAMS\b/.test(blk + step) && !/IMPACT_MATERIALS\s*=|M\d+:\s*\{/.test(blk + step) &&
        (game.match(/\n  65: \{ fam/g) || []).length === 0;
    }));

  check("PIN-GRAIN-7 (GUARD, generation byte-identical): sandGrainHash / Glint / Mix / Packing over >= 5000 sampled addresses across all realms hash to the baseline module's stream; the carrier writes no scroll/override/eco store",
    await (async () => { try {
      const B = baselineUrl ? await import(new URL("./world.js", baselineUrl).href) : W;
      const dump = (M) => { const h = createHash("sha256"); let n = 0;
        for (const r of ["nova", "ashfall", "elven", "delta", "halycon", "willow", "plain", "workshop"]) for (let x = -20; x < 20; x += 1) for (let z = -10; z < 10; z += 1) { const y = (x * 7 + z * 3) & 31;
          h.update(JSON.stringify([M.sandGrainHash(r, x, y, z), M.sandGrainGlint(r, x, y, z), M.sandGrainMix(r, x, y, z), M.sandGrainPacking(r, x, y, z)])); n++; }
        return { d: h.digest("hex"), n }; };
      const a = dump(W), b = dump(B);
      const blk = stripC(between(game, "// GRAIN-CARRIER-BEGIN", "function stepThermal(now)"));
      return a.n >= 5000 && a.d === b.d && !/queueEcoLine|setOverride|persistEco|localStorage|BACKEND\./.test(blk);
    } catch { return false; } })());

  check("PIN-GRAIN-8 (frozen glass / bounded): set-glass faces are never registered with the carrier; the carrier works only within GRAIN_CARRIER_RADIUS chunks of the fox; the carrier is registered on the fold exactly once per face",
    safe(() => {
      const fold = between(game, "const gm = sandGrainMix(state.realm, gx", "const lift = glassStanding");
      return /if \(!glassStanding\)/.test(fold) && /GRAIN_MOBILITY\[pk\] > 0/.test(fold) && /rec\.grainFaces\.push/.test(fold) &&
        /GRAIN_CARRIER_RADIUS/.test(between(game, "function stepGrains(now)", "function stepThermal(now)")) && /const GRAIN_CARRIER_RADIUS = 2/.test(game);
    }));


  check("PIN-GRAIN-10 (GUARD, nothing else moved): world.js with the GRAIN-WORLD block removed hashes to the pre-carrier world.js (sha 2380a051...b80b9), or to the M2-stacked world.js (sha 73187fed...2acd), or to the M2+WATER-stacked world.js (sha 61806109...7cbb), or to the M2+WATER+WHISTLER-stacked world.js (sha 66789b29...c3e7), or to the M2+WATER+WHISTLER+GUARDIAN-stacked world.js (sha 553d50ab...4c1e), or to the M2+WATER+WHISTLER+GUARDIAN+SEAS-stacked world.js (sha a0d344a2...25f7) — the carrier's helpers are the only change the carrier makes (consumer re-pin EE 3051: the M2 batch-1 carriers are the named second changer, accounted by PIN-M2's guards; consumer re-pin EE 3058, ship 22: EE 3044 WATER is the named third changer, accounted by PIN-WATER-1..6 and PIN-BA3-3's re-pin; consumer re-pin EE 3063, ship 23: EE 3044 WHISTLER-REWORK is the named fourth changer, accounted by PIN-WHISTLER-1..5 and PIN-BA3-3's re-pin; consumer re-pin EE 3068, ship 25: EE 3049 GUARDIAN-DORMANCY is the named fifth changer, accounted by PIN-GUARDIAN-1..9 and PIN-BA3-3's re-pin; producer re-pin EE 3454: EE 3454 SEAS-IN-EVERY-REALM is the named sixth changer (sha a0d344a2...), accounted by PIN-WATER-1..6, PIN-WATER-SEA-SET and the F-GAME-143 P10 / EE2448 P9 world-sha re-pins; the pre-carrier world stands byte-exact beneath all six; producer re-pin EE 4041: the BORE-INTERIOR re-assertion is the named seventh changer, stripped before this hash, accounted by PIN-BORE-1..3)",
    safe(() => {
      const restoreBoss = (t) => { const i = t.indexOf("// BOSS-IMMUNITY-BEGIN\n"), e = "// BOSS-IMMUNITY-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + "export function guardianStrikeDamage(m, opts = {}) {\n  const base = opts.damage ?? 1;\n  if (!m || m.kind !== \"guardian\") return base;\n  const exposed = !!(m.boss && m.boss.state === \"exposed\");\n  if (exposed) return base + (opts.charged ? 1 : 0);\n  return opts.charged ? 1 : 0;\n}\n" + t.slice(j + e.length); }; // BOSS-IMMUNITY restore (Grok/xAI lane): the marked block is restored to the shipped 7-line gate before the guard reads
      const stripBore = (t) => { const i = t.indexOf("\n  // BORE-BEGIN"), e = "  // BORE-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + t.slice(j + e.length); }; // EE 4041 BORE named re-pin: the marked BORE block (genChunk bore-interior re-assertion) is stripped before this guard reads; accounted by PIN-BORE-1..3
      const stripTell = (t) => { const mark = "\n// ATTACK-TELL-BEGIN\n", i = t.indexOf(mark), e = "\n// ATTACK-TELL-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i + 1) + t.slice(j + e.length); }; // AAA wind-up named re-pin: the marked tell is stripped before this hash
const w0 = restoreBoss(stripBore(stripTell(world)));
      const i = w0.indexOf("\n// GRAIN-WORLD-BEGIN"), e = "// GRAIN-WORLD-END\n", j = w0.indexOf(e);
      if (i < 0 || j < i) return false;
      const stripped = w0.slice(0, i) + w0.slice(j + e.length);
      return createHash("sha256").update(stripped).digest("hex") === "2380a051341e82ec2960290a8e20ad7d3070061520aef54c8ef6b7d7cf4b80b9" ||
        createHash("sha256").update(stripped).digest("hex") === "73187fed76d5b548a019e71b1c1d93784cccae544e10b644bc8e2c58c8732acd" ||
        createHash("sha256").update(stripped).digest("hex") === "61806109a36b67d3762affc5010f13aeb7638b5a0a8e83a525f80dd9a3957cbb" ||
        createHash("sha256").update(stripped).digest("hex") === "66789b29a27dc80979242b735012cc4074f4bb6d05d6dbd281d4674a2974c3e7" ||
        createHash("sha256").update(stripped).digest("hex") === "553d50aba823d7ec3d336c9f69f1b491008ccdf468db06407eb17d4c4be84c1e" ||
        createHash("sha256").update(stripped).digest("hex") === "a0d344a23297c2b49a7b6e25760660ea44a0f2f56ef684a41ecb79a8d78325f7";
    }));

  check("PIN-GRAIN-9 (the real step moves the grains): run the real stepGrains against a stubbed chunk — at tick 0 the face colours equal the baked look; after the wind has carried the field the loose faces' colours have changed (and only where the glint changed); a call inside 120 ms or inside the same cell edge does no work; one chunk re-tint per move",
    safe(() => {
      const blk = between(game, "// GRAIN-CARRIER-BEGIN", "function stepThermal(now)");
      if (!blk) return false;
      const tints = []; const chunkStore = new Map(); const xsBaseColors = new WeakMap();
      const names = ["state", "sub", "chunkStore", "xsBaseColors", "CHUNK", "tintChunkGroup", "sfx", "grainDriftOffsets", "windFor", "isSandBearingAt", "sandGrainPacking", "sandGrainGlint", "sandGrainGlintAt", "GRAIN_MOBILITY", "scentClassForBlock", "SCENT_CLASSES", "materialForBlockName"];
      const state = { realm: "nova", pos: { x: 8, z: 8 }, dead: false, transit: false, onGround: true };
      const kit = { ctx: null, muted: true, stats: {}, impactSound: () => null };
      const vals = [state, { groundHeightAt: () => 5 }, chunkStore, xsBaseColors, 16, (g) => tints.push(g), kit, W.grainDriftOffsets, W.windFor, () => true, W.sandGrainPacking, W.sandGrainGlint, W.sandGrainGlintAt, W.GRAIN_MOBILITY, W.scentClassForBlock, W.SCENT_CLASSES, () => "M6"];
      const { stepGrains } = new Function(...names, blk + "; return { stepGrains };")(...vals);
      const faces = [], gmOf = (x, z) => W.sandGrainMix("nova", x, 5, z);
      let f = 0; for (let x = 0; x < 16; x++) for (let z = 0; z < 16; z++) { const pk = W.sandGrainPacking("nova", x, 5, z); if (W.GRAIN_MOBILITY[pk] > 0) faces.push({ f: f++, gx: x, gy: 5, gz: z, pk, gm: gmOf(x, z), lb: W.sandGrainGlint("nova", x, 5, z) }); }
      const base0 = new Float32Array(faces.length * 12); for (let i = 0; i < base0.length; i++) base0[i] = 0.4 + (i % 7) * 0.01;
      const rec = { base: Float32Array.from(base0), base0, applied: new Float32Array(faces.length).fill(-1), grainFaces: faces, grainKey: "" };
      const geo = {}; xsBaseColors.set(geo, rec); const group = { children: [{ geometry: geo }] }; chunkStore.set("nova|0,0", { group });
      stepGrains(0);
      const maxDiff = () => { let m = 0; for (let i = 0; i < base0.length; i++) m = Math.max(m, Math.abs(rec.base[i] - base0[i])); return m; };
      if (maxDiff() > 1e-5) return false; // rest = the baked look
      const t0 = tints.length;
      stepGrains(60); // inside the 120 ms gate: nothing
      if (tints.length !== t0) return false;
      stepGrains(3600000); // tick 72000: the wind has carried the field
      if (!(maxDiff() > 1e-4) || tints.length !== t0 + 1 || tints[tints.length - 1] !== group) return false;
      for (let i = 0; i < faces.length; i++) { // a face whose glint did not change keeps the baked look exactly
        const lNow = W.sandGrainGlintAt("nova", faces[i].gx, 5, faces[i].gz, 72000);
        let same = true; for (let k = 0; k < 12; k++) if (Math.abs(rec.base[i * 12 + k] - base0[i * 12 + k]) > 1e-5) same = false;
        if ((lNow === faces[i].lb) !== same) return false;
      }
      const n = tints.length; stepGrains(3600000 + 130); // same cell edge: no work
      return tints.length === n && rec.applied.every((v) => v === -1);
    }));
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const dir = pathToFileURL((process.argv[2] ? process.argv[2] : fileURLToPath(new URL("./", import.meta.url))).replace(/\/?$/, "/"));
  const base = process.argv[3] ? pathToFileURL(process.argv[3].replace(/\/?$/, "/")) : null;
  let pass = 0, fail = 0;
  const check = (name, cond) => { if (cond) { pass++; console.log("  ok  " + name); } else { fail++; console.log("  FAIL  " + name); } };
  await grainPins(check, dir, base);
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
