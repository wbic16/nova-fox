// ROW161-SOTOSMTATI (EE 4754): PIN-R161-* — Worldgen, large-scale
// caves and mountains (row 161): the missing sound (So), touch->sound
// (To), smell->color (Sm), taste->shape (Ta) and TIME (Ti) legs,
// keyed to the fox's meeting with the generated landform (the terrain
// under the fox, read through the shipped worldgen routes; generation
// untouched).
// runRow161SoToSmTaTi(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-6)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow161SoToSmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }
  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { IMPACT_MATERIALS, materialForBlockName };")();
  } catch (err) { IMP = null; }

  let P = null;
  const pure = block("// ROW161SOTOSMTATI-BEGIN", "// ROW161SOTOSMTATI-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "materialForBlockName", "IMPACT_MATERIALS", "MOUNTAIN_PEAK_LIFT", "WHISTLE_SEMITONES", "WHISTLE_BASE_HZ",
        pure + "\nreturn { ROW161_SOTOSMTATI, ROW161_TOUCH, ROW161_CAVE_DEPTH, ROW161_STEP_MS, ROW161_FADE_MS, row161TerrainFrame, row161Edge, playRow161, row161Stage };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, IMP.materialForBlockName, IMP.IMPACT_MATERIALS, W.MOUNTAIN_PEAK_LIFT, W.WHISTLE_SEMITONES, W.WHISTLE_BASE_HZ);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW161SOTOSMTATI-BEGIN");
  pin("PIN-R161-0: game3.js carries the ROW161SOTOSMTATI pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 161, legs So+To+Sm+Ta+Ti, and the terrain under the fox read through mountainLiftAt / caveBlockAt in animate() as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW161_SOTOSMTATI.row === 161 && P.ROW161_SOTOSMTATI.legs === "So+To+Sm+Ta+Ti" &&
      /mountainLiftAt/.test(P.ROW161_SOTOSMTATI.site) && /caveBlockAt/.test(P.ROW161_SOTOSMTATI.site) && /animate\(\)/.test(P.ROW161_SOTOSMTATI.site));

  // the real landform: find a lifted column and a carved cave cell in a high realm through world.js's own routes
  let real = null;
  try {
    const realm = "ashfall";
    let liftCol = null, caveCell = null;
    for (let x = -400; x <= 400 && (!liftCol || !caveCell); x += 7) {
      for (let z = -400; z <= 400 && (!liftCol || !caveCell); z += 7) {
        if (!liftCol) { const l = W.mountainLiftAt(realm, x, z); if (l >= 8) liftCol = { x, z, lift: l }; }
        if (!caveCell) {
          const h = W.heightAt(realm, x, z);
          for (let y = 3; y < h - 3; y++) if (W.caveBlockAt(realm, x, y, z, h) === W.BLOCK.AIR && W.caveBlockAt(realm, x, y - 1, z, h) !== W.BLOCK.AIR) { caveCell = { x, z, feetY: y, depth: h - y }; break; }
        }
      }
    }
    real = { liftCol, caveCell };
  } catch (err) { real = null; }

  let ta = false, taNote = "";
  if (P && H) {
    const pk = W.MOUNTAIN_PEAK_LIFT;
    const r0 = P.row161TerrainFrame({ lift: 0, inCave: false, depth: 0, ground: "GRASS" });
    const rh = P.row161TerrainFrame({ lift: Math.round(pk / 2), inCave: false, ground: "STONE" });
    const rp = P.row161TerrainFrame({ lift: pk, inCave: false, ground: "STONE" });
    const c5 = P.row161TerrainFrame({ lift: 9, inCave: true, depth: 5, ground: "STONE" });
    const c20 = P.row161TerrainFrame({ lift: 0, inCave: true, depth: 20, ground: "STONE" });
    const rr = real && real.liftCol ? P.row161TerrainFrame({ lift: real.liftCol.lift, inCave: false, ground: "STONE" }) : null;
    const rc = real && real.caveCell ? P.row161TerrainFrame({ lift: 0, inCave: true, depth: real.caveCell.depth, ground: "STONE" }) : null;
    ta = r0 === null && !!rh && !!rp && !!c5 && !!c20 && !!rr && !!rc &&
      rh.kind === "range" && rh.twelfths === Math.round(12 * Math.round(pk / 2) / pk) && rp.twelfths === 12 &&
      c5.kind === "cave" && c5.twelfths === 6 && c20.twelfths === 12 && P.ROW161_CAVE_DEPTH === 10 &&
      rp.family === "ANGULAR" && H.m6FamilyOf("block") === "ANGULAR" && rp.primitive === "cube" && rp.verb === "FILL" && rp.segments === 12 &&
      rr.lift === real.liftCol.lift && rc.kind === "cave";
    taNote = `real lift ${real && real.liftCol && real.liftCol.lift} @(${real && real.liftCol && real.liftCol.x},${real && real.liftCol && real.liftCol.z}) tw ${rr && rr.twelfths}; real cave depth ${real && real.caveCell && real.caveCell.depth} tw ${rc && rc.twelfths}`;
  }
  pin("PIN-R161-1: the Ta frame is the landform's own measure: on a range lift / MOUNTAIN_PEAK_LIFT, in a cave depth / ROW161_CAVE_DEPTH (10), in twelfths (at least 1; a cave wins over the lift above it; flat unlifted ground is not this row's — null), through GROK-1C's terrain rule shapeRecipe('block') -> ANGULAR cube, verb FILL, 12 segments; exercised on a real lifted column and a real carved cave cell found through world.js's mountainLiftAt / caveBlockAt", ta, taNote);

  let sm = false, smNote = "";
  if (P) {
    const fs = P.row161TerrainFrame({ lift: 9, ground: "STONE" }), fg = P.row161TerrainFrame({ lift: 9, ground: "GRASS" }), fn = P.row161TerrainFrame({ lift: 9, ground: "" });
    sm = fs.scentClass === "S-STONE" && fs.scentClass === W.scentClassForBlock("STONE") && fs.hex === W.SCENT_CLASSES["S-STONE"].hex && fs.alpha === W.SCENT_UI_ALPHA_MAX &&
      fg.scentClass === "S-GROWTH" && fn.scentClass === null && fn.hex === null && !/0x[0-9a-f]{6}|#[0-9a-f]{6}/i.test(pure);
    smNote = `STONE ${fs.scentClass} GRASS ${fg.scentClass}`;
  }
  pin("PIN-R161-2: the Sm class is the terrain's own kind through GROK-1B's block rows: scentClassForBlock(the block the fox stands on) — a range's stone S-STONE, its grass S-GROWTH; unknown ground null; hex only from SCENT_CLASSES at the SCENT_UI_ALPHA_MAX cap; no hex literal", sm, smNote);

  let so = false, soNote = "";
  if (P && IMP) {
    const noise = [], tones = [], hits = [];
    const kit = { ctx: {}, muted: false, stats: {}, noise: (o) => noise.push(o), tone: (hz, o) => tones.push([hz, o]), impactSound: (...a) => { hits.push(a); return { ok: 1 }; } };
    const lo = P.row161TerrainFrame({ lift: 2, ground: "STONE" }), hi = P.row161TerrainFrame({ lift: 17, ground: "STONE" });
    const cs = P.row161TerrainFrame({ inCave: true, depth: 2, ground: "STONE" }), cd = P.row161TerrainFrame({ inCave: true, depth: 10, ground: "GRASS" });
    P.playRow161(kit, lo); P.playRow161(kit, hi); P.playRow161(kit, cs); P.playRow161(kit, cd);
    so = noise.length === 2 && tones.length === 2 && noise[1].freq > noise[0].freq && noise[0].type === "bandpass" &&
      tones[1][0] < tones[0][0] && Math.abs(tones[1][0] - IMP.IMPACT_MATERIALS.M3.bodyHz * 0.6) < 1e-9 &&
      hits.length === 4 && hits.every((h) => h[1] === "A8") && hits[0][0] === IMP.materialForBlockName("STONE") && hits[3][0] === IMP.materialForBlockName("GRASS") &&
      Math.abs(hits[1][2] - 0.5) < 1e-9 && kit.stats.terrainVoices161 === 4 && kit.stats.r161TerrainTouches === 4 && P.playRow161(null, lo) === null &&
      !/footfall|captainPegStrike|strikeHit|m5Seam|playBeat/.test(pure.replace(/\/\/.*$/gm, ""));
    soNote = `wind ${noise.map((n) => n.freq.toFixed(0)).join("<")}Hz, rock ${tones.map((t) => t[0].toFixed(0)).join(">")}Hz`;
  }
  pin("PIN-R161-3: the So + To legs are the landform's own: on a range a bandpass wind through kit.noise on the realm WHISTLE table at degree = twelfths (higher with the lift), in a cave a triangle rock hum through kit.tone at the stone body (M3 bodyHz) lowered by the depth share — counted in sfx.stats.terrainVoices161; and the row's own record ROW161_TOUCH (A8 at 0.2 + 0.3 x share; M4_ROWS[161] stays seam:null) on the ground block (materialForBlockName), counted in sfx.stats.r161TerrainTouches; no footfall / strike / beat re-labelled", so, soNote);

  let ti = false, tiNote = "";
  if (P) {
    const E = P.row161Edge, S = P.row161Stage, T = P.ROW161_STEP_MS;
    const a = P.row161TerrainFrame({ lift: 9, ground: "STONE" }), b = P.row161TerrainFrame({ lift: 17, ground: "STONE" }), c = P.row161TerrainFrame({ inCave: true, depth: 9, ground: "STONE" });
    ti = E(null, a) === "enter" && E(a, a) === null && E(a, b) === "band" && E(a, c) === "enter" && E(a, null) === null &&
      S(0, 7, 0) === 1 && S(0, 7, T) === 2 && S(0, 7, 6 * T) === 7 && S(0, 7, 99 * T) === 7 && S(3, 9, 0) === 4 && S(9, 4, 0) === 4 &&
      T === 150 && P.ROW161_FADE_MS === 600;
    tiNote = `stage 0->7: ${[0, 1, 2, 3, 4, 5, 6].map((k) => S(0, 7, k * T)).join(",")}`;
  }
  pin("PIN-R161-4: the Ti leg is staged on the fox's meeting: row161Edge reports 'enter' on stepping onto large terrain (or switching range/cave) and 'band' on crossing a twelfth, nothing while it holds; row161Stage lights the ground mark one segment per ROW161_STEP_MS (150 ms) from where it stood up to the measure and holds there; a fall in the measure drops at once; leaving fades over ROW161_FADE_MS (600 ms)", ti, tiNote);

  const rt = block("// ROW161-RUNTIME-BEGIN", "// ROW161-RUNTIME-END");
  pin("PIN-R161-5: the terrain is read through the shipped worldgen routes at the fox's own column and feet cell, only when they change: mountainLiftAt(state.realm, bx, bz), caveBlockAt(state.realm, bx, feetY, bz, h) === BLOCK.AIR, heightAt for the rock overhead, baseBlockAt for the ground block — world.js is read, never written, and carries no ROW161 code",
    !!rt && rt.includes("mountainLiftAt(state.realm, bx, bz)") && rt.includes("caveBlockAt(state.realm, bx, feetY, bz, h) === BLOCK.AIR") &&
      rt.includes("const h = heightAt(state.realm, bx, bz);") && rt.includes("baseBlockAt(sub, state.realm, bx, groundY, bz)") &&
      rt.includes("if (key === row161Key) return row161Frame;") &&
      !/ROW161|row161/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")));

  const an = block("function animate() {", "humTick(now);");
  pin("PIN-R161-6: the legs are wired where the fox meets the terrain: animate() steps row161StepTerrain(now); on an edge it plays playRow161 once the audio context exists (gated by ROW161_VOICE_GAP_MS); the 12-segment ground mark at the fox's feet wears the frame's hex, lit to row161Stage's count, fades on leaving and hides after; readable in play (terrain161 hook)",
    !!rt && !!an && an.includes("row161StepTerrain(now)") &&
      rt.includes("row161Edge(row161Prev, f)") && rt.includes("kit && kit.ctx && now - row161LastVoiceAt >= ROW161_VOICE_GAP_MS") && rt.includes("playRow161(kit, f)") &&
      rt.includes("row161Stage(row161StageFrom, f.twelfths, now - row161StageAt)") && rt.includes("segs[i].material.color.setHex(f.hex)") &&
      rt.includes("i < row161Lit ? f.alpha") && rt.includes("(now - row161LeftAt) / ROW161_FADE_MS") && rt.includes("row161Mark.visible = false") &&
      g.includes("terrain161: () => row161TerrainLast || null"));

  pin("PIN-R161-G (GUARD): row 161's shipped legs stand as shipped — world.js's MOUNTAIN_CELL 112 / MOUNTAIN_PEAK_LIFT 17, mountainLiftAt and caveBlockAt are exported and pure (the same column reads the same lift twice), the Workshop stays flat, and M4_ROWS[161] stays seam:null",
    W.MOUNTAIN_CELL === 112 && W.MOUNTAIN_PEAK_LIFT === 17 && typeof W.mountainLiftAt === "function" && typeof W.caveBlockAt === "function" &&
      W.mountainLiftAt("ashfall", 300, 300) === W.mountainLiftAt("ashfall", 300, 300) && W.mountainLiftAt("workshop", 300, 300) === 0 &&
      g.includes('161: { fam: "M4-F2", feature: "Worldgen caves & mountains", seam: null'));

  return { pins };
}
