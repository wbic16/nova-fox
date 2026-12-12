// ROW-100-SMTA (EE 4102): PIN-R100-* — mobile panels
// behind menus (row 100): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow100SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow100SmTa(gameUrl) {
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
  const pure = block("// ROW100SMTA-BEGIN", "// ROW100SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW100_SMTA, ROW100_PANEL_BLOCK, row100FoldScentClass, row100FoldHex, row100FoldShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW100SMTA-BEGIN");
  pin("PIN-R100-0: game3.js carries the ROW100SMTA block inside the Q4/M6 region (after ROW93SMTA-END, before Q4-END); its record names row 100, legs Sm+Ta, and the more-menu fold site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW93SMTA-END") &&
      P.ROW100_SMTA.row === 100 && P.ROW100_SMTA.legs === "Sm+Ta" &&
      /btn-moremenu|more-menu fold/.test(P.ROW100_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.ROW100_PANEL_BLOCK === "WOOD" &&
      P.row100FoldScentClass() === "S-GROWTH" && P.row100FoldScentClass() === W.scentClassForBlock("WOOD") &&
      P.row100FoldHex() === W.SCENT_CLASSES["S-GROWTH"].hex && P.row100FoldHex() === 0x7fae5a &&
      !W.SCENT_CLASSES["S-GROWTH"].state;
    smNote = `class ${P.row100FoldScentClass()} hex ${P.row100FoldHex()}`;
  }
  pin("PIN-R100-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the fold's panel surface is the material its own touch record names (M4_ROWS[100] mat blockname:WOOD, the panel surface) — row100FoldScentClass() = scentClassForBlock('WOOD') = S-GROWTH, row100FoldHex() = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class, no new block-table row", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const fOpen = P.row100FoldShapeFrame({ open: true, staged: 7, total: 7 });
    const fPart = P.row100FoldShapeFrame({ open: true, staged: 3, total: 7 });
    const fShut = P.row100FoldShapeFrame({ open: false, staged: 0, total: 7 });
    const rec = H.shapeRecipe("block");
    ta1 = !!fOpen && !!fPart && !!fShut && !!rec &&
      fOpen.verb === "FILL" && fOpen.family === rec.family && fOpen.primitive === rec.primitive &&
      fOpen.fill === 1 && fOpen.filledSegments === 12 && fOpen.segments === 12 &&
      fOpen.open === true && fOpen.staged === 7 && fOpen.total === 7 &&
      fPart.filledSegments === 5 && Math.abs(fPart.fill - 5 / 12) < 1e-12 &&
      fShut.fill === 0 && fShut.filledSegments === 0 && fShut.open === false &&
      fOpen.scentClass === "S-GROWTH" && fOpen.hex === 0x7fae5a;
    taNote = fOpen ? `fill ${fOpen.fill} fam ${fOpen.family} prim ${fOpen.primitive}` : "no frame";
  }
  pin("PIN-R100-2: the Ta frame resolves through the M6 resolver itself: row100FoldShapeFrame keys shapeRecipe('block') for the panel's own family, primitive and proportions, with verb FILL whose twelfths measure is keyed to the feature's own quantity: the folded verbs the fold stages — staged of total in credit twelfths (all seven staged fills the frame, none staged empties it; staged and total ride the frame); the frame carries the Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row100FoldShapeFrame(null) === null && P.row100FoldShapeFrame(42) === null &&
      P.row100FoldShapeFrame("open") === null && P.row100FoldShapeFrame({}) === null &&
      P.row100FoldShapeFrame({ open: true, staged: "7", total: 7 }) === null &&
      P.row100FoldShapeFrame({ open: true, staged: -1, total: 7 }) === null &&
      P.row100FoldShapeFrame({ open: true, staged: 8, total: 7 }) === null &&
      P.row100FoldShapeFrame({ open: true, staged: 7, total: 0 }) === null &&
      P.row100FoldShapeFrame({ open: true, staged: 7, total: -7 }) === null &&
      P.row100FoldShapeFrame({ open: true, staged: NaN, total: 7 }) === null &&
      P.row100FoldShapeFrame({ staged: 7, total: 7 }) === null &&
      P.row100FoldShapeFrame({ open: true, total: 7 }) === null;
  }
  pin("PIN-R100-3: garbage answers null — no facts object, a missing open flag, a non-numeric or out-of-range staged count, or a non-positive total, resolves no frame", ta2);

  pin("PIN-R100-4: the Sm+Ta legs are rendered at the row's own event, not data-only. The btn-moremenu fold handler fires row100FoldFire at its own fold, beside its shipped sound and touch; row100StepFold, called beside row93StepStrike in the frame loop, keeps the fold glyph over the canvas standing while the fold is open: a glyph wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row100FoldLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    g.includes("row100FoldFire(open)") &&
      g.includes("row93StepStrike(now);") && g.includes("row100StepFold(now);") &&
      g.includes("function row100StepFold(now)") &&
      g.includes('g.className = "ba2-100-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row100FoldLast = frame;") &&
      g.includes("fold100: () => row100FoldLast || null"));

  pin("PIN-R100-G (GUARD): row 100's shipped legs stand as shipped — the fold handler still computes the fold through nextMenuFold, sounds the fold's open/close (the row's So), sounds m4Touch(100) at the same click (the row's To, its record still naming blockname:WOOD), flips #bottomright's .on class and mirrors aria-expanded, and the parked guide's lesson still advances underneath (the row's Ti)",
    g.includes('const open = nextMenuFold(br.classList.contains("on"));') &&
      g.includes('sfx.uiSound(open ? "open" : "close");') &&
      g.includes("m4Touch(100, {});") &&
      g.includes('br.classList.toggle("on", open);') &&
      g.includes('$("btn-moremenu").setAttribute("aria-expanded", open ? "true" : "false");') &&
      g.includes('100: { fam: "M4-F5"') && g.includes('mat: "blockname:WOOD"') &&
      funcBody("guideMobileParked").includes("guideParked"));

  return { pins };
}
