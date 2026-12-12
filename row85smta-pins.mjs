// ROW-85-SMTA (EE 4079): PIN-R85-* — mouse auto-capture
// (first form) (row 85): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow85SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow85SmTa(gameUrl) {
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
  const pure = block("// ROW85SMTA-BEGIN", "// ROW85SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW85_SMTA, ROW85_CAPTURE_BLOCK, ROW85_FLASH_MS, row85CaptureScentClass, row85CaptureHex, row85CaptureShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW85SMTA-BEGIN");
  pin("PIN-R85-0: game3.js carries the ROW85SMTA block inside the Q4/M6 region (after ROW83SMTA-END, before Q4-END); its record names row 85, legs Sm+Ta, block WOOD, and the m4CaptureContact site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW83SMTA-END") &&
      P.ROW85_SMTA.row === 85 && P.ROW85_SMTA.legs === "Sm+Ta" && P.ROW85_SMTA.block === "WOOD" &&
      /m4CaptureContact/.test(P.ROW85_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.ROW85_CAPTURE_BLOCK === "WOOD" &&
      P.row85CaptureScentClass("WOOD") === "S-GROWTH" && P.row85CaptureScentClass("WOOD") === W.scentClassForBlock("WOOD") &&
      P.row85CaptureHex("WOOD") === W.SCENT_CLASSES["S-GROWTH"].hex && P.row85CaptureHex("WOOD") === 0x7fae5a &&
      !W.SCENT_CLASSES["S-GROWTH"].state &&
      P.row85CaptureScentClass("STONE") === null && P.row85CaptureScentClass("CRYSTAL") === null && P.row85CaptureHex("STONE") === null &&
      g.includes('85: { fam: "M4-F5"') && g.includes("F-GAME-123 mouse auto-capture") && g.includes('mat: "blockname:WOOD"');
    smNote = `class ${P.row85CaptureScentClass("WOOD")} hex ${P.row85CaptureHex("WOOD")}`;
  }
  pin("PIN-R85-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the row's own M4 entry names F-GAME-123 mouse auto-capture with material 'blockname:WOOD' (the capture contact's own stuff), and GROK-1B's block table names WOOD S-GROWTH; so row85CaptureScentClass('WOOD') = scentClassForBlock('WOOD') = S-GROWTH, row85CaptureHex() = SCENT_CLASSES[cls].hex (anchor #7fae5a), never a hand-written hex, never a state-marked class, gated to the WOOD block only, and no new block-table row added", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row85CaptureShapeFrame({ block: "WOOD", captures: 1 });
    const f12 = P.row85CaptureShapeFrame({ block: "WOOD", captures: 12 });
    const f37 = P.row85CaptureShapeFrame({ block: "WOOD", captures: 37 });
    const rec = H.shapeRecipe("block");
    ta1 = !!f1 && !!f12 && !!f37 && !!rec &&
      f1.verb === "FILL" && f1.family === "ANGULAR" && f1.family === rec.family &&
      f1.primitive === "cube" && f1.primitive === rec.primitive &&
      Math.abs(f1.fill - 1 / 12) < 1e-12 &&
      f1.filledSegments === 1 && f1.segments === 12 &&
      f1.captures === 1 && f1.block === "WOOD" &&
      f12.fill === 1 && f12.filledSegments === 12 &&
      f37.fill === 1 && f37.filledSegments === 12 && f37.captures === 37 &&
      f1.scentClass === "S-GROWTH" && f1.hex === 0x7fae5a && P.ROW85_FLASH_MS === 750;
    taNote = f1 ? `fill ${f1.fill} prim ${f1.primitive}` : "no frame";
  }
  pin("PIN-R85-2: the Ta frame resolves through the M6 resolver itself: row85CaptureShapeFrame keys shapeRecipe('block') — family ANGULAR, primitive cube, the block's own codified proportions — verb FILL, with the twelfths keyed to the feature's own quantity: this session's own auto-capture count (one twelfth per cause==='auto' capture, capped at twelve; the count itself rides the frame uncapped), and the frame carries the row's Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row85CaptureShapeFrame(null) === null && P.row85CaptureShapeFrame(42) === null &&
      P.row85CaptureShapeFrame("WOOD") === null && P.row85CaptureShapeFrame({}) === null &&
      P.row85CaptureShapeFrame({ block: "STONE", captures: 1 }) === null &&
      P.row85CaptureShapeFrame({ block: "WOOD", captures: "3" }) === null &&
      P.row85CaptureShapeFrame({ block: "WOOD", captures: -1 }) === null &&
      P.row85CaptureShapeFrame({ block: "WOOD", captures: 0 }) === null &&
      P.row85CaptureShapeFrame({ block: "WOOD", captures: 1.5 }) === null &&
      P.row85CaptureShapeFrame({ block: "WOOD" }) === null &&
      P.row85CaptureShapeFrame({ captures: 1 }) === null;
  }
  pin("PIN-R85-3: garbage answers null — no facts object, a block that is not this row's WOOD, or a non-integer/non-positive capture count, resolves no frame", ta2);

  pin("PIN-R85-4: the Sm+Ta legs are rendered at the row's own event, not data-only. m4CaptureContact's cause==='auto' branch fires row85CaptureFire beside the shipped M4 touch; row85StepCapture, called beside autoCaptureStep in the frame loop, draws the capture glyph on the row's own surface (the screen the lock takes): a cube glyph wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row85CaptureLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    funcBody("m4CaptureContact").includes("row85CaptureFire(performance.now())") &&
      g.includes("autoCaptureStep(now);") && g.includes("row85StepCapture(now);") &&
      g.includes("function row85StepCapture(now)") &&
      g.includes('g.className = "ba2-85-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row85CaptureLast = frame;") &&
      g.includes("capture85: () => row85CaptureLast || null"));

  pin("PIN-R85-G (GUARD): row 85's shipped legs stand as shipped — autoCaptureStep still locks via lockPointer on motion and still releases after AUTO_CAPTURE_RELEASE_MS stillness (the row's Si/Ti), m4CaptureContact still fires m4Touch(85, {}) when cause==='auto' (the row's To), and the pointerlockchange capture edge still sounds m5Seam(85, \"ui\", \"press\") (the row's So)",
    funcBody("autoCaptureStep").includes("lockPointer();") &&
      funcBody("autoCaptureStep").includes("now - autoCap.stillSince >= AUTO_CAPTURE_RELEASE_MS") &&
      funcBody("m4CaptureContact").includes('m4Touch(85, {});') &&
      funcBody("m4CaptureContact").includes('cause === "auto"') &&
      g.includes('m5Seam(85, "ui", "press");'));

  return { pins };
}
