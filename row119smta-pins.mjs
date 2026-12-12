// ROW-119-SMTA (EE 4124): PIN-R119-* — Travel is legible
// (row 119): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow119SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow119SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// ROW119SMTA-BEGIN", "// ROW119SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW119_SMTA, ROW119_FLASH_MS, row119TravelScentClass, row119TravelHex, row119TravelShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW119SMTA-BEGIN");
  pin("PIN-R119-0: game3.js carries the ROW119SMTA block inside the Q4/M6 region (after ROW113SMTA-END, before Q4-END); its record names row 119, legs Sm+Ta, and the travel landing site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW113SMTA-END") &&
      P.ROW119_SMTA.row === 119 && P.ROW119_SMTA.legs === "Sm+Ta" &&
      /travel|endTransit/.test(P.ROW119_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row119TravelScentClass("DIRT") === "S-EARTH" && P.row119TravelScentClass("DIRT") === W.scentClassForBlock("DIRT") &&
      P.row119TravelHex("DIRT") === W.SCENT_CLASSES["S-EARTH"].hex && P.row119TravelHex("DIRT") === 0xa18264 &&
      P.row119TravelScentClass("GRASS") === "S-GROWTH" && P.row119TravelScentClass("STONE") === "S-STONE" &&
      P.row119TravelScentClass("WATER") === "S-WATER" &&
      P.row119TravelScentClass("NOPE") === null && P.row119TravelScentClass("") === null && P.row119TravelScentClass(null) === null &&
      !W.SCENT_CLASSES["S-EARTH"].state;
    smNote = `DIRT class ${P.row119TravelScentClass("DIRT")} hex ${P.row119TravelHex("DIRT")}`;
  }
  pin("PIN-R119-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the travel landing's own touch already names what the fox lands on (the shipped landing read resolves the ground block at the fox's column, and m4Touch(119) carries that surface at every travel landing), so the landing resolves the ground block it lands on through the block resolver — row119TravelScentClass(block) = scentClassForBlock(block), row119TravelHex(block) = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class, no new block-table row", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row119TravelShapeFrame({ block: "DIRT", crossings: 1 });
    const fPart = P.row119TravelShapeFrame({ block: "DIRT", crossings: 5 });
    const fFull = P.row119TravelShapeFrame({ block: "DIRT", crossings: 12 });
    const fOver = P.row119TravelShapeFrame({ block: "DIRT", crossings: 25 });
    const fZero = P.row119TravelShapeFrame({ block: "DIRT", crossings: 0 });
    const rec = H.shapeRecipe("credit", { twelfths: 1 });
    ta1 = !!f1 && !!fPart && !!fFull && !!fOver && !!fZero && !!rec &&
      f1.verb === "FILL" && f1.family === rec.family && f1.primitive === rec.primitive &&
      f1.filledSegments === 1 && Math.abs(f1.fill - 1 / 12) < 1e-12 && f1.segments === 12 &&
      f1.crossings === 1 && f1.block === "DIRT" &&
      fPart.filledSegments === 5 && Math.abs(fPart.fill - 5 / 12) < 1e-12 &&
      fFull.fill === 1 && fFull.filledSegments === 12 &&
      fOver.fill === 1 && fOver.filledSegments === 12 && fOver.crossings === 25 &&
      fZero.filledSegments === 1 && fZero.crossings === 0 &&
      f1.scentClass === "S-EARTH" && f1.hex === 0xa18264;
    taNote = f1 ? `fill ${f1.fill} fam ${f1.family} prim ${f1.primitive}` : "no frame";
  }
  pin("PIN-R119-2: the Ta frame resolves through the M6 resolver itself: row119TravelShapeFrame keys shapeRecipe('credit') for the measure frame's own family, primitive and proportions, with verb FILL whose twelfths measure is keyed to the feature's own quantity: the crossings count the travel record itself keeps (ba1Crossings over the cross snapshots) — one twelfth per crossing, capped at twelve, the count itself riding the frame uncapped, and never below one twelfth because the landing being framed is itself a crossing; the frame carries the Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row119TravelShapeFrame(null) === null && P.row119TravelShapeFrame(42) === null &&
      P.row119TravelShapeFrame("travel") === null && P.row119TravelShapeFrame({}) === null &&
      P.row119TravelShapeFrame({ block: "DIRT" }) === null &&
      P.row119TravelShapeFrame({ crossings: 4 }) === null &&
      P.row119TravelShapeFrame({ block: "", crossings: 4 }) === null &&
      P.row119TravelShapeFrame({ block: "NOPE", crossings: 4 }) === null &&
      P.row119TravelShapeFrame({ block: 7, crossings: 4 }) === null &&
      P.row119TravelShapeFrame({ block: "DIRT", crossings: -1 }) === null &&
      P.row119TravelShapeFrame({ block: "DIRT", crossings: "4" }) === null &&
      P.row119TravelShapeFrame({ block: "DIRT", crossings: NaN }) === null &&
      P.row119TravelShapeFrame({ block: "DIRT", crossings: Infinity }) === null;
  }
  pin("PIN-R119-3: garbage answers null — no facts object, a missing or unknown landing block, or a negative, non-numeric or non-finite crossings count, resolves no frame", ta2);

  pin("PIN-R119-4: the Sm+Ta legs are rendered at the row's own event, not data-only. A crossed travel landing itself fires row119TravelFire on the single line after its shipped m4Touch(119) landing-contact line inside endTransit — the seam the row's own legs (the travel line's naming, the travel sounds, m4Touch(119)) pass, the shipped line byte-identical, and only on the crossed path (an aborted transit never reaches it) — and row119StepTravel, called beside row113StepCross in the frame loop, fades the travel glyph over the canvas over the travel window: a glyph wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row119TravelLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    g.includes("if (typeof row119TravelFire === \"function\" && state.transit && state.transit.crossed) row119TravelFire(ba1Crossings(), performance.now()); // ROW119") &&
      g.includes("row113StepCross(now);") && g.includes("row119StepTravel(now);") &&
      g.includes("function row119StepTravel(now)") &&
      g.includes('g.className = "ba2-119-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row119TravelLast = frame;") &&
      g.includes("travel119: () => row119TravelLast || null"));

  pin("PIN-R119-G (GUARD): row 119's shipped legs stand as shipped — the travel line still names the act and its scope per frame (the row's Si and Ti), travel still sounds its travelSound per verb (the row's So), and every travel landing still lands its m4Touch(119) contact with the shipped landing surface (the row's To)",
    g.includes("function travelLineStep()") &&
      g.includes("travelLineStep();") &&
      g.includes('sfx.travelSound("recall");') &&
      g.includes("m4Touch(119, { surface: landingSurfaceMaterial() });") &&
      g.includes('line.textContent = text;'));

  return { pins };
}
