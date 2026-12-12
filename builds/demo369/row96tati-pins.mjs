// ROW96 (audit follow-up): PIN-R96T-* — the Scatter's own shape
// and its own flash clock. Smell, sound and touch already land
// (PIN-R96-*). runRow96TaTi(gameUrl) reads one tree's game3.js.
import { readFileSync } from "node:fs";

export async function runRow96TaTi(gameUrl) {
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
  const pure = block("// ROW96SM-BEGIN", "// ROW96SM-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "scentHaloK", "scentSurfaceTint", "shapeRecipe",
        pure + "\nreturn { ROW96_TATI, ROW96_FLASH_MS, ROW96_HALO_SIZE, scatterFlashK, row96ScatterShapeFrame, row96ScatterHaloScale };")(
        W.scentClassFor, W.SCENT_CLASSES, W.scentHaloK, W.scentSurfaceTint, H.shapeRecipe);
    } catch (err) { P = null; }
  }
  const stepAt = g.indexOf("function row96StepScatter(");
  const step = stepAt >= 0 ? g.slice(stepAt, g.indexOf("\n}\n", stepAt)) : "";

  pin("PIN-R96T-0: game3.js carries ROW96_TATI, naming the flash age as the clock for both the opacity and the halo scale",
    !!P && P.ROW96_TATI.row === 96 && P.ROW96_TATI.legs === "Ta+Ti" && /scatterFlashK/.test(P.ROW96_TATI.site) && /row96ScatterHaloScale/.test(P.ROW96_TATI.site));

  const fresh = P ? P.row96ScatterShapeFrame(0) : null;
  const mid = P ? P.row96ScatterShapeFrame(P.ROW96_FLASH_MS / 2) : null;
  const rec = H ? H.shapeRecipe("monster:smallone") : null;
  pin("PIN-R96T-1: the Ta leg resolves through the M6 resolver — shapeRecipe('monster:smallone'), verb SHRINK, full at the dodge (12 twelfths, the shipped disk) and half the twelfths at half the flash, and the halo scale falls with that fill",
    !!fresh && !!mid && !!rec && fresh.verb === "SHRINK" && fresh.family === rec.family &&
      fresh.primitive === rec.primitive && fresh.primitive === "monster-smallone" &&
      fresh.silhouetteKey === rec.silhouetteKey && fresh.scentClass === "S-GLIMMER" &&
      fresh.hex === W.SCENT_CLASSES["S-GLIMMER"].hex &&
      fresh.filledSegments === 12 && fresh.fill === 1 && fresh.phase === 0 &&
      mid.filledSegments === 6 && mid.fill === 0.5 && mid.phase === 0.5 &&
      P.row96ScatterHaloScale(fresh) === P.ROW96_HALO_SIZE &&
      P.row96ScatterHaloScale(mid) < P.row96ScatterHaloScale(fresh) &&
      P.row96ScatterShapeFrame(P.ROW96_FLASH_MS) === null &&
      P.row96ScatterShapeFrame(-1) === null);

  const k0 = P ? P.scatterFlashK(0, 10) : null;
  const kMid = P ? P.scatterFlashK(P.ROW96_FLASH_MS / 2, 10) : null;
  const kEnd = P ? P.scatterFlashK(P.ROW96_FLASH_MS, 10) : null;
  pin("PIN-R96T-2: the Ti leg is the flash's own age on its own draw. scatterFlashK is 0.6 at the dodge, strictly less at half life, and 0 at ROW96_FLASH_MS; row96StepScatter sets the halo opacity to that k and the scale to the shape frame of the same age",
    k0 === 0.6 && kMid > 0 && kMid < k0 && kEnd === 0 &&
      /const k = scatterFlashK\(age,/.test(step) &&
      /u\.row96Halo\.material\.opacity = k;/.test(step) &&
      /row96ScatterShapeFrame\(age\)/.test(step) &&
      /u\.row96Halo\.scale\.setScalar\(frame \? row96ScatterHaloScale\(frame\) : ROW96_HALO_SIZE\)/.test(step));

  // RE-PINNED EE 4239 (DIAG-PIN-COLLISIONS): the original G also read
  // the row96StepScatter body (color: hex, ROW96_HALO_SIZE) — but
  // row96StepScatter was introduced by the Row 96 Sm ship, AFTER the
  // pristine demo368 baseline, so G could never pass on demo368 and
  // PIN-R96T-BG could never pass. The two count clauses below are the
  // shipped sound/touch guard, verified true (x2 each) on demo368 and
  // on the current tree.
  // (Re-applied unchanged by pinfix2, EE 4251, on base abba834.)
  pin("PIN-R96T-G: the shipped sound and touch stand — both dodge sites still call m5Seam(96, \"ui\", \"dodge\") and m4Touch(96) (RE-PINNED EE 4239: the two verified count clauses only, see above)",
    (g.match(/m5Seam\(96, "ui", "dodge"\)/g) || []).length === 2 &&
      (g.match(/m4Touch\(96, \{ kind: (m|best)\.kind \}\)/g) || []).length === 2);

  return { pins };
}
