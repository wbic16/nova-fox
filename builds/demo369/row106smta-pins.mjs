// ROW-106-SMTA (EE 4108): PIN-R106-* — phone screen
// busyness fix (row 106): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow106SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow106SmTa(gameUrl) {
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
  const pure = block("// ROW106SMTA-BEGIN", "// ROW106SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW106_SMTA, ROW106_FLASH_MS, row106TouchScentClass, row106TouchHex, row106TouchShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW106SMTA-BEGIN");
  pin("PIN-R106-0: game3.js carries the ROW106SMTA block inside the Q4/M6 region (after ROW100SMTA-END, before Q4-END); its record names row 106, legs Sm+Ta, and the touch-row press site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW100SMTA-END") &&
      P.ROW106_SMTA.row === 106 && P.ROW106_SMTA.legs === "Sm+Ta" &&
      /tBtn|touch row/.test(P.ROW106_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row106TouchScentClass("DIRT") === "S-EARTH" && P.row106TouchScentClass("DIRT") === W.scentClassForBlock("DIRT") &&
      P.row106TouchHex("DIRT") === W.SCENT_CLASSES["S-EARTH"].hex && P.row106TouchHex("DIRT") === 0xa18264 &&
      P.row106TouchScentClass("GRASS") === "S-GROWTH" && P.row106TouchScentClass("STONE") === "S-STONE" &&
      P.row106TouchScentClass("WATER") === "S-WATER" &&
      P.row106TouchScentClass("NOPE") === null && P.row106TouchScentClass("") === null && P.row106TouchScentClass(null) === null &&
      !W.SCENT_CLASSES["S-EARTH"].state;
    smNote = `DIRT class ${P.row106TouchScentClass("DIRT")} hex ${P.row106TouchHex("DIRT")}`;
  }
  pin("PIN-R106-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the touch row's own touch record names its material ground (M4B_ASSIGN 106, A4/ground, 0.45 — the shipped ground default, M6 earth), so the press resolves the ground block standing under the fox at the press through the block resolver — row106TouchScentClass(block) = scentClassForBlock(block), row106TouchHex(block) = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class, no new block-table row, and never the recall slot's metal glow (that is row 109's leg)", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row106TouchShapeFrame({ block: "DIRT", presses: 1 });
    const fPart = P.row106TouchShapeFrame({ block: "DIRT", presses: 5 });
    const fFull = P.row106TouchShapeFrame({ block: "DIRT", presses: 12 });
    const fOver = P.row106TouchShapeFrame({ block: "DIRT", presses: 25 });
    const rec = H.shapeRecipe("credit", { twelfths: 1 });
    ta1 = !!f1 && !!fPart && !!fFull && !!fOver && !!rec &&
      f1.verb === "FILL" && f1.family === rec.family && f1.primitive === rec.primitive &&
      f1.filledSegments === 1 && Math.abs(f1.fill - 1 / 12) < 1e-12 && f1.segments === 12 &&
      f1.presses === 1 && f1.block === "DIRT" &&
      fPart.filledSegments === 5 && Math.abs(fPart.fill - 5 / 12) < 1e-12 &&
      fFull.fill === 1 && fFull.filledSegments === 12 &&
      fOver.fill === 1 && fOver.filledSegments === 12 && fOver.presses === 25 &&
      f1.scentClass === "S-EARTH" && f1.hex === 0xa18264;
    taNote = f1 ? `fill ${f1.fill} fam ${f1.family} prim ${f1.primitive}` : "no frame";
  }
  pin("PIN-R106-2: the Ta frame resolves through the M6 resolver itself: row106TouchShapeFrame keys shapeRecipe('credit') for the measure frame's own family, primitive and proportions, with verb FILL whose twelfths measure is keyed to the feature's own quantity: this session's touch-row presses — one twelfth per press, capped at twelve, the press count itself riding the frame uncapped; the frame carries the Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row106TouchShapeFrame(null) === null && P.row106TouchShapeFrame(42) === null &&
      P.row106TouchShapeFrame("press") === null && P.row106TouchShapeFrame({}) === null &&
      P.row106TouchShapeFrame({ block: "DIRT" }) === null &&
      P.row106TouchShapeFrame({ presses: 3 }) === null &&
      P.row106TouchShapeFrame({ block: "", presses: 3 }) === null &&
      P.row106TouchShapeFrame({ block: "NOPE", presses: 3 }) === null &&
      P.row106TouchShapeFrame({ block: 7, presses: 3 }) === null &&
      P.row106TouchShapeFrame({ block: "DIRT", presses: 0 }) === null &&
      P.row106TouchShapeFrame({ block: "DIRT", presses: -1 }) === null &&
      P.row106TouchShapeFrame({ block: "DIRT", presses: 1.5 }) === null &&
      P.row106TouchShapeFrame({ block: "DIRT", presses: "3" }) === null &&
      P.row106TouchShapeFrame({ block: "DIRT", presses: NaN }) === null;
  }
  pin("PIN-R106-3: garbage answers null — no facts object, a missing or unknown ground block, or a non-integer, non-numeric or sub-one press count, resolves no frame", ta2);

  pin("PIN-R106-4: the Sm+Ta legs are rendered at the row's own event, not data-only. The touch row's own handlers fire row106TouchFire at their own press, beside the shipped m4bTouch(106): inside tBtn for the dock buttons in M4B_TOUCH_ROW, at the run stone's touchstart, and at the recall stone's click; row106StepTouch, called beside row100StepFold in the frame loop, fades the touch glyph over the canvas over the press window: a glyph wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row106TouchLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    g.includes("if (M4B_TOUCH_ROW.has(id) && typeof row106TouchFire === \"function\") row106TouchFire(performance.now());") &&
      g.includes("if (typeof row106TouchFire === \"function\") row106TouchFire(performance.now()); // ROW106") &&
      g.includes("tRecall.addEventListener(\"click\", () => { m4bTouch(106, {}); if (typeof row106TouchFire === \"function\") row106TouchFire(performance.now()); recallHome(); });") &&
      g.includes("row100StepFold(now);") && g.includes("row106StepTouch(now);") &&
      g.includes("function row106StepTouch(now)") &&
      g.includes('g.className = "ba2-106-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row106TouchLast = frame;") &&
      g.includes("touch106: () => row106TouchLast || null"));

  pin("PIN-R106-G (GUARD): row 106's shipped legs stand as shipped — tBtn still fires m4bTouch(106) for the dock ids in M4B_TOUCH_ROW (the row's To, its record still naming A4/ground at 0.45), the run stone and the recall stone still fire m4bTouch(106) at their own handlers, the touch row's press sound stands in the Q3/M4 record (the row's So), and the ward toast is still spoken once and fades on its timeout (the row's Ti)",
    g.includes("if (M4B_TOUCH_ROW.has(id)) m4bTouch(106, {});") &&
      g.includes('106: { fam: "M4B-F5"') && g.includes('mat: "ground"') && g.includes("force: 0.45") &&
      g.includes("m4bTouch(106, {}); // M4b (EE 2876): row 106 — the hand on the run stone") &&
      g.includes('106: { fam: "M4-F5", feature: "F-GAME-131 phone screen busyness", seam: null') &&
      funcBody("fadeWardline").includes("ward-faded") &&
      g.includes("phoneUi131()) fadeWardline()"));

  return { pins };
}
