// ROW-49-SMTA (EE 3980): PIN-R49-* — Dopamine D1, the score
// floater (row 49): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow49SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and returns
// { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree
// (every pin must pass) and on pristine demo368 (the base). On
// demo368 every leg pin (0-4) must FAIL by name and the GUARD
// must PASS.
import { readFileSync } from "node:fs";

export async function runRow49SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  // --- The Q4/M6 region supplies shapeRecipe (the row43 pins idiom) ---
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  // --- The pure block, run against the tree's own vocabulary ---
  let P = null;
  const pure = block("// ROW49SMTA-BEGIN", "// ROW49SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW49_SMTA, ROW49_SILHOUETTE_KEY, ROW49_SCORE_BLOCK, row49ScoreScentClass, row49ScoreHex, row49ScoreShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW49SMTA-BEGIN");
  pin("PIN-R49-0: game3.js carries the ROW49SMTA block inside the Q4/M6 region (after ROW45SMTA-END, before Q4-END — the row45 placement); its record names row 49, legs Sm+Ta, kind score-floater, and the syncHud site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW45SMTA-END") &&
      P.ROW49_SMTA.row === 49 && P.ROW49_SMTA.legs === "Sm+Ta" && P.ROW49_SMTA.kind === "score-floater" &&
      /syncHud/.test(P.ROW49_SMTA.site));

  // --- Sm: the floater's colour is the row's own GROK-1B class ---
  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.ROW49_SCORE_BLOCK === "CRYSTAL" &&
      W.scentClassForBlock("CRYSTAL") === "S-GLIMMER" &&
      P.row49ScoreScentClass() === "S-GLIMMER" && P.row49ScoreScentClass() === W.scentClassForBlock("CRYSTAL") &&
      P.row49ScoreHex() === W.SCENT_CLASSES["S-GLIMMER"].hex && P.row49ScoreHex() === 0xb8a0ff &&
      !W.SCENT_CLASSES["S-GLIMMER"].state &&
      g.includes('49: { fam: "M4-F3", feature: "Dopamine D1 score floater"') && g.includes('mat: "blockname:CRYSTAL"');
    smNote = `cls ${P.row49ScoreScentClass()} hex ${P.row49ScoreHex()}`;
  }
  pin("PIN-R49-1: the Sm frame's colour comes from GROK-1B's own table for the row's own material: row 49's M4 entry names mat blockname:CRYSTAL (its seam 'glimmer, as the collect tick', DERIVED there), the block table resolves scentClassForBlock('CRYSTAL') = S-GLIMMER, and row49ScoreHex() = SCENT_CLASSES['S-GLIMMER'].hex (anchor #b8a0ff), never a hand-written hex and never a state-marked class", sm1, smNote);

  // --- Ta: the frame is the M6 resolver's credit recipe, keyed to the gain ---
  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row49ScoreShapeFrame({ gain: 1 });
    const f6 = P.row49ScoreShapeFrame({ gain: 6 });
    const f12 = P.row49ScoreShapeFrame({ gain: 12 });
    const f30 = P.row49ScoreShapeFrame({ gain: 30 });
    const rec = H.shapeRecipe("credit", { twelfths: 6 });
    ta1 = !!f1 && !!f6 && !!f12 && !!f30 && !!rec &&
      rec.primitive === "shield-hex" && rec.family === "ANGULAR" &&
      f6.verb === "FILL" && f6.family === "ANGULAR" && f6.family === rec.family &&
      f6.primitive === "shield-hex" && f6.primitive === rec.primitive &&
      JSON.stringify(f6.appendages) === JSON.stringify(["facet-ring"]) &&
      f6.silhouetteKey === P.ROW49_SILHOUETTE_KEY &&
      f1.filledSegments === 1 && f6.filledSegments === 6 && f12.filledSegments === 12 && f30.filledSegments === 12 &&
      f1.fill === 1 / 12 && f6.fill === 0.5 && f12.fill === 1 && f30.fill === 1 &&
      f6.segments === 12 && f6.gain === 6 && f30.gain === 30 &&
      f6.proportions.w === rec.proportions.w && f6.proportions.h === rec.proportions.h &&
      f6.scentClass === "S-GLIMMER" && f6.hex === 0xb8a0ff &&
      P.row49ScoreShapeFrame(null) === null && P.row49ScoreShapeFrame({}) === null &&
      P.row49ScoreShapeFrame({ gain: 0 }) === null && P.row49ScoreShapeFrame({ gain: -3 }) === null &&
      P.row49ScoreShapeFrame({ gain: "x" }) === null && P.row49ScoreShapeFrame(42) === null;
    taNote = f6 ? `gain6 fill ${f6.fill} filled ${f6.filledSegments} prim ${f6.primitive}` : "no frame";
  }
  pin("PIN-R49-2: the Ta frame resolves through the M6 resolver itself: row49ScoreShapeFrame({gain}) keys shapeRecipe('credit', {twelfths}) to the floater's own quantity — the gain it announces, capped at the glyph's 12 segments — verb FILL, family ANGULAR, primitive shield-hex, appendages facet-ring (the codified credit recipe), fill = twelfths / 12, proportions the recipe's own, the frame carries the row's Sm class and hex, and garbage (no gain, zero, negative, non-numeric) answers null", ta1, taNote);

  // --- Sm rendered: the floater wears the class colour ---
  const cf = funcBody("coinFloater");
  pin("PIN-R49-3: the Sm leg is rendered, not data-only. syncHud keys the frame on the line before its shipped D1 floater call (setNextFloaterShape49(row49ScoreShapeFrame({ gain: scoreNowD1 - scoreFloaterPrev })) — the very rise the floater announces); the floater renderer consumes the pending frame and wears it: the floater's text colour is built from the frame's own SCENT_CLASSES hex, its underline rides the shipped UI-accent rule for the frame's class, and the frame is recorded in lastFloaterShape49 and on the element's dataset",
    g.includes("if (scoreFloatD1) setNextFloaterShape49(row49ScoreShapeFrame({ gain: scoreNowD1 - scoreFloaterPrev }));") &&
      cf.includes("const shapeFrame49 = nextFloaterShape49; nextFloaterShape49 = null;") &&
      cf.includes("el.style.color = cssHex49;") &&
      cf.includes('const cssHex49 = "#" + (shapeFrame49.hex >>> 0).toString(16).padStart(6, "0");') &&
      cf.includes("scentUiAccent(shapeFrame49.scentClass)") &&
      cf.includes("lastFloaterShape49 = shapeFrame49;") &&
      cf.includes("el.dataset.scentClass = shapeFrame49.scentClass"));

  // --- Ta rendered: the floater leads with the frame's glyph ---
  pin("PIN-R49-4: the Ta leg is rendered, not data-only. The floater renderer draws the frame's glyph through the shipped M6 glyph path (m6FloaterGlyph on the frame — the B-1 drawing path) as a coinfloat-glyph span inserted at the floater's head, tinted with the frame's class hex and filled to the frame's fillPct, and stamps shapeFamily / shapeVerb / silhouetteKey on the element's dataset; the B-1 pending seam beside it stands byte-identical",
    cf.includes("m6FloaterGlyph(shapeFrame49)") &&
      cf.includes('gl49.className = "coinfloat-glyph";') &&
      cf.includes("el.insertBefore(gl49, el.firstChild);") &&
      cf.includes("el.dataset.shapeFamily = shapeFrame49.family") &&
      cf.includes("el.dataset.shapeVerb = shapeFrame49.verb") &&
      cf.includes("el.dataset.silhouetteKey = shapeFrame49.silhouetteKey") &&
      g.includes("const shapeFrame = nextFloaterShapeB1; nextFloaterShapeB1 = null;"));

  // --- GUARD: the row's shipped legs stand as shipped ---
  pin("PIN-R49-G (GUARD): row 49's shipped legs stand as shipped — syncHud still floats the gain through the shipped D1 lines in their shipped order (the floater call, the M5b press tick on the very next line, m4Touch(49) under the same condition), scoreFloaterText still answers the gain text and nothing else, and the floater's 2.1 s removal (its rise/fade life) is untouched",
    g.includes('if (scoreFloatD1) coinFloater(scoreFloatD1);\n  if (scoreFloatD1) sfx.uiSound("press");') &&
      g.includes("if (scoreFloatD1) m4Touch(49, {});") &&
      funcBody("scoreFloaterText").includes("return now > prev ? `+${now - prev}` : null;") &&
      cf.includes("setTimeout(() => el.remove(), 2100);"));

  return { pins };
}
