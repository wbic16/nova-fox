// ROW114SOTOSMTATI (EE 4193): PIN-R114-* — F-GAME-138 text 40%
// larger (row 114): the missing sound (So), touch->sound (To),
// smell->colour (Sm), taste->shape (Ta) and TIME (Ti) legs,
// pre-registered.
// runRow114SoToSmTaTi(gameUrl) reads one tree's game3.js (+ its
// world.js and textscale.js beside it) and returns { pins: [...] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base this item builds on). On demo368
// every leg pin (0-5) must FAIL by name and the GUARD must PASS.
import { readFileSync, existsSync } from "node:fs";

export async function runRow114SoToSmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const tsUrl = new URL("./textscale.js", gameUrl);
  const T = existsSync(tsUrl) ? await import(tsUrl.href) : null;
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  let Q2 = null;
  try {
    const q = block("// Q2-IMPACT-BEGIN", "function impactRecipe(");
    if (q) Q2 = new Function(q + "; return { materialForBlockName, IMPACT_MATERIALS, IMPACT_ACTIONS };")();
  } catch (err) { Q2 = null; }

  let P = null;
  const pure = block("// ROW114SOTOSMTATI-BEGIN", "// ROW114SOTOSMTATI-END");
  if (pure && H && Q2 && T) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "materialForBlockName", "effectiveTextPx", "TEXT_SCALE",
        pure + "\nreturn { ROW114_SOTOSMTATI, ROW114_TICK_MS, ROW114_PANE_BLOCK, row114TextScaleFactor, row114TextScaleScentClass, row114TextScaleHex, row114TextScaleMaterial, row114TextScaleShapeFrame, row114TextScaleTimeFrame, row114TextScaleRecord, row114TextScaleLegs, playRow114Voice };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, Q2.materialForBlockName, T.effectiveTextPx, T.TEXT_SCALE);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW114SOTOSMTATI-BEGIN");
  pin("PIN-R114-0: game3.js carries the ROW114SOTOSMTATI block in the carrier region (after ROW10SMTATI-END, before stepGrains — outside the Q4/Q5 blocks); its record names row 114, legs So+To+Sm+Ta+Ti, and the applyUiScale / #ee-line site",
    !!P && bi > g.indexOf("// ROW10SMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW114_SOTOSMTATI.row === 114 && P.ROW114_SOTOSMTATI.legs === "So+To+Sm+Ta+Ti" &&
      /applyUiScale/.test(P.ROW114_SOTOSMTATI.site) && /#ee-line/.test(P.ROW114_SOTOSMTATI.site));

  // So + To: the pane's glass, the shipped envelopes, decided purely.
  let so1 = false, soNote = "";
  if (P) {
    const calls = [];
    const kit = { impactSound: (m, a, f) => { calls.push([m, a, f]); return { ok: 1 }; }, stats: {}, ctx: {}, muted: false };
    const first = P.row114TextScaleLegs(null, 1.4);
    const step = P.row114TextScaleLegs(1.4, 1.54);
    const clamp = P.row114TextScaleLegs(1.75, 1.75);
    P.playRow114Voice(kit, "to", 1.54);
    P.playRow114Voice(kit, "so", 1.54);
    P.playRow114Voice(kit, "so", 1.12);
    const none = P.playRow114Voice(kit, "x", 1.4);
    so1 = P.row114TextScaleMaterial() === "M5" && P.row114TextScaleMaterial() === Q2.materialForBlockName("GLASS") &&
      !!first && first.first === true && first.to === false && first.so === false &&
      !!step && step.to === true && step.so === true &&
      !!clamp && clamp.to === true && clamp.so === false &&
      P.row114TextScaleLegs(1.4, NaN) === null &&
      calls.length === 3 && none === null &&
      calls[0][0] === "M5" && calls[0][1] === "A8" && calls[0][2] === 0.2 &&
      calls[1][0] === "M5" && calls[1][1] === "A10" && Math.abs(calls[1][2] - 0.77) < 1e-12 &&
      calls[2][1] === "A10" && Math.abs(calls[2][2] - 0.56) < 1e-12 && calls[2][2] < calls[1][2] &&
      kit.stats.textScaleSteps114 === 1 && kit.stats.textScaleSizes114 === 2 &&
      P.playRow114Voice(null, "to", 1.4) === null;
    soNote = `mat ${P.row114TextScaleMaterial()} calls ${JSON.stringify(calls)}`;
  }
  pin("PIN-R114-1: the So and To legs are the text scale's own voices on its pane's material — materialForBlockName('GLASS') = M5 through the shipped Q2 block table; To = the step envelope A8 at force 0.2 at every application by the hand (a clamped press included), So = the held-hum envelope A10 with force keyed to the effective multiplier (factor / 2: 1.54 -> 0.77, 1.12 -> 0.56) only when the multiplier changes; the first (boot) application only records; counted in textScaleSteps114 / textScaleSizes114", so1, soNote);

  let sm1 = false, smNote = "";
  if (P) {
    const f = P.row114TextScaleShapeFrame(1);
    sm1 = P.ROW114_PANE_BLOCK === "GLASS" &&
      P.row114TextScaleScentClass() === "S-COLD" && P.row114TextScaleScentClass() === W.scentClassForBlock("GLASS") &&
      P.row114TextScaleHex() === W.SCENT_CLASSES["S-COLD"].hex && !W.SCENT_CLASSES["S-COLD"].state &&
      !!f && f.scentClass === "S-COLD" && f.hex === W.SCENT_CLASSES["S-COLD"].hex;
    smNote = `cls ${P.row114TextScaleScentClass()} hex ${P.row114TextScaleHex()}`;
  }
  pin("PIN-R114-2: the Sm leg is the scaled text's pane's own GROK-1B class: the HUD's frosted glass (#ee-line's hudpanel ground behind backdrop-filter blur) resolves through scentClassForBlock('GLASS') = S-COLD, hex from SCENT_CLASSES itself (state-marked classes refused, no hand hex, no new table row)", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && T) {
    const fr = [0.8, 0.9, 1, 1.1, 1.25].map((s) => P.row114TextScaleShapeFrame(s));
    const rec = H.shapeRecipe("credit", { twelfths: 5 });
    const d = fr[2];
    ta1 = fr.every(Boolean) && !!rec &&
      JSON.stringify(fr.map((x) => x.factor)) === JSON.stringify([1.12, 1.26, 1.4, 1.54, 1.75]) &&
      JSON.stringify(fr.map((x) => x.twelfths)) === JSON.stringify([1, 3, 5, 6, 9]) &&
      new Set(fr.map((x) => x.twelfths)).size === 5 &&
      d.factor === T.TEXT_SCALE && d.textScale === 1.4 && d.eeLinePx === T.effectiveTextPx(11.5, 1) &&
      fr[4].eeLinePx === T.effectiveTextPx(11.5, 1.25) &&
      d.family === "ANGULAR" && d.family === rec.family && d.primitive === "shield-hex" && d.primitive === rec.primitive &&
      d.verb === "FILL" && d.filledSegments === 5 && d.segments === 12 && Math.abs(d.fill - 5 / 12) < 1e-12 &&
      P.row114TextScaleShapeFrame(0) === null && P.row114TextScaleShapeFrame("x") === null &&
      P.row114TextScaleShapeFrame(null) === null && P.row114TextScaleShapeFrame(-1) === null;
    taNote = `tw ${fr.map((x) => x && x.twelfths)} f ${fr.map((x) => x && x.factor)}`;
  }
  pin("PIN-R114-3: the Ta frame is the text scale's own quantity — the effective multiplier effectiveTextPx(1, uiScale) (1.12/1.26/1.4/1.54/1.75 across UI_SCALES, exactly TEXT_SCALE at the default) — through the M6 resolver itself: shapeRecipe('credit', {twelfths}) — ANGULAR, shield-hex, verb FILL — twelfths = round((factor - 1) * 12) = 1/3/5/6/9 (distinct at every step), the factor and #ee-line's effective px riding the frame; invalid input resolves null", ta1, taNote);

  let ti1 = false, tiNote = "";
  if (P) {
    const eeOf = (ms) => 4000 + Math.floor(ms / 1000);
    const t = P.row114TextScaleTimeFrame(1000, 3, 11000, 11700, eeOf);
    const r1 = P.row114TextScaleRecord(null, 0, null, 5000);
    const r2 = r1 ? P.row114TextScaleRecord(r1.openedAt, r1.applications, r1.appliedAt, 9000) : null;
    ti1 = P.ROW114_TICK_MS === 1400 && !!t &&
      t.openedEE === 4001 && t.ageS === 10 && t.applications === 3 &&
      Math.abs(t.phase - 0.5) < 1e-12 && t.nextS === 1 && t.seamMs === 1400 &&
      !!r1 && r1.openedAt === 5000 && r1.applications === 1 && r1.appliedAt === 5000 &&
      !!r2 && r2.openedAt === 5000 && r2.applications === 2 && r2.appliedAt === 9000 &&
      P.row114TextScaleTimeFrame(0, 1, 0, 100, eeOf) === null &&
      P.row114TextScaleTimeFrame(5000, 1, 5000, 4000, eeOf) === null &&
      P.row114TextScaleRecord(null, 0, null, 0) === null &&
      g.includes('toast(`UI scale ${SETTINGS.uiScale}×.`, 1400);');
    tiNote = t ? `age ${t.ageS} phase ${t.phase} ee ${t.openedEE}` : "no time frame";
  }
  pin("PIN-R114-4: the Ti leg is the text scale's own applications record: row114TextScaleRecord opens at the first application and renews at each later one (openedAt stands, applications count, appliedAt moves); row114TextScaleTimeFrame reads it against the epoch clock — opening EE, age, applications, and a phase filling across ROW114_TICK_MS 1400 (DERIVED: stepUiScale's own toast window) since the last application; invalid records resolve null", ti1, tiNote);

  pin("PIN-R114-5: the legs are WIRED to the player's surface, never data-only: applyUiScale fires row114TextScaleFire on the line after body[data-uiscale]'s write (boot + every F6/F7 step); row114StepTextScale rides animate() beside row11StepPortrait; row114RenderTextScale draws the ba2-114 glyph into #titlerow beside #ee-line (dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass/factor, fill = the FILL measure in the class accent via scentUiAccent), gives #ee-line its class glow (dataset.row114scent), and writes the ba2-114-time line under #titlerow; the fire sounds playRow114Voice through sfx; textScaleShape114 / textScaleTime114 play hooks expose the frames",
    g.includes("  document.body.dataset.uiscale = uiScaleAttr(SETTINGS.uiScale ?? UI_SCALE_DEFAULT);\n  row114TextScaleFire(Number(document.body.dataset.uiscale)); // ROW114") &&
      g.includes("function row114TextScaleFire(uiScale)") && g.includes("function row114StepTextScale(now)") &&
      g.includes("function row114RenderTextScale(frame, time)") &&
      /row11StepPortrait\(now\);[^\n]*\n  row114StepTextScale\(now\); \/\/ ROW114/.test(g) &&
      g.includes('$("ee-line")') && g.includes('$("titlerow")') &&
      g.includes("ba2-114-glyph") && g.includes("ba2-114-time") && g.includes("line.dataset.row114scent = frame.scentClass;") &&
      g.includes('if (legs.to) playRow114Voice(kit, "to", frame.factor);') &&
      g.includes('if (legs.so) playRow114Voice(kit, "so", frame.factor);') &&
      g.includes("textScaleShape114: () => row114TextScaleShapeLast || null") &&
      g.includes("textScaleTime114: () => row114TextScaleTimeLast || null"));

  pin("PIN-R114-G (GUARD): row 114's shipped surface stands as shipped — M4_ROWS[114] still records seam null (never forced), stepUiScale still steps the ladder, saves and announces the scale, the textscale law still stands on the canvas sites, and the #ee-line still reads the ship stamp",
    g.includes('114: { fam: "M4-F5", feature: "F-GAME-138 text 40% larger", seam: null, why: "no scroll/tap event on a text surface" },') &&
      g.includes("  SETTINGS.uiScale = uiScaleStep(SETTINGS.uiScale ?? UI_SCALE_DEFAULT, dir);\n  saveSettings();\n  applyUiScale();\n  toast(`UI scale ${SETTINGS.uiScale}×.`, 1400);") &&
      g.includes('c.font = canvasFont(700, 18, "sans-serif"); // F-GAME-138: the text-scale law, as every canvas site') &&
      g.includes('$("ee-line").textContent = `EE ${SHIP_EE}`;'));

  return { pins };
}
