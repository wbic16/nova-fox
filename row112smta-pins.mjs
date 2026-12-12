// ROW-112-SMTA (EE 4113): PIN-R112-* — falling damage
// (row 112): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow112SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow112SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// ROW112SMTA-BEGIN", "// ROW112SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW112_SMTA, ROW112_FLASH_MS, row112FallScentClass, row112FallHex, row112FallShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW112SMTA-BEGIN");
  pin("PIN-R112-0: game3.js carries the ROW112SMTA block inside the Q4/M6 region (after ROW106SMTA-END, before Q4-END); its record names row 112, legs Sm+Ta, and the landing site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW106SMTA-END") &&
      P.ROW112_SMTA.row === 112 && P.ROW112_SMTA.legs === "Sm+Ta" &&
      /landing|fall/.test(P.ROW112_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row112FallScentClass("DIRT") === "S-EARTH" && P.row112FallScentClass("DIRT") === W.scentClassForBlock("DIRT") &&
      P.row112FallHex("DIRT") === W.SCENT_CLASSES["S-EARTH"].hex && P.row112FallHex("DIRT") === 0xa18264 &&
      P.row112FallScentClass("GRASS") === "S-GROWTH" && P.row112FallScentClass("STONE") === "S-STONE" &&
      P.row112FallScentClass("WATER") === "S-WATER" &&
      P.row112FallScentClass("NOPE") === null && P.row112FallScentClass("") === null && P.row112FallScentClass(null) === null &&
      !W.SCENT_CLASSES["S-EARTH"].state;
    smNote = `DIRT class ${P.row112FallScentClass("DIRT")} hex ${P.row112FallHex("DIRT")}`;
  }
  pin("PIN-R112-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the landing's own touch already names what the fall lands on (the shipped landing read resolves the ground block at the fox's column, and its sound names that surface at A5), so the landing resolves the ground block it lands on through the block resolver — row112FallScentClass(block) = scentClassForBlock(block), row112FallHex(block) = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class, no new block-table row, and never the generic red of the damage flash (that is shared hurt UI, not a scent class)", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row112FallShapeFrame({ block: "DIRT", descent: 1 });
    const fPart = P.row112FallShapeFrame({ block: "DIRT", descent: 5 });
    const fFull = P.row112FallShapeFrame({ block: "DIRT", descent: 12 });
    const fOver = P.row112FallShapeFrame({ block: "DIRT", descent: 25 });
    const rec = H.shapeRecipe("credit", { twelfths: 1 });
    ta1 = !!f1 && !!fPart && !!fFull && !!fOver && !!rec &&
      f1.verb === "FILL" && f1.family === rec.family && f1.primitive === rec.primitive &&
      f1.filledSegments === 1 && Math.abs(f1.fill - 1 / 12) < 1e-12 && f1.segments === 12 &&
      f1.descent === 1 && f1.block === "DIRT" &&
      fPart.filledSegments === 5 && Math.abs(fPart.fill - 5 / 12) < 1e-12 &&
      fFull.fill === 1 && fFull.filledSegments === 12 &&
      fOver.fill === 1 && fOver.filledSegments === 12 && fOver.descent === 25 &&
      f1.scentClass === "S-EARTH" && f1.hex === 0xa18264;
    taNote = f1 ? `fill ${f1.fill} fam ${f1.family} prim ${f1.primitive}` : "no frame";
  }
  pin("PIN-R112-2: the Ta frame resolves through the M6 resolver itself: row112FallShapeFrame keys shapeRecipe('credit') for the measure frame's own family, primitive and proportions, with verb FILL whose twelfths measure is keyed to the feature's own quantity: the fall's accumulated descent — one twelfth per unit of descent, capped at twelve, the descent itself riding the frame uncapped; the frame carries the Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row112FallShapeFrame(null) === null && P.row112FallShapeFrame(42) === null &&
      P.row112FallShapeFrame("fall") === null && P.row112FallShapeFrame({}) === null &&
      P.row112FallShapeFrame({ block: "DIRT" }) === null &&
      P.row112FallShapeFrame({ descent: 3 }) === null &&
      P.row112FallShapeFrame({ block: "", descent: 3 }) === null &&
      P.row112FallShapeFrame({ block: "NOPE", descent: 3 }) === null &&
      P.row112FallShapeFrame({ block: 7, descent: 3 }) === null &&
      P.row112FallShapeFrame({ block: "DIRT", descent: 0 }) === null &&
      P.row112FallShapeFrame({ block: "DIRT", descent: -1 }) === null &&
      P.row112FallShapeFrame({ block: "DIRT", descent: "3" }) === null &&
      P.row112FallShapeFrame({ block: "DIRT", descent: NaN }) === null &&
      P.row112FallShapeFrame({ block: "DIRT", descent: Infinity }) === null;
  }
  pin("PIN-R112-3: garbage answers null — no facts object, a missing or unknown landing block, or a non-numeric, non-finite or sub-one descent, resolves no frame", ta2);

  pin("PIN-R112-4: the Sm+Ta legs are rendered at the row's own event, not data-only. The landing itself fires row112FallFire on the single line after its shipped landing branch — the one seam both of the landing's outcomes (the damaging hurtPlayer call and the zero-damage A5 impact line) pass on their way out, the shipped branch itself byte-identical — and row112StepFall, called beside row106StepTouch in the frame loop, fades the fall glyph over the canvas over the landing window: a glyph wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row112FallLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    g.includes("if (typeof row112FallFire === \"function\") row112FallFire(descent, performance.now()); // ROW112") &&
      g.includes("row106StepTouch(now);") && g.includes("row112StepFall(now);") &&
      g.includes("function row112StepFall(now)") &&
      g.includes('g.className = "ba2-112-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row112FallLast = frame;") &&
      g.includes("fall112: () => row112FallLast || null"));

  pin("PIN-R112-G (GUARD): row 112's shipped legs stand as shipped — the damaging landing still calls hurtPlayer with the landing line (the row's Si flash, hearts and line, and its So hurt sound inside), the zero-damage landing still sounds its surface at A5 by descent (the row's To), the hard landing still lands its sound, and the fall still accumulates descent that fallDamageFor scales (the row's Ti)",
    g.includes('if (dmg > 0) hurtPlayer(dmg, null, "The landing bites') &&
      g.includes('else if (descent >= 1) sfx.impactSound(landingSurfaceMaterial(), "A5", descent / 12, { fallHeight: descent });') &&
      g.includes("if (!wasGround && Math.abs(prevVy) > 9) sfx.land();") &&
      g.includes("const dmg = fallDamageFor(descent);") &&
      typeof W.fallDamageFor === "function" && W.fallDamageFor(7) === 1 && W.fallDamageFor(4) === 0);

  return { pins };
}
