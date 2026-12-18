// ROW32SMTA (EE 4729): PIN-R32-* — Slope-probe hardening (row 32):
// the missing smell->colour (Sm) and taste->shape (Ta) legs on the
// #sloperecord panel, pre-registered.
// runRow32SmTa(gameUrl) reads one tree's game3.js (+ its world.js)
// and returns { pins: [...] }. test3.mjs runs it on this tree (every
// pin must pass) and on pristine demo368. On demo368 every leg pin
// (0-3) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow32SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  let Q6 = null;
  try {
    const q = block("// Q6-BEGIN", "// Q6-END");
    if (q) Q6 = new Function(q + "; return { surfaceRecipe };")();
  } catch (err) { Q6 = null; }

  let P = null;
  const pure = block("// ROW32SMTA-BEGIN", "// ROW32SMTA-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentSurfaceClass", "SCENT_CLASSES",
        pure + "\nreturn { ROW32_SMTA, ROW32_RECORD_CAP, row32SlopeScentClass, row32SlopeShapeFrame };")(
        H.shapeRecipe, W.scentSurfaceClass, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }
  const desc = Q6 ? Q6.surfaceRecipe("sloperecord", null) : null;

  const bi = g.indexOf("// ROW32SMTA-BEGIN");
  pin("PIN-R32-0: game3.js carries the ROW32SMTA block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains — outside the Q4/Q5/Q6 blocks); its record names row 32, legs Sm+Ta, and the #sloperecord / ba2SlopeLook site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      (g.indexOf("// Q6-BEGIN") < 0 || bi < g.indexOf("// Q6-BEGIN") || bi > g.indexOf("// Q6-END")) &&
      P.ROW32_SMTA.row === 32 && P.ROW32_SMTA.legs === "Sm+Ta" &&
      /#sloperecord/.test(P.ROW32_SMTA.site) && /ba2SlopeLook/.test(P.ROW32_SMTA.site) && /useViewport/.test(P.ROW32_SMTA.site) && P.ROW32_RECORD_CAP === 12);

  let sm = false, smNote = "";
  if (P && desc) {
    const f = P.row32SlopeShapeFrame(desc, []);
    sm = desc.row === 32 && desc.accent === "S-GLIMMER" &&
      P.row32SlopeScentClass(desc) === "S-GLIMMER" && P.row32SlopeScentClass(desc) === W.scentSurfaceClass("rift") &&
      !W.SCENT_CLASSES["S-GLIMMER"].state && !!f && f.scentClass === "S-GLIMMER" && f.hex === W.SCENT_CLASSES["S-GLIMMER"].hex &&
      P.row32SlopeScentClass({ ...desc, accent: "S-DANGER" }) === null &&
      P.row32SlopeScentClass({ ...desc, row: 60 }) === null && P.row32SlopeScentClass(null) === null;
    smNote = `cls ${P.row32SlopeScentClass(desc)} hex ${f && f.hex}`;
  }
  pin("PIN-R32-1: the Sm leg is the slope record's own GROK-1B class: scentSurfaceClass('rift') = S-GLIMMER, agreeing with the recipe's own accent (a disagreeing or state-marked accent such as S-DANGER resolves null — an unproven walk never paints the panel red), hex only from SCENT_CLASSES", sm, smNote);

  let ta = false, taNote = "";
  if (P && desc && H) {
    const a = P.row32SlopeShapeFrame(desc, []);
    const b = P.row32SlopeShapeFrame(desc, [{ rise: 3.2, crossed: true }, { rise: 2.55, crossed: false }, { rise: 4, crossed: true }]);
    const c = P.row32SlopeShapeFrame(desc, [{ rise: 3.2, crossed: true }, { rise: 2.55, crossed: false }]);
    const full = P.row32SlopeShapeFrame(desc, Array.from({ length: 14 }, () => ({ rise: 2, crossed: true })));
    const rec = H.shapeRecipe("credit", { twelfths: 2 });
    ta = !!a && !!b && !!c && !!full && !!rec &&
      a.verb === "FILL" && a.twelfths === 0 && a.fill === 0 && a.walked === 0 &&
      b.verb === "FILL" && b.twelfths === 2 && b.proven === 2 && b.walked === 3 && b.latestRise === 4 && Math.abs(b.fill - 2 / 12) < 1e-12 &&
      c.verb === "NOTCH" && c.twelfths === 1 && c.latestRise === 2.55 &&
      full.twelfths === 12 && full.fill === 1 &&
      b.family === "ANGULAR" && b.family === desc.shapeFamily && b.family === rec.family &&
      b.primitive === "shield-hex" && b.primitive === rec.primitive && b.segments === 12 &&
      ["FILL", "NOTCH"].includes(c.verb) &&
      P.row32SlopeShapeFrame({ ...desc, shapeFamily: "ROUND" }, []) === null && P.row32SlopeShapeFrame(null, []) === null;
    taNote = b ? `b ${b.verb}/${b.twelfths} c ${c && c.verb}/${c && c.twelfths}` : "no frame";
  }
  pin("PIN-R32-2: the Ta frame is the slope record's own reading through the M6 resolver: shapeRecipe('credit', {twelfths}) — ANGULAR (the recipe's own shapeFamily), shield-hex — one twelfth per walk proven walkable (twelve kept, full at twelve); verb FILL while the latest walk was proven, NOTCH (owed) when it was not — only GROK-1C verbs; a family disagreeing with the recipe resolves null", ta, taNote);

  const fb = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };
  pin("PIN-R32-3: the legs are DRAWN on the row's own panel at its own event, never data-only: useViewport calls row32SlopeDraw on the line after the shipped ba2SlopeLook() (the look that stands #sloperecord), syncViewports on the line after its ba2RenderSlopeRecord() re-read; row32RenderSlope sets #sloperecord's border to the class through scentUiAccent (dataset.row32scent) and draws the slope32 glyph (dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass, fill height = the FILL measure in the class accent, the notch shown only for NOTCH); the slopeShape32 play hook exposes the frame",
    fb("useViewport").includes("  ba2SlopeLook(); // BA-2 (EE 3007): row 32 — the slope record stands at the look seam\n  row32SlopeDraw(); // ROW32") &&
      fb("syncViewports").includes("  ba2RenderSlopeRecord(); // BA-2 (EE 3007): the slope record is re-read at every sync too\n  row32SlopeDraw(); // ROW32") &&
      fb("row32SlopeDraw").includes('row32RenderSlope(surfaceRecipe("sloperecord", null), Array.isArray(ba2SlopeLog) ? ba2SlopeLog.slice() : [])') &&
      g.includes("function row32RenderSlope(desc, slopes)") && g.includes('$("sloperecord")') &&
      g.includes("el.dataset.row32scent = frame.scentClass;") && g.includes("if (acc) el.style.borderColor = acc;") &&
      g.includes("slope32-glyph") && g.includes("slope32-fill") && g.includes('notch.style.display = frame.verb === "NOTCH" ? "block" : "none";') &&
      g.includes("slopeShape32: () => row32SlopeShapeLast || null"));

  pin("PIN-R32-G (GUARD): row 32's shipped legs stand as shipped — ba2SlopeRecipe still carries accent S-GLIMMER and shapeFamily ANGULAR, ba2SlopeLook still sounds the rift preview (So) and the M8 step (To) at the look, the slope record's lines still render through q6RenderLines, and GROK-1B's surface table still names the rift S-GLIMMER",
    g.includes('lines, accent: "S-GLIMMER", shapeFamily: "ANGULAR",') &&
      g.includes("setTimeout(() => { sfx.travelSound(d.sound.arg, d.sound.opts); sfx.impactSound(d.touch.material, d.touch.action, d.touch.force); }, BA2_SEAM_GAP_MS);") &&
      g.includes('  q6RenderLines("sloperecord-lines", surfaceRecipe("sloperecord", { slopes: Array.isArray(ba2SlopeLog) ? ba2SlopeLog.slice() : [] }));') &&
      W.scentSurfaceClass("rift") === "S-GLIMMER");

  return { pins };
}
