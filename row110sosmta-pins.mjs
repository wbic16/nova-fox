// ROW110SOSMTA (EE 4757): PIN-R110-* — F-GAME-133, context-sensitive
// mouse capture (row 110): the intent capture's own sound (So), scent
// (Sm) and shape (Ta), pre-registered. runRow110(gameUrl) reads one
// tree's game3.js (+ world.js) and returns { pins }. On pristine
// demo368 every leg pin (0-3) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow110(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = i >= 0 ? g.indexOf(b, i + a.length) : -1; return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null, Q2 = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  try {
    const q = block("// Q2-IMPACT-BEGIN", "// Q2-IMPACT-END");
    if (q) Q2 = new Function("whistleNoteHz", "WHISTLE_SEMITONES", "WHISTLE_BASE_HZ", q + "; return { M4_ROWS, materialForBlockName, IMPACT_ACTIONS };")(() => 440, [0], 440);
  } catch (err) { Q2 = null; }
  let P = null;
  const pure = block("// ROW110SOSMTA-BEGIN", "// ROW110SOSMTA-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES",
        pure + "\nreturn { ROW110_SOSMTA, ROW110_BLOCK, ROW110_CAPTURE, ROW110_RELEASE, row110ScentClass, row110PushFrame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW110SOSMTA-BEGIN");
  pin("PIN-R110-0: game3.js carries the ROW110SOSMTA block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 110, legs So+Sm+Ta, and the intent capture site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW110_SOSMTA.row === 110 && P.ROW110_SOSMTA.legs === "So+Sm+Ta" && /intent/.test(P.ROW110_SOSMTA.site));

  const contact = block("function m4CaptureContact() {", "function dragCaptureEnd(");
  let so = false, soNote = "";
  if (P && Q2) {
    const rec = Q2.M4_ROWS["110"];
    so = !!rec && rec.mat === "blockname:" + P.ROW110_BLOCK && Q2.materialForBlockName(P.ROW110_BLOCK) === "M2" &&
      P.ROW110_CAPTURE.action === "A10" && Q2.IMPACT_ACTIONS.A10.name === "hold" && P.ROW110_CAPTURE.force === 0.35 &&
      P.ROW110_RELEASE.action === "A3" && Q2.IMPACT_ACTIONS.A3.name === "recoil" && P.ROW110_RELEASE.force === 0.25 &&
      !!contact && contact.includes('else if (cause === "intent") { m4Touch(110, {}); row110CaptureFire(); }') &&
      g.includes("  intentCap.intentUnlock = false;\n  if (intentReleased) row110ReleaseFire();") &&
      g.includes('row110Sound(ROW110_CAPTURE, "r110Captures");') && g.includes('row110Sound(ROW110_RELEASE, "r110Releases");') &&
      g.includes("sfx.stats[counter] = (sfx.stats[counter] || 0) + 1;");
    soNote = `${rec && rec.mat} capture ${P.ROW110_CAPTURE.action} release ${P.ROW110_RELEASE.action}`;
  }
  pin("PIN-R110-1: the So leg is the intent capture's own voice: at m4CaptureContact's 'intent' branch the hold (A10 on the row's own M2 wood, force 0.35, counted r110Captures) and at the intent release in pointerlockchange the recoil (A3, 0.25, counted r110Releases) — through the shipped impact kit, not row 85's uiSound('press') and not a new Q3 vocabulary entry", so, soNote);

  let smta = false, sNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("block");
    const z = P.row110PushFrame(0, 0, 260, 5464), half = P.row110PushFrame(130, 0, 260, 5464), spin = P.row110PushFrame(0, -2732, 260, 5464),
      full = P.row110PushFrame(400, 0, 260, 5464);
    smta = P.row110ScentClass() === "S-GROWTH" && P.row110ScentClass() === W.scentClassForBlock("WOOD") && !W.SCENT_CLASSES["S-GROWTH"].state &&
      !!z && z.twelfths === 0 && z.fill === 0 && !!half && half.twelfths === 6 && Math.abs(half.fill - 0.5) < 1e-12 &&
      !!spin && spin.twelfths === 6 && !!full && full.twelfths === 12 && full.push === 1 &&
      half.verb === "FILL" && half.family === "ANGULAR" && half.family === rec.family && half.primitive === "cube" &&
      half.hex === W.SCENT_CLASSES["S-GROWTH"].hex && P.row110PushFrame(0, 0, 0, 5464) === null && P.row110PushFrame(NaN, 0, 260, 5464) === null;
    sNote = `push 0/half/spin/full -> ${[z, half, spin, full].map((x) => x && x.twelfths)}`;
  }
  pin("PIN-R110-2: Sm + Ta are the intent capture's own: the row's WOOD through scentClassForBlock = S-GROWTH (hex from SCENT_CLASSES), and the capture's live push toward release — max(exitCumY / INTENT_PITCH_SAT_PX, |spinCumX| / INTENT_SPIN_PX) in twelfths — through shapeRecipe('block') ANGULAR cube FILL (0 at rest, 6 at half the pitch or spin threshold, 12 at release)", smta, sNote);

  pin("PIN-R110-3: the legs are DRAWN on the capture's own surface while the intent holds the mouse, never data-only: row110StepCapture rides animate() beside row69StepForm, reads intentCap's exitCumY / spinCumX against INTENT_PITCH_SAT_PX / INTENT_SPIN_PX, and fills the intent110 mark under the crosshair (S-GROWTH accent via scentUiAccent, fill = the FILL measure, dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass); it hides on any unlock; the intent110 hook exposes the frame",
    /row69StepForm\(now\);[^\n]*\n  row110StepCapture\(now\); \/\/ ROW110/.test(g) &&
      g.includes("row110PushFrame(intentCap.exitCumY, intentCap.spinCumX, INTENT_PITCH_SAT_PX, INTENT_SPIN_PX)") &&
      g.includes("intent110-mark") && g.includes("intent110-fill") && g.includes('if (row110Mark) row110Mark.style.display = "none";') &&
      g.includes("intent110: () => row110PushLast || null"));

  pin("PIN-R110-G (GUARD): row 110's shipped legs stand — intentCaptureTry still asks for the lock with cause 'intent', the capture contact still sounds m4Touch(110) for it, the intent windows stand (INTENT_HOLDOFF_MS 2000, INTENT_PITCH_SAT_MS 500, INTENT_SPIN_WINDOW_MS 1500), and the capture edge still records m5Seam(110, 'own')",
    g.includes('  m4CaptureCause = "intent";\n  lockPointer();') && !!contact && contact.includes("m4Touch(110, {})") &&
      g.includes("const INTENT_HOLDOFF_MS = 2000;") && g.includes("const INTENT_PITCH_SAT_MS = 500;") && g.includes("const INTENT_SPIN_WINDOW_MS = 1500;") &&
      g.includes('m5Seam(110, "own")'));

  return { pins };
}
