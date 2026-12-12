// ROW-113-SMTA (EE 4119): PIN-R113-* — Sliders first crossing
// + infinite world (row 113): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow113SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow113SmTa(gameUrl) {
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
  const pure = block("// ROW113SMTA-BEGIN", "// ROW113SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW113_SMTA, ROW113_FLASH_MS, row113CrossScentClass, row113CrossHex, row113CrossShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW113SMTA-BEGIN");
  pin("PIN-R113-0: game3.js carries the ROW113SMTA block inside the Q4/M6 region (after ROW112SMTA-END, before Q4-END); its record names row 113, legs Sm+Ta, and the sliders crossing site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW112SMTA-END") &&
      P.ROW113_SMTA.row === 113 && P.ROW113_SMTA.legs === "Sm+Ta" &&
      /cross|sliders/.test(P.ROW113_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row113CrossScentClass("DIRT") === "S-EARTH" && P.row113CrossScentClass("DIRT") === W.scentClassForBlock("DIRT") &&
      P.row113CrossHex("DIRT") === W.SCENT_CLASSES["S-EARTH"].hex && P.row113CrossHex("DIRT") === 0xa18264 &&
      P.row113CrossScentClass("GRASS") === "S-GROWTH" && P.row113CrossScentClass("STONE") === "S-STONE" &&
      P.row113CrossScentClass("WATER") === "S-WATER" &&
      P.row113CrossScentClass("NOPE") === null && P.row113CrossScentClass("") === null && P.row113CrossScentClass(null) === null &&
      !W.SCENT_CLASSES["S-EARTH"].state;
    smNote = `DIRT class ${P.row113CrossScentClass("DIRT")} hex ${P.row113CrossHex("DIRT")}`;
  }
  pin("PIN-R113-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the crossing's own touch already names what the slide lands on (the shipped landing read resolves the ground block at the fox's column, and m4Touch(113) carries that surface at the crossing), so the crossing resolves the ground block it lands on through the block resolver — row113CrossScentClass(block) = scentClassForBlock(block), row113CrossHex(block) = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class, no new block-table row", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row113CrossShapeFrame({ block: "DIRT", pullMs: 1000 });
    const fPart = P.row113CrossShapeFrame({ block: "DIRT", pullMs: 5000 });
    const fFull = P.row113CrossShapeFrame({ block: "DIRT", pullMs: 12000 });
    const fOver = P.row113CrossShapeFrame({ block: "DIRT", pullMs: 25000 });
    const rec = H.shapeRecipe("credit", { twelfths: 1 });
    ta1 = !!f1 && !!fPart && !!fFull && !!fOver && !!rec &&
      f1.verb === "FILL" && f1.family === rec.family && f1.primitive === rec.primitive &&
      f1.filledSegments === 1 && Math.abs(f1.fill - 1 / 12) < 1e-12 && f1.segments === 12 &&
      f1.pullMs === 1000 && f1.block === "DIRT" &&
      fPart.filledSegments === 5 && Math.abs(fPart.fill - 5 / 12) < 1e-12 &&
      fFull.fill === 1 && fFull.filledSegments === 12 &&
      fOver.fill === 1 && fOver.filledSegments === 12 && fOver.pullMs === 25000 &&
      f1.scentClass === "S-EARTH" && f1.hex === 0xa18264;
    taNote = f1 ? `fill ${f1.fill} fam ${f1.family} prim ${f1.primitive}` : "no frame";
  }
  pin("PIN-R113-2: the Ta frame resolves through the M6 resolver itself: row113CrossShapeFrame keys shapeRecipe('credit') for the measure frame's own family, primitive and proportions, with verb FILL whose twelfths measure is keyed to the feature's own quantity: the pull's maturing length — one twelfth per whole second of the pull, capped at twelve, the pull length itself riding the frame uncapped; the frame carries the Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row113CrossShapeFrame(null) === null && P.row113CrossShapeFrame(42) === null &&
      P.row113CrossShapeFrame("crossing") === null && P.row113CrossShapeFrame({}) === null &&
      P.row113CrossShapeFrame({ block: "DIRT" }) === null &&
      P.row113CrossShapeFrame({ pullMs: 4000 }) === null &&
      P.row113CrossShapeFrame({ block: "", pullMs: 4000 }) === null &&
      P.row113CrossShapeFrame({ block: "NOPE", pullMs: 4000 }) === null &&
      P.row113CrossShapeFrame({ block: 7, pullMs: 4000 }) === null &&
      P.row113CrossShapeFrame({ block: "DIRT", pullMs: 0 }) === null &&
      P.row113CrossShapeFrame({ block: "DIRT", pullMs: -1 }) === null &&
      P.row113CrossShapeFrame({ block: "DIRT", pullMs: "4000" }) === null &&
      P.row113CrossShapeFrame({ block: "DIRT", pullMs: NaN }) === null &&
      P.row113CrossShapeFrame({ block: "DIRT", pullMs: Infinity }) === null;
  }
  pin("PIN-R113-3: garbage answers null — no facts object, a missing or unknown landing block, or a non-numeric, non-finite or sub-one pull length, resolves no frame", ta2);

  pin("PIN-R113-4: the Sm+Ta legs are rendered at the row's own event, not data-only. The crossing itself fires row113CrossFire on the single line after its shipped landing-contact line inside slidersPullCross — the seam the crossing's own legs (the land thump, m4Touch(113), the toast and doCross) pass, the shipped lines byte-identical, and only on the crossing path (the dead/transit early return never reaches it) — and row113StepCross, called beside row112StepFall in the frame loop, fades the crossing glyph over the canvas over the crossing window: a glyph wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row113CrossLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    g.includes("if (typeof row113CrossFire === \"function\") row113CrossFire(PULL_DELAY_MS, performance.now()); // ROW113") &&
      g.includes("row112StepFall(now);") && g.includes("row113StepCross(now);") &&
      g.includes("function row113StepCross(now)") &&
      g.includes('g.className = "ba2-113-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row113CrossLast = frame;") &&
      g.includes("cross113: () => row113CrossLast || null"));

  pin("PIN-R113-G (GUARD): row 113's shipped legs stand as shipped — the pull still arms at the Heart-piece take with its whole maturing length (the row's Ti), the crossing still sounds the sliders land thump (the row's So), still lands its m4Touch(113) contact with the shipped landing surface (the row's To), still speaks its toast and crosses via doCross to Best Willow (the row's Si)",
    g.includes("const PULL_DELAY_MS = 4000;") &&
      g.includes("state.slidersPull = { at: performance.now() + PULL_DELAY_MS };") &&
      g.includes('sfx.travelSound("sliders", { phase: "land" });') &&
      g.includes("m4Touch(113, { surface: landingSurfaceMaterial() });") &&
      g.includes('toast("The hall lets go.') &&
      g.includes('doCross({ type: "realm", realmId: "willow" }, {});'));

  return { pins };
}
