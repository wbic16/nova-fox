// ROW-79-SMTA (EE 4062): PIN-R79-* — Prince ear-flick trigger
// wiring (row 79): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow79SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow79SmTa(gameUrl) {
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
  const pure = block("// ROW79SMTA-BEGIN", "// ROW79SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW79_SMTA, ROW79_PRINCE_KIND, ROW79_FLICK_ANGLE, ROW79_FLICK_MS, row79FlickScentClass, row79FlickHex, row79FlickShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW79SMTA-BEGIN");
  pin("PIN-R79-0: game3.js carries the ROW79SMTA block inside the Q4/M6 region (after ROW74SMTA-END, before Q4-END); its record names row 79, legs Sm+Ta, kind prince-ear-flick, and the syncPrince flick site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW74SMTA-END") &&
      P.ROW79_SMTA.row === 79 && P.ROW79_SMTA.legs === "Sm+Ta" && P.ROW79_SMTA.kind === "prince-ear-flick" &&
      /syncPrince/.test(P.ROW79_SMTA.site) && /flick/.test(P.ROW79_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.ROW79_PRINCE_KIND === "mesa" &&
      P.row79FlickScentClass() === "S-STONE" && P.row79FlickScentClass() === W.scentClassFor("mesa") &&
      P.row79FlickHex() === W.SCENT_CLASSES["S-STONE"].hex && P.row79FlickHex() === 0xd9a441 &&
      !W.SCENT_CLASSES["S-STONE"].state &&
      g.includes('79: { fam: "M4-F1"') && g.includes("Prince ear-flick trigger wiring") && g.includes('mat: "kind"');
    smNote = `class ${P.row79FlickScentClass()} hex ${P.row79FlickHex()}`;
  }
  pin("PIN-R79-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the row's own M4 entry names the Prince ear-flick with material 'kind', the Prince is the mesa, and GROK-1B's kind table names the mesa S-STONE; so row79FlickScentClass() = scentClassFor('mesa') = S-STONE, row79FlickHex() = SCENT_CLASSES[cls].hex (anchor #d9a441), never a hand-written hex, never a state-marked class, and no new kind-table row added", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const fOn = P.row79FlickShapeFrame({ flicking: true });
    const fOff = P.row79FlickShapeFrame({ flicking: false });
    const beast = H.shapeRecipe("monster:mesa", {});
    const rec = H.shapeRecipe("credit", { turn: 0.55 });
    ta1 = !!fOn && !!fOff && !!beast && !!rec &&
      beast.family === "BEAST" && beast.primitive === "monster-mesa" &&
      fOn.verb === "TURN" && fOn.family === "BEAST" && fOn.family === beast.family &&
      fOn.primitive === "monster-mesa" && fOn.primitive === beast.primitive &&
      fOn.silhouetteKey === beast.silhouetteKey && fOn.silhouetteKey === "low, wide, flat-topped cap" &&
      fOn.flicking === true && fOn.turn === 0.55 && fOn.turn === rec.turn &&
      fOn.foreshorten === rec.foreshorten && Math.abs(fOn.foreshorten - Math.abs(Math.cos(0.55))) < 1e-12 &&
      fOn.flickMs === 220 &&
      fOff.flicking === false && fOff.turn === 0 && fOff.foreshorten === 1 &&
      fOn.scentClass === "S-STONE" && fOn.hex === 0xd9a441;
    taNote = fOn ? `turn ${fOn.turn} prim ${fOn.primitive}` : "no frame";
  }
  pin("PIN-R79-2: the Ta frame resolves through the M6 resolver itself: row79FlickShapeFrame keys shapeRecipe('monster:mesa') — family BEAST, primitive monster-mesa, the mesa's own GROK-1C silhouette key ('low, wide, flat-topped cap') — verb TURN, with the turn keyed through shapeRecipe('credit', {turn}) to the feature's own quantity: the flick itself (flicking -> the shipped ear angle 0.55 rad, foreshorten |cos(turn)|; at rest -> turn 0), and the frame carries the row's Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row79FlickShapeFrame(null) === null && P.row79FlickShapeFrame(42) === null &&
      P.row79FlickShapeFrame("mesa") === null && P.row79FlickShapeFrame({}) === null &&
      P.row79FlickShapeFrame({ flicking: "yes" }) === null &&
      P.row79FlickShapeFrame({ flicking: true, earAngle: "0.55" }) === null &&
      P.row79FlickShapeFrame({ flicking: true, earAngle: -1 }) === null;
  }
  pin("PIN-R79-3: garbage answers null — no facts object, no boolean flicking, or a non-finite/negative earAngle, resolves no frame", ta2);

  pin("PIN-R79-4: the Sm+Ta legs are rendered on the Prince's own mesh at the row's own event, not data-only. row79StepFlick is called from syncPrince with the flick state, draws a flat-cap glyph on the Prince's mesh whose material colour is the frame's class hex from SCENT_CLASSES and whose rotation.x is the frame's TURN measure while the flick stands, stamps the glyph's userData shapeFamily/shapeVerb/primitive/scentClass, records the frame in row79FlickLast and on the mesh (userData.row79Shape), and the play hook exposes the recorded frame",
    g.includes("function row79StepFlick(m, mesh, flick)") &&
      funcBody("syncPrince").includes("row79StepFlick(m, mesh, flick);") &&
      g.includes("new THREE.BoxGeometry(0.52, 0.07, 0.4)") &&
      g.includes("glyph.userData.row79Glyph = true;") &&
      g.includes("glyph.userData.shapeFamily = frame.family;") &&
      g.includes("glyph.userData.shapeVerb = frame.verb;") &&
      g.includes("glyph.userData.primitive = frame.primitive;") &&
      g.includes("glyph.userData.scentClass = frame.scentClass;") &&
      g.includes("color: frame.hex") &&
      g.includes("glyph.rotation.x = frame.turn;") &&
      g.includes("row79FlickLast = frame;") &&
      g.includes("u.row79Shape = frame;") &&
      g.includes("princeFlick79: () => row79FlickLast || null"));

  pin("PIN-R79-G (GUARD): row 79's shipped legs stand as shipped — syncPrince still fires m4Touch(79, {kind: 'prince'}) at the trigger exactly as shipped (the row's To; its kind-name defect is named in the producer DIAGNOSIS and deliberately NOT fixed by this Sm+Ta port), still sounds sfx.signatureVoice('mesa', ...) once per flick (the row's So), still sets the ears' rotation.x to 0.55 while a flick is due (the row's Si), and still derives the flick from princeEarFlickDue over the causing sound (the row's Ti seam)",
    funcBody("syncPrince").includes('m4Touch(79, { kind: "prince" })') &&
      funcBody("syncPrince").includes('sfx.signatureVoice("mesa"') &&
      funcBody("syncPrince").includes("u.princeEars.left.rotation.x = f;") &&
      funcBody("syncPrince").includes("princeEarFlickDue("));

  return { pins };
}
