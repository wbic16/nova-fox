// ROW104-TOTA (EE 4161): PIN-R104-* — Graphics #4
// ExoSand presence (row 104): the missing touch->sound
// (To) and taste->shape (Ta) legs, pre-registered.
// runRow104ToTa(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the base). On demo368 every leg pin
// (0-4) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow104ToTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  // The shipped block-material resolver, extracted verbatim from this
  // tree's Q2 block (IMPACT_BLOCK_MATERIAL + materialForBlockName).
  let MB = null;
  try {
    const i = g.indexOf("const IMPACT_BLOCK_MATERIAL");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) MB = new Function(g.slice(i, j) + "; return { materialForBlockName };")();
  } catch (err) { MB = null; }

  // The shipped M6 shape resolver, extracted verbatim from this tree's
  // Q4 block (the row127smta-pins.mjs extraction precedent).
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// ROW104TOTA-BEGIN", "// ROW104TOTA-END");
  if (pure && MB && H) {
    try {
      P = new Function("materialForBlockName", "shapeRecipe", "sfx",
        pure + "\nreturn { ROW104_TOTA, ROW104_FLASH_MS, row104SandMaterial, row104PresenceFrame, playRow104Voice, row104PresenceStep, presenceLast: () => row104PresenceLast };")(
        MB.materialForBlockName, H.shapeRecipe, undefined);
    } catch (err) { P = null; }
  }
  const mkKit = () => { const calls = []; return { calls, ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } }; };

  const bi = g.indexOf("// ROW104TOTA-BEGIN");
  pin("PIN-R104-0: game3.js carries the ROW104TOTA block in the carrier region (after ROW103SOTO-END, before stepGrains — the grain-carrier home, outside the Q4 blocks, whose P9/P12 guards forbid a Q2 resolver call or a material field inside Q4); its record names row 104, legs To+Ta, and the thermal presence site in stepThermal",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW104_TOTA.row === 104 && P.ROW104_TOTA.legs === "To+Ta" &&
      /stepThermal|thermal presence/i.test(P.ROW104_TOTA.site));

  let m1 = false, mNote = "";
  if (P && MB) {
    m1 = P.row104SandMaterial() === "M6" && P.row104SandMaterial() === MB.materialForBlockName("SANDSTONE") &&
      MB.materialForBlockName("SANDSTONE") === "M6";
    mNote = `material ${P.row104SandMaterial()}`;
  }
  pin("PIN-R104-1: the voice's material is the sand's own substance through the shipped resolver: row104SandMaterial() = materialForBlockName('SANDSTONE') = M6 (earth/sand in the Q2 block table — the material the shipped grain carrier sounds and the m4Touch(51) seam resolves for sand) — pitched only from the realm musical table inside impactRecipe, never a hand pitch, never a hand hex, no new material or table row", m1, mNote);

  let f1 = false, fNote = "";
  if (P && H) {
    const a = P.row104PresenceFrame(0, 0), b = P.row104PresenceFrame(0.25, 9),
      c = P.row104PresenceFrame(0.5, 20), d = P.row104PresenceFrame(1, 41),
      e = P.row104PresenceFrame(2, 41);
    const rec = H.shapeRecipe("credit", { twelfths: 6 });
    f1 = !!a && !!b && !!c && !!d && !!e && !!rec &&
      a.twelfths === 0 && a.fill === 0 && a.warmCells === 0 &&
      b.twelfths === 3 && Math.abs(b.fill - 3 / 12) < 1e-12 && b.warmCells === 9 &&
      c.twelfths === 6 && c.filledSegments === 6 && c.segments === 12 &&
      c.family === "ANGULAR" && c.family === rec.family && c.primitive === "shield-hex" && c.primitive === rec.primitive &&
      c.verb === "FILL" && c.material === "M6" && Math.abs(c.fill - rec.fill) < 1e-12 &&
      d.twelfths === 12 && d.fill === 1 &&
      e.twelfths === 12 && e.fill === 1 && e.warmth === 2 &&
      P.row104PresenceFrame(null, 1) === null && P.row104PresenceFrame("1", 1) === null &&
      P.row104PresenceFrame(NaN, 1) === null && P.row104PresenceFrame(Infinity, 1) === null &&
      P.row104PresenceFrame(-0.1, 1) === null && P.row104PresenceFrame(0.5, -1) === null &&
      P.row104PresenceFrame(0.5, NaN) === null && P.row104PresenceFrame(undefined, 1) === null;
    fNote = c ? `tw@0.5 ${c.twelfths} fill ${c.fill} fam ${c.family}` : "no frame";
  }
  pin("PIN-R104-2: the presence frame is the row's own quantity, purely read, and its shape resolves through the M6 resolver itself: row104PresenceFrame(foxWarmth, warmCells) keys shapeRecipe('credit', {twelfths}) — family ANGULAR, primitive shield-hex, verb FILL — with twelfths keyed to the feature's own quantity: the fox's warmth on the sand (thermalWarmthAt at the fox's cell, the presence measure itself, capped at the shipped ambient cap THERMAL_AMBIENT_CAP = 1 for the twelfths measure while the warmth itself rides the frame uncapped; 0 -> 0, 0.25 -> 3, 0.5 -> 6, 1 -> 12); warmCells (the field's held-cell count) rides the frame; garbage (null/string/NaN/Infinity/undefined warmth, negative warmth or cells) resolves null", f1, fNote);

  let v1 = false, vNote = "";
  if (P) {
    const kit = mkKit();
    const rTo = P.playRow104Voice(kit, "to");
    const rBad = P.playRow104Voice(kit, "bogus"), rNull = P.playRow104Voice(null, "to");
    v1 = !!rTo && rBad === null && rNull === null &&
      kit.calls.length === 1 && kit.calls[0][0] === "M6" && kit.calls[0][1] === "A8" && kit.calls[0][2] === 0.2 &&
      kit.stats.presenceSteps104 === 1;
    vNote = `calls ${JSON.stringify(kit.calls)}`;
  }
  pin("PIN-R104-3: the To voice is the shipped step envelope on the sand's own material, counted under its own counter (the playGrainVoice grammar): To = impactSound(M6, 'A8', 0.2) counted presenceSteps104 — the step envelope: as the fox's presence deepens on the sand, the warmed ground takes one step per twelfth; an unknown leg or a missing kit sounds nothing", v1, vNote);

  let s1 = false, sNote = "";
  if (pure && MB && H) {
    try {
      const kit = mkKit();
      const Q = new Function("materialForBlockName", "shapeRecipe", "sfx",
        pure + "\nreturn { row104PresenceStep, presenceLast: () => row104PresenceLast };")(
        MB.materialForBlockName, H.shapeRecipe, kit);
      Q.row104PresenceStep(0, 0);          // first read: records the standing presence, fires nothing
      Q.row104PresenceStep(0, 5);          // same warmth: no edge (cells alone is not the measure)
      const afterCalm = kit.calls.length;
      Q.row104PresenceStep(0.5, 20);       // warmth deepens 0 -> 6 twelfths: To once
      const afterDeepen = kit.calls.length;
      Q.row104PresenceStep(0.5, 22);       // same warmth again: no edge
      Q.row104PresenceStep(0.25, 12);      // cooling: no To (a step sounds only as presence deepens)
      const afterCool = kit.calls.length;
      Q.row104PresenceStep(1, 41);         // deepens again to full: To once more
      s1 = afterCalm === 0 && afterDeepen === 1 && kit.calls[0][1] === "A8" &&
        afterCool === 1 && kit.calls.length === 2 && kit.calls[1][1] === "A8" &&
        kit.stats.presenceSteps104 === 2 &&
        Q.presenceLast().twelfths === 12 && Q.presenceLast().warmCells === 41;
      sNote = `calls ${JSON.stringify(kit.calls)}`;
    } catch (err) { s1 = false; sNote = String(err); }
  }
  pin("PIN-R104-4: the step fires at the row's own presence event, not per tick and never at load: row104PresenceStep's first read only records the standing presence (the M4b row 9 precedent); re-reading the same warmth sounds nothing; a deepening of the fox's warmth by twelfths sounds To (A8) once per deepening (cooling sounds nothing); the frame is recorded in row104PresenceLast, exposed by the presence104 play hook, and drawn by row104RenderPresence as the ba2-104 glyph whose fill height is the frame's FILL measure; the step is wired at the presence's own site — inside stepThermal on the 120 ms thermalTick, after applyThermalTint, reading thermalWarmthAt at the fox's cell and the field's held-cell count — and row104StepPresence fades the glyph in the frame loop beside stepThermal",
    s1 && g.includes("if (typeof row104PresenceTick === \"function\") row104PresenceTick(); // ROW104") &&
      g.includes("function row104PresenceTick()") &&
      g.includes("row104PresenceStep(thermalWarmthAt(xsThermalField, Math.floor(state.pos.x), Math.floor(state.pos.z)), xsThermalField.cells.size)") &&
      g.includes("presence104: () => row104PresenceLast || null") &&
      g.includes("row104StepPresence(now); // ROW104") &&
      g.includes("function row104RenderPresence(frame)") && g.includes("ba2-104-glyph"), sNote);

  pin("PIN-R104-G (GUARD): row 104's shipped legs stand as shipped — the warmth is still vertex colour rewritten in place on sand-bearing chunks (Si/Sm: applyThermalTint walks the field's cells and tintChunkGroup rewrites them), the ground still notices the fox exactly once (So: sfx.warmBreath at the thermalTick's firstWarm edge inside stepThermal), the field still warms and cools on the 120 ms thermalTick cadence (Ti: stepThermal's cadence gate and its thermalTick call stand byte-identical), the sand skill's own seam is untouched (row 51's m4Touch(51) at the SANDSTONE placement), and the M4 pass's own record stands unedited (M4_ROWS[104] seam:null — this row's voice rides its own block, as the grain carrier's did, never a forced M4 seam)",
    g.includes("function applyThermalTint()") &&
      g.includes("function tintChunkGroup(group)") &&
      g.includes("sfx.warmBreath({}); // Row 105 (W-2)") &&
      g.includes("if (now - xsThermalAt < 120) return;") &&
      g.includes("const ev = thermalTick(xsThermalField, sub, state.realm, state.pos.x, state.pos.z);") &&
      g.includes("if (block === BLOCK.SANDSTONE) m4Touch(51, { surface: blockMaterialOf(block) });") &&
      g.includes('104: { fam: "M4-F2", feature: "Graphics #4 ExoSand presence", seam: null'));

  return { pins };
}
