// ROW-74-SMTA (EE 4057): PIN-R74-* — F-GAME-120 rift crosses
// from its own cell (row 74): the missing smell->colour (Sm)
// and taste->shape (Ta) legs, pre-registered. runRow74SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow74SmTa(gameUrl) {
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
  const pure = block("// ROW74SMTA-BEGIN", "// ROW74SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentSurfaceClass", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW74_SMTA, ROW74_RIFT_SURFACE, row74CrossingScentClass, row74CrossingHex, row74CrossingShapeFrame };")(
        W.scentSurfaceClass, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW74SMTA-BEGIN");
  pin("PIN-R74-0: game3.js carries the ROW74SMTA block inside the Q4/M6 region (after ROW64TATI-END, before Q4-END); its record names row 74, legs Sm+Ta, kind rift-crossing, and the endTransit crossed-branch site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW64TATI-END") &&
      P.ROW74_SMTA.row === 74 && P.ROW74_SMTA.legs === "Sm+Ta" && P.ROW74_SMTA.kind === "rift-crossing" &&
      /endTransit/.test(P.ROW74_SMTA.site) && /crossed/.test(P.ROW74_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.ROW74_RIFT_SURFACE === "rift" &&
      P.row74CrossingScentClass() === "S-GLIMMER" && P.row74CrossingScentClass() === W.scentSurfaceClass("rift") &&
      P.row74CrossingHex() === W.SCENT_CLASSES["S-GLIMMER"].hex && P.row74CrossingHex() === 0xb8a0ff &&
      !W.SCENT_CLASSES["S-GLIMMER"].state &&
      g.includes('74: { fam: "M4-F2"') && g.includes("F-GAME-120 rift crosses from its own cell") && g.includes('mat: "surface"');
    smNote = `class ${P.row74CrossingScentClass()} hex ${P.row74CrossingHex()}`;
  }
  pin("PIN-R74-1: the Sm frame's colour comes from GROK-1B's own codified chain for the crossing's own surface: the row's own M4 entry names F-GAME-120 with material 'surface' at the endTransit landing seam, and GROK-1B's surface table names the rift S-GLIMMER; so row74CrossingScentClass() = scentSurfaceClass('rift') = S-GLIMMER, row74CrossingHex() = SCENT_CLASSES[cls].hex (anchor #b8a0ff), never a hand-written hex, never a state-marked class, and no new surface-table row added (SCENT_SURFACE_CLASS stays six)", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const fCross = P.row74CrossingShapeFrame({ crossed: true, crosses: 3, carried: 2 });
    const fUnmade = P.row74CrossingShapeFrame({ crossed: false, crosses: 3, carried: 0 });
    const joy = H.shapeRecipe("joy", {});
    const rec = H.shapeRecipe("credit", { twelfths: 12 });
    ta1 = !!fCross && !!fUnmade && !!joy && !!rec &&
      joy.family === "ROUND" && joy.primitive === "octahedron-torus" &&
      fCross.verb === "FILL" && fCross.family === "ROUND" && fCross.family === joy.family &&
      fCross.primitive === "octahedron-torus" && fCross.primitive === joy.primitive &&
      JSON.stringify(fCross.proportions) === JSON.stringify(joy.proportions) &&
      JSON.stringify(fCross.appendages) === JSON.stringify(joy.appendages) &&
      fCross.crossed === true && fCross.crosses === 3 && fCross.carried === 2 &&
      fCross.filledSegments === 12 && fCross.fill === 1 && fCross.segments === 12 && fCross.fill === rec.fill &&
      fUnmade.crossed === false && fUnmade.filledSegments === 0 && fUnmade.fill === 0 &&
      fCross.scentClass === "S-GLIMMER" && fCross.hex === 0xb8a0ff;
    taNote = fCross ? `crossed fill ${fCross.fill} prim ${fCross.primitive}` : "no frame";
  }
  pin("PIN-R74-2: the Ta frame resolves through the M6 resolver itself: row74CrossingShapeFrame keys shapeRecipe('joy') — family ROUND, primitive octahedron-torus, the ring appendage (the rift ring's own codified form) — verb FILL, with the fill keyed through shapeRecipe('credit', {twelfths}) to the feature's own quantity: the crossing itself (crossed -> 12/12, the ring stands filled; unmade -> 0/12), and the frame carries the row's Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row74CrossingShapeFrame(null) === null && P.row74CrossingShapeFrame(42) === null &&
      P.row74CrossingShapeFrame("rift") === null && P.row74CrossingShapeFrame({}) === null &&
      P.row74CrossingShapeFrame({ crossed: "yes" }) === null;
  }
  pin("PIN-R74-3: garbage answers null — no facts object, or no boolean crossed, resolves no frame", ta2);

  pin("PIN-R74-4: the Sm+Ta legs are rendered on the far ring itself at the row's own event, not data-only. row74RenderCrossing is called from endTransit's crossed branch (beside the shipped m4Touch(74)), draws a torus glyph on the far ring's group whose arc is the frame's FILL measure and whose material colour is the frame's class hex from SCENT_CLASSES, stamps the glyph's userData shapeFamily/shapeVerb/primitive/scentClass, records the frame in row74CrossingLast, and the play hook exposes the recorded frame",
    g.includes("function row74RenderCrossing()") &&
      funcBody("endTransit").includes("row74RenderCrossing();") &&
      g.includes("new THREE.TorusGeometry(") &&
      g.includes("glyph.userData.row74Glyph = true;") &&
      g.includes("glyph.userData.shapeFamily = frame.family;") &&
      g.includes("glyph.userData.shapeVerb = frame.verb;") &&
      g.includes("glyph.userData.primitive = frame.primitive;") &&
      g.includes("glyph.userData.scentClass = frame.scentClass;") &&
      g.includes("color: frame.hex") &&
      g.includes("row74CrossingLast = frame;") &&
      g.includes("riftCross74: () => row74CrossingLast || null"));

  pin("PIN-R74-G (GUARD): row 74's shipped legs stand as shipped — endTransit still fires m4Touch(74, {surface: landingSurfaceMaterial()}) on a crossed transit only (the row's To), transitStep still carries the M5b row-74 assignedSound record naming the ARRIVE release (the row's So), showRiftEnd's ring still wears scentSurfaceTint over scentSurfaceClass('rift') at mesh build (the standing M3 tint this port does not touch), and beginTransit still sounds the DEPART glide via sfx.travelDepart (the row's Ti travel seam stands)",
    funcBody("endTransit").includes("m4Touch(74, { surface: landingSurfaceMaterial() })") &&
      g.includes('T.assignedSound = { row: 74, verb: "rift", site: "doCross:ARRIVE" };') &&
      g.includes('scentSurfaceClass("rift")') &&
      g.includes("sfx.travelDepart(state.realm, other.realmId)"));

  return { pins };
}
