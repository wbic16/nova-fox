// ROW28 (audit follow-up): PIN-R28-* — the Hall boss roar's own
// smell->colour and taste->shape, on the mouth's clock.
// runRow28SmTa(gameUrl) reads one tree's game3.js and returns { pins }.
import { readFileSync } from "node:fs";

export async function runRow28SmTa(gameUrl) {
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
  const pure = block("// ROW28SMTA-BEGIN", "// ROW28SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW28_SMTA, row28RoarScentClass, row28RoarShapeFrame, row28RoarHaloScale };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }
  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW28SMTA-BEGIN");
  const cap = g.indexOf("function syncCaptain(");
  const capBody = cap >= 0 ? g.slice(cap, g.indexOf("\n}\n", cap)) : "";

  pin("PIN-R28-0: game3.js carries the ROW28SMTA block inside the Q4/M6 region, naming row 28, legs Sm+Ta, kind roar, at the mouth-open clock",
    !!P && bi > qi && bi < qj && P.ROW28_SMTA.row === 28 && P.ROW28_SMTA.legs === "Sm+Ta" &&
      P.ROW28_SMTA.kind === "roar" && /captainRoarAt/.test(P.ROW28_SMTA.site));

  const full = P ? P.row28RoarShapeFrame(1) : null;
  const half = P ? P.row28RoarShapeFrame(0.5) : null;
  pin("PIN-R28-1: the Sm leg is the guardian's own class — row28RoarScentClass() = scentClassFor('guardian') = S-METAL, and the frame's hex is SCENT_CLASSES['S-METAL'].hex, never a hand-written hex and never a state-marked class",
    !!P && !!full && P.row28RoarScentClass() === "S-METAL" && P.row28RoarScentClass() === W.scentClassFor("guardian") &&
      full.scentClass === "S-METAL" && full.hex === W.SCENT_CLASSES["S-METAL"].hex && !W.SCENT_CLASSES["S-METAL"].state &&
      P.row28RoarShapeFrame(0) === null && P.row28RoarShapeFrame(-0.2) === null && P.row28RoarShapeFrame(1.1) === null);

  const rec = H ? H.shapeRecipe("monster:guardian") : null;
  pin("PIN-R28-2: the Ta leg resolves through the M6 resolver — shapeRecipe('monster:guardian'), verb FILL, the guardian's own family, primitive and silhouette key, filled in twelfths of the mouth's openness (1 -> 12, 0.5 -> 6), and the halo scale grows with that fill",
    !!full && !!half && !!rec && full.verb === "FILL" && full.family === rec.family && full.primitive === rec.primitive &&
      full.primitive === "monster-guardian" && full.silhouetteKey === rec.silhouetteKey &&
      full.filledSegments === 12 && full.fill === 1 && half.filledSegments === 6 && half.fill === 0.5 &&
      P.row28RoarHaloScale(full) > P.row28RoarHaloScale(half) && P.row28RoarHaloScale(half) > 0);

  pin("PIN-R28-3: both legs are drawn. syncCaptain calls row28StepRoar with the mouth's own openness, and the step tints the halo with frame.hex and scales it by row28RoarHaloScale(frame)",
    /row28StepRoar\(m,\s*mesh,\s*open\)/.test(capBody) &&
      g.includes("u.row28Halo.material.color.setHex(frame.hex);") &&
      g.includes("u.row28Halo.scale.setScalar(row28RoarHaloScale(frame));") &&
      g.includes("u.roarShape28 = frame;"));

  pin("PIN-R28-G: the roar's shipped neighbours stand — the mouth scale line, the teeth line, sfx.captainRoar, m5Seam(28, \"own\"), and m4bTouch(28) at the first landed hit",
    capBody.includes("u.captainMouth.scale.y = 0.25 + open * 1.1;") &&
      capBody.includes("tth.visible = open > 0;") &&
      g.includes("sfx.captainRoar();") && g.includes('m5Seam(28, "own")') &&
      g.includes("m4bTouch(28, {});"));

  return { pins };
}
