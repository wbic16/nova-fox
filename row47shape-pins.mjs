// ROW47 (audit follow-up): PIN-R47-* — the giver's halo takes
// her own figure and fills with the beat. Smell, touch and
// the fade are already drawn.
import { readFileSync } from "node:fs";

export async function runRow47Shape(gameUrl) {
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
  const pure = block("// Row 47's missing taste->shape", "function giverScentHalo(");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", pure + "\nreturn { ROW47_SHAPE, row47GiverShapeFrame };")(H.shapeRecipe);
    } catch (err) { P = null; }
  }
  const haloAt = g.indexOf("function giverScentHalo(");
  const halo = haloAt >= 0 ? g.slice(haloAt, g.indexOf("\n}\n", haloAt)) : "";

  pin("PIN-R47-0: game3.js carries the row 47 shape record, naming the offer and the complete",
    !!P && P.ROW47_SHAPE.row === 47 && P.ROW47_SHAPE.leg === "Ta" && /giverScentHalo/.test(P.ROW47_SHAPE.site));

  const offer = P ? P.row47GiverShapeFrame("offer", "joi") : null;
  const done = P ? P.row47GiverShapeFrame("complete", "joi") : null;
  const fig = H ? H.shapeRecipe("giver:joi") : null;
  const six = H ? H.shapeRecipe("credit", { twelfths: 6 }) : null;
  const twelve = H ? H.shapeRecipe("credit", { twelfths: 12 }) : null;
  pin("PIN-R47-1: the Ta leg resolves through the M6 resolver — shapeRecipe('giver:'+id) is the figure, shapeRecipe('credit') fills six twelfths on the offer and twelve on the thank-you, verb FILL, and the thank-you stands larger than the offer for the same giver",
    !!offer && !!done && !!fig && !!six && !!twelve &&
      offer.verb === "FILL" && offer.primitive === "figure" && offer.primitive === fig.primitive &&
      offer.family === fig.family && offer.archetype === fig.archetype &&
      offer.proportions.w === fig.proportions.w && offer.proportions.h === fig.proportions.h &&
      offer.filledSegments === 6 && offer.fill === six.fill && offer.fill === 0.5 &&
      done.filledSegments === 12 && done.fill === twelve.fill && done.fill === 1 &&
      done.radiusScale > offer.radiusScale &&
      P.row47GiverShapeFrame("offer", "") === null && P.row47GiverShapeFrame("busy", "joi") === null &&
      P.row47GiverShapeFrame(null, "joi") === null);

  pin("PIN-R47-2: the same sphere is drawn. The figure and the fill scale its radius: giverScentHalo multiplies the shipped radius by radiusScale, records the frame when the mesh has userData, and both Joy's beats and both approach beats pass offer or complete",
    /row47GiverShapeFrame\(action,\s*giver && giver\.id\)/.test(halo) &&
      /frame \? frame\.radiusScale : 1/.test(halo) &&
      halo.includes("if (mesh.userData) mesh.userData.giverShape47 = frame;") &&
      g.includes('giverScentHalo(giver, "offer")') && g.includes('giverScentHalo(giver, "complete")') &&
      (g.match(/giverScentHalo\(giver, "offer"\)/g) || []).length === 2 &&
      (g.match(/giverScentHalo\(giver, "complete"\)/g) || []).length === 2);

  pin("PIN-R47-G: the shipped smell, touch and fade stand — the shell is still SCENT_CLASSES[cls].hex from scentSurfaceClass('collectible'), m4Touch(47) still fires at each beat, and the shell still fades over QG_SCENT_HALO_MS",
    halo.includes("color: SCENT_CLASSES[cls].hex") &&
      g.includes('candLegsSm(47, scentSurfaceClass("collectible"))') &&
      (g.match(/m4Touch\(47, \{\}\)/g) || []).length === 4 &&
      g.includes("h.mesh.material.opacity = SCENT_UI_ALPHA_MAX * (1 - age / QG_SCENT_HALO_MS);"));

  return { pins };
}
