// ROW5-TO (EE 4768): PIN-R5T-* — World geometry wg7+wg8+wg9 (row 5):
// the missing touch->sound (To) leg at the wg8 terrain-contact seam
// (the fox's landing on the generated terrain surface). Touch only.
// runRow5To(gameUrl) reads one tree's game3.js (+ its world.js beside
// it) and returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368 (the base).
// On demo368 every leg pin (0-4) must FAIL by name and the GUARD must
// PASS.
import { readFileSync } from "node:fs";

export async function runRow5To(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b, i); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS"), j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { IMPACT_MATERIALS, materialForBlockName };")();
  } catch (err) { IMP = null; }
  const pure = block("// ROW5TO-BEGIN", "// ROW5TO-END");
  const rt = block("// ROW5-RUNTIME-BEGIN", "// ROW5-RUNTIME-END");
  let P = null;
  if (pure && IMP) {
    try {
      P = new Function("materialForBlockName", pure + "\nreturn { ROW5_TO, ROW5_TOUCH, ROW5_GAP_MS, row5TerrainContact, row5TouchEdge, playRow5Touch };")(IMP.materialForBlockName);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW5TO-BEGIN");
  pin("PIN-R5T-0: game3.js carries the ROW5TO pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 5, leg To only, and the wg8 terrain-contact seam (heightAt at the landing edge) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") && P.ROW5_TO.row === 5 && P.ROW5_TO.legs === "To" &&
      /wg8 terrain-contact seam/.test(P.ROW5_TO.site) && /heightAt/.test(P.ROW5_TO.site) && /landing edge/.test(P.ROW5_TO.site));

  let id = false, idNote = "";
  if (P) {
    const s = P.row5TerrainContact({ groundY: 6, h: 6, edited: false, ground: "STONE", deltaH: 1 });
    id = !!s && s.material === IMP.materialForBlockName("STONE") && s.h === 6 && s.deltaH === 1 &&
      P.row5TerrainContact({ groundY: 7, h: 6, edited: false, ground: "WOOD" }) === null &&   // standing on something above the surface (a placed block, a tree)
      P.row5TerrainContact({ groundY: 3, h: 6, edited: false, ground: "STONE" }) === null &&  // a cave / tunnel floor below it
      P.row5TerrainContact({ groundY: 6, h: 6, edited: true, ground: "STONE" }) === null &&   // an edited column
      P.row5TerrainContact({ groundY: 6, h: 6, edited: false, ground: "WATER" }) === null && P.row5TerrainContact(null) === null;
    idNote = `surface STONE -> ${s && s.material}`;
  }
  pin("PIN-R5T-1: the wg identity M4 said was missing: row5TerrainContact accepts only the column's generated top (groundY === heightAt, the column unedited) and refuses anything above it (placed block, tree), below it (cave/tunnel floor), an edited column, water or air; the material is the terrain block's own through materialForBlockName", id, idNote);

  let ed = false, edNote = "";
  if (P) {
    const a = { h: 6, material: "M3" }, b = { h: 5, material: "M3" }, c = { h: 9, material: "M3" };
    const st = P.row5TouchEdge(a, b, true), up = P.row5TouchEdge(b, c, false), lv = P.row5TouchEdge(a, a, false), lq = P.row5TouchEdge(a, a, true), first = P.row5TouchEdge(null, a, false);
    const hits = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...x) => { hits.push(x); return { ok: 1 }; } };
    P.playRow5Touch(kit, b, st); P.playRow5Touch(kit, a, lv);
    ed = st && st.kind === "step" && st.action === "A8" && Math.abs(st.force - 0.3) < 1e-9 && st.dh === -1 &&
      up && up.kind === "step" && Math.abs(up.force - 0.4) < 1e-9 && lv && lv.kind === "land" && lv.action === "A5" && lv.force === 0.3 &&
      lq === null && first && first.kind === "land" && P.row5TouchEdge(a, null, false) === null &&
      hits.length === 2 && hits[0][0] === "M3" && hits[0][1] === "A8" && hits[1][1] === "A5" && kit.stats.r5TerrainSteps === 1 && kit.stats.r5TerrainLands === 1 &&
      P.playRow5Touch(null, a, lv) === null && !/palette|row101|m4Touch\(|m4bTouch\(/.test(pure.replace(/\/\/.*$/gm, ""));
    edNote = `step ${st && st.force}, climb ${up && up.force}, level ${lv && lv.kind}, level+Q2 ${lq}`;
  }
  pin("PIN-R5T-2: the edge is the fox meeting the geometry: a changed surface height plays A8 step (0.2 + 0.1 x |dh|, capped at 2 blocks) even under Q2's thud; a level landing plays A5 land (0.3) only where Q2 stayed silent; no surface, no touch; counted in sfx.stats.r5TerrainSteps / r5TerrainLands through kit.impactSound; nothing reads the palette (not Row 101's)", ed, edNote);

  // the runtime on the real geometry: a wg8-driven step in Logos
  let run = false, runNote = "";
  if (P && rt) {
    try {
      const sub = new W.Subspace();
      const realm = "logos";
      let col = null;
      for (let x = -150; x < 150 && !col; x++) for (let z = -150; z < 150 && !col; z += 3) {
        const a = W.heightAt(realm, x, z), b = W.heightAt(realm, x + 1, z);
        if (a !== b && W.deltaH(realm, x, z) !== W.deltaH(realm, x + 1, z) && W.baseHeightAt(realm, x, z) === W.baseHeightAt(realm, x + 1, z) && W.mountainLiftAt(realm, x, z) === W.mountainLiftAt(realm, x + 1, z)) col = { x, z, a, b };
      }
      const state = { realm, pos: { x: col.x + 0.5, y: col.a + 2.0, z: col.z + 0.5 }, dead: false, transit: null, flying: false, gravDir: 1 };
      const hits = [];
      const sfx = { ctx: {}, muted: false, stats: {}, impactSound: (...x) => { hits.push(x); return { ok: 1 }; } };
      const R = new Function("state", "sub", "heightAt", "baseBlockAt", "BLOCK", "deltaH", "waterNow", "sfx", "materialForBlockName",
        pure + rt + "\nreturn { row5TerrainTouch, last: () => row5TouchLast };")(state, sub, W.heightAt, W.baseBlockAt, W.BLOCK, W.deltaH, { wet: false }, sfx, IMP.materialForBlockName);
      R.row5TerrainTouch(true, false, false, 1000);           // standing on the first column: no touch
      R.row5TerrainTouch(true, false, false, 1016);           // still standing: no touch
      const quiet = hits.length;
      state.pos.x = col.x + 1.5; state.pos.y = col.b + 2.0;    // hop across onto the next column (airborne frames are not grounded)
      R.row5TerrainTouch(false, false, false, 1100);
      R.row5TerrainTouch(true, true, false, 1300);             // the landing edge
      R.row5TerrainTouch(true, false, false, 1316);            // standing after: no repeat
      const l = R.last();
      run = quiet === 0 && hits.length === 1 && hits[0][1] === "A8" && l && l.kind === "step" && l.dh === col.b - col.a &&
        hits[0][0] === IMP.materialForBlockName(Object.keys(W.BLOCK).find((k) => W.BLOCK[k] === W.baseBlockAt(sub, realm, col.x + 1, col.b, col.z))) &&
        sfx.stats.r5TerrainSteps === 1;
      runNote = `logos (${col.x},${col.z}) h ${col.a} -> (${col.x + 1},${col.z}) h ${col.b} (deltaH ${W.deltaH(realm, col.x, col.z)} -> ${W.deltaH(realm, col.x + 1, col.z)}): ${l && l.kind} ${l && l.ground} ${hits.map((h) => h[0] + "/" + h[1]).join(",")}`;
    } catch (err) { runNote = String(err); }
  }
  pin("PIN-R5T-3: the runtime on the real geometry: on a Logos column pair whose heights differ only by wg8's deltaH, standing plays nothing, the hop's landing edge plays one A8 step on the landed terrain block's own material, and standing after does not repeat", run, runNote);

  const ph = block("const wasGround = state.onGround;", "state._lean");
  pin("PIN-R5T-4: the leg is wired at the landing seam: the physics step records whether Q2's landing sounded (row5Q2 = dmg > 0 || descent >= 1) and calls row5TerrainTouch(state.onGround, landedY && state.onGround && !wasGround, row5Q2, now) every frame; the runtime re-reads the column only when it changes, through heightAt, sub.groundHeightAt and baseBlockAt; readable in play (terrainTouch5 hook)",
    !!ph && !!rt && ph.includes("row5Q2 = dmg > 0 || descent >= 1;") && ph.includes("row5TerrainTouch(state.onGround, landedY && state.onGround && !wasGround, row5Q2, performance.now())") &&
      rt.includes("const h = heightAt(state.realm, bx, bz);") && rt.includes("sub.groundHeightAt(state.realm, bx, bz) !== h") && rt.includes("if (key === row5Key) return row5Cur;") &&
      g.includes("terrainTouch5: () => row5TouchLast || null"));

  pin("PIN-R5T-G (GUARD): row 5's standing geometry stands as shipped — wg8's |deltaH| <= 2 subtlety bound on a sample, heightAt pure (same column twice), Q2's landing sound line unchanged, and M4_ROWS[5] stays seam:null",
    (() => { for (let x = -40; x < 40; x += 3) for (let z = -40; z < 40; z += 5) if (Math.abs(W.deltaH("logos", x, z)) > 2) return false; return true; })() &&
      W.heightAt("logos", 12, 34) === W.heightAt("logos", 12, 34) &&
      g.includes('else if (descent >= 1) sfx.impactSound(landingSurfaceMaterial(), "A5", descent / 12, { fallHeight: descent });') &&
      g.includes('5: { fam: "M4-F2", feature: "World geometry wg7+wg8+wg9", seam: null'));

  return { pins };
}
