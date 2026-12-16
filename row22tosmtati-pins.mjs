// ROW22TOSMTATI (EE 4741): PIN-R22-* — F-GAME-50 Hall name (row 22):
// the Hall naming's own touch (To), scent (Sm), shape (Ta) and time
// (Ti), pre-registered. runRow22(gameUrl) reads one tree's game3.js
// (+ world.js) and returns { pins }. On pristine demo368 every leg
// pin (0-4) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow22(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null, Q2 = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  try {
    const q = block("// Q2-IMPACT-BEGIN", "function impactRecipe(");
    if (q) Q2 = new Function(q + "; return { materialForBlockName, IMPACT_ACTIONS };")();
  } catch (err) { Q2 = null; }
  let P = null;
  const pure = block("// ROW22TOSMTATI-BEGIN", "// ROW22TOSMTATI-END");
  if (pure && H && Q2) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "materialForBlockName",
        pure + "\nreturn { ROW22_TOSMTATI, ROW22_BLOCK, ROW22_STAGES, ROW22_STAGE_MS, ROW22_NAME_MS, row22HallScentClass, row22HallTouchResolve, row22HallNameFrame, row22NameEdge };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, Q2.materialForBlockName);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW22TOSMTATI-BEGIN");
  pin("PIN-R22-0: game3.js carries the ROW22TOSMTATI block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 22, legs To+Sm+Ta+Ti, and the BEAT-barrow / srFireSplit naming site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW22_TOSMTATI.row === 22 && P.ROW22_TOSMTATI.legs === "To+Sm+Ta+Ti" &&
      /BEAT-barrow/.test(P.ROW22_TOSMTATI.site) && /srFireSplit/.test(P.ROW22_TOSMTATI.site));

  let tosm = false, tsNote = "";
  if (P) {
    const a = P.row22HallTouchResolve();
    tosm = P.ROW22_BLOCK === "BRICK" && P.row22HallScentClass() === "S-STONE" &&
      P.row22HallScentClass() === W.scentClassForBlock("BRICK") && !W.SCENT_CLASSES["S-STONE"].state &&
      !!a && a.material === "M3" && a.material === Q2.materialForBlockName("BRICK") &&
      a.action === "A8" && Q2.IMPACT_ACTIONS.A8.name === "step" && a.force === 0.5;
    tsNote = `${P.row22HallScentClass()} ${a && a.material}/${a && a.action}`;
  }
  pin("PIN-R22-1: To + Sm are the Hall's own stuff: its BRICK walls resolve S-STONE through scentClassForBlock (hex from SCENT_CLASSES, state classes refused) and M3 stone through materialForBlockName — touch and smell agree; the naming's touch is the shipped step envelope A8 at force 0.5", tosm, tsNote);

  let tati = false, tNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("block");
    const f0 = P.row22HallNameFrame(1000, 1000), f6 = P.row22HallNameFrame(1000, 4000), f12 = P.row22HallNameFrame(1000, 7200),
      fd = P.row22HallNameFrame(1000, 7500);
    tati = P.ROW22_STAGES === 12 && P.ROW22_STAGE_MS === 500 && P.ROW22_NAME_MS === 6500 && !!rec &&
      !!f0 && f0.twelfths === 0 && f0.fill === 0 && f0.done === false &&
      !!f6 && f6.twelfths === 6 && Math.abs(f6.fill - 0.5) < 1e-12 &&
      !!f12 && f12.twelfths === 12 && f12.fill === 1 && f12.done === false && !!fd && fd.done === true &&
      f6.verb === "FILL" && f6.family === "ANGULAR" && f6.family === rec.family && f6.primitive === "cube" &&
      f6.scentClass === "S-STONE" && f6.hex === W.SCENT_CLASSES["S-STONE"].hex &&
      P.row22HallNameFrame(0, 10) === null && P.row22HallNameFrame(5000, 4000) === null;
    tNote = `tw ${[f0, f6, f12].map((x) => x && x.twelfths)} done ${fd && fd.done}`;
  }
  pin("PIN-R22-2: Ta + Ti — the naming builds in its own stages: row22HallNameFrame resolves shapeRecipe('block') (ANGULAR / cube) with verb FILL, twelve 500 ms stages from the naming filling one twelfth each, held full one stage, done at ROW22_NAME_MS 6500 — not the 7000 ms or 3500 ms toast; invalid times resolve null", tati, tNote);

  let edge = false;
  if (P) edge = P.row22NameEdge(null, 1000) === true && P.row22NameEdge(1000, 1000) === false &&
    P.row22NameEdge(1000, 7000) === false && P.row22NameEdge(1000, 7600) === true;
  const split = (() => { const i = g.indexOf("function srFireSplit(beat, t) {"); const j = i >= 0 ? g.indexOf("\n}\n", i) : -1; return i >= 0 && j > i ? g.slice(i, j) : ""; })();
  pin("PIN-R22-3: the legs are WIRED at the Hall naming and DRAWN, never data-only: the BEAT-barrow entry toast and srFireSplit's Hall split both call row22HallNamed, whose edge names the Hall once per window (sounding row22HallTouch: sfx.impactSound, counted r22HallNamings); row22StepHallName rides animate() beside row69StepForm and draws the hall22 mark beside #comms (S-STONE accent via scentUiAccent, fill = the FILL measure, dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass), removed when done; the hallName22 / hallTouch22 hooks expose the frames",
    edge && g.includes('      toast(BEAT_LINES["BEAT-barrow"], 7000);\n      row22HallNamed(performance.now()); // ROW22') &&
      split.includes('if (beat === "BEAT-barrow") row22HallNamed(performance.now()); // ROW22') &&
      /row69StepForm\(now\);[^\n]*\n  row22StepHallName\(now\); \/\/ ROW22/.test(g) &&
      g.includes("sfx.stats.r22HallNamings = (sfx.stats.r22HallNamings || 0) + 1;") &&
      g.includes("hall22-mark") && g.includes("hall22-fill") && g.includes("m.dataset.shapeVerb = f.verb;") &&
      g.includes("hallName22: () => row22HallNameLast || null") && g.includes("hallTouch22: () => row22HallTouchLast || null"));

  pin("PIN-R22-G (GUARD): row 22's shipped legs stand — the Hall-entry edge still plays BEAT-barrow and toasts its line for 7000 ms, the beat line still names The Unexpected Hall, and srFireSplit still toasts the split name with its run time",
    g.includes('      playBeat("BEAT-barrow");\n      toast(BEAT_LINES["BEAT-barrow"], 7000);\n') &&
      g.includes('"BEAT-barrow": "The Unexpected Hall, Fox.') &&
      g.includes("  toast(`${split.name} — ${formatRunTime(t)}`, 3500);"));

  return { pins };
}
