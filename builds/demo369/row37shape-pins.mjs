// ROW37 (audit follow-up): PIN-R37-* — a classified stroke shrinks
// in its own silhouette. Smell and touch are already drawn.
import { readFileSync } from "node:fs";

export async function runRow37Shape(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// Row 37's missing taste->shape", "// ROW37TOSM-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", pure + "\nreturn { ROW37_SHAPE, row37StrokeShapeFrame };")(H.shapeRecipe);
    } catch (err) { P = null; }
  }
  const stepAt = g.indexOf("function stepStrokeTrail(");
  const step = stepAt >= 0 ? g.slice(stepAt, g.indexOf("\n}\n", stepAt)) : "";

  pin("PIN-R37-0: game3.js carries the row 37 shape record, naming the fading trail and leaving the scent style and the touch alone",
    !!P && P.ROW37_SHAPE.row === 37 && P.ROW37_SHAPE.leg === "Ta" && /stepStrokeTrail/.test(P.ROW37_SHAPE.site));

  const circle = P ? P.row37StrokeShapeFrame("circle", 1) : null;
  const circleHalf = P ? P.row37StrokeShapeFrame("circle", 0.5) : null;
  const tri = P ? P.row37StrokeShapeFrame("triangle", 1) : null;
  const gem = P ? P.row37StrokeShapeFrame("diamond", 1) : null;
  const gemHalf = P ? P.row37StrokeShapeFrame("diamond", 0.5) : null;
  const joy = H ? H.shapeRecipe("joy") : null;
  const lance = H ? H.shapeRecipe("lance") : null;
  const credit = H ? H.shapeRecipe("credit", { twelfths: 12 }) : null;
  const creditHalf = H ? H.shapeRecipe("credit", { twelfths: 6 }) : null;
  pin("PIN-R37-1: the Ta leg resolves through the M6 resolver and SHRINKs with the fade — a circle is shapeRecipe('joy') at width 8, a triangle is shapeRecipe('lance') at width 3, a diamond is shapeRecipe('credit') filled in twelfths of the alpha still left, and half a life is half the width",
    !!circle && !!tri && !!gem && !!gemHalf && !!joy && !!lance && !!credit && !!creditHalf &&
      circle.verb === "SHRINK" && circle.family === joy.family && circle.primitive === joy.primitive &&
      circle.primitive === "octahedron-torus" && circle.scale === 1 && circle.lineWidth === 8 &&
      circleHalf.lineWidth === 4 && circleHalf.scale === 0.5 &&
      tri.primitive === lance.primitive && tri.primitive === "shaft-cone-beam" && tri.lineWidth === 3 &&
      gem.primitive === credit.primitive && gem.fill === 1 && gem.lineWidth === 8 &&
      gemHalf.fill === creditHalf.fill && gemHalf.fill === 0.5 && gemHalf.lineWidth === 3 &&
      P.row37StrokeShapeFrame(null, 1) === null && P.row37StrokeShapeFrame("circle", 0) === null &&
      P.row37StrokeShapeFrame("square", 1) === null);

  // RE-POINTED (row 37 figure): the old clause matched
  // `ctx.lineWidth = frame ? frame.lineWidth : 4`, which the eased
  // width overwrote on the next line, so deleting the ease still
  // passed. The clause now requires the eased call itself. A null
  // frame still eases to 4 (row37EasedWidth).
  pin("PIN-R37-2: the shape is drawn. stepStrokeTrail sets lineWidth from row37EasedWidth(frame, held age), not from the raw frame width, and the release stores the classified shape on the fading trail",
    /row37StrokeShapeFrame\(strokeTrailShape,\s*a\)/.test(step) &&
      /ctx\.lineWidth = row37EasedWidth\(frame,\s*held \? held\.age : 0\)/.test(step) &&
      !/ctx\.lineWidth = frame \? frame\.lineWidth : 4/.test(step) &&
      g.includes("strokeTrailShape = shape || null;"));

  // RE-PINNED EE 4239 (DIAG-PIN-COLLISIONS): the original G asserted
  // row37TrailStrokeStyle / row37Touch — surfaces introduced by the
  // ROW-37-TOSM ship (EE 3963), AFTER the pristine demo368 baseline —
  // so G could never pass on demo368 and PIN-R37-BG could never pass.
  // Rewritten to demo368-true shipped surfaces only (the same surfaces
  // the sibling tosm G guards): the STROKE_FADE_MS = 1800 fade law,
  // the M4_ROWS[37] seam:null record, and the M5b press. Each clause
  // verified identical on demo368 and on the current tree.
  // (Re-applied unchanged by pinfix2, EE 4251, on base abba834.)
  pin("PIN-R37-G: the shipped legs stand — the fade law still runs to STROKE_FADE_MS = 1800, M4_ROWS[37] still records seam:null, and uiSound(\"press\") still ticks the classifier (RE-PINNED EE 4239: baseline-true clauses, see above)",
    g.includes("const STROKE_FADE_MS = 1800;") &&
      g.includes('37: { fam: "M4-F6", feature: "classifyStroke seam fix", seam: null') &&
      g.includes('sfx.uiSound("press");'));

  return { pins };
}
