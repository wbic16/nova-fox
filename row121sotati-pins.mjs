// ROW121SOTATI (EE 4759): PIN-R121-* — Graphics #6, portal frames (the
// Workshop viewport-pane identity, row 121): the pane-use act's own
// sound (So), shape (Ta) and time (Ti), pre-registered.
// runRow121(gameUrl) reads one tree's game3.js (+ world.js) and returns
// { pins }. On pristine demo368 every leg pin (0-3) must FAIL by name
// and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow121(gameUrl) {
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
    if (q) Q2 = new Function("whistleNoteHz", "WHISTLE_SEMITONES", "WHISTLE_BASE_HZ", q + "; return { materialForBlockName, IMPACT_ACTIONS };")(() => 440, [0], 440);
  } catch (err) { Q2 = null; }
  let P = null;
  const pure = block("// ROW121SOTATI-BEGIN", "// ROW121SOTATI-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentSurfaceClass", "SCENT_CLASSES",
        pure + "\nreturn { ROW121_SOTATI, ROW121_SOUND_BLOCK, ROW121_HOLD, ROW121_STAGES, ROW121_STAGE_MS, row121PaneFrame };")(
        H.shapeRecipe, W.scentSurfaceClass, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW121SOTATI-BEGIN");
  pin("PIN-R121-0: game3.js carries the ROW121SOTATI block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 121, legs So+Ta+Ti, and the useViewport pane site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW121_SOTATI.row === 121 && P.ROW121_SOTATI.legs === "So+Ta+Ti" && /useViewport/.test(P.ROW121_SOTATI.site));

  const uv = block("function useViewport(vm) {", "function endViewportLook()");
  let so = false, soNote = "";
  if (P && Q2) {
    so = P.ROW121_SOUND_BLOCK === "CRYSTAL" && W.scentClassForBlock("CRYSTAL") === W.scentSurfaceClass("frame") &&
      Q2.materialForBlockName("CRYSTAL") === "M8" && P.ROW121_HOLD.action === "A10" && Q2.IMPACT_ACTIONS.A10.name === "hold" && P.ROW121_HOLD.force === 0.3 &&
      !!uv && uv.includes("  m4bTouch(121, {}); // M4b (EE 2876): row 121 — the hand on a viewport frame\n  row121PaneUse(vm); // ROW121") &&
      g.includes("sfx.stats.r121PaneLooks = (sfx.stats.r121PaneLooks || 0) + 1;") &&
      !/travelSound|tvTouch\(/.test(block("function row121PaneUse(vm) {", "function row121StepPane(") || "x travelSound");
    soNote = `frame ${W.scentSurfaceClass("frame")} = CRYSTAL ${W.scentClassForBlock("CRYSTAL")} -> ${Q2.materialForBlockName("CRYSTAL")}`;
  }
  pin("PIN-R121-1: the So leg is the pane's own voice at useViewport (after the shipped m4bTouch(121)): the frame's standing class S-GLIMMER names its stuff — CRYSTAL in GROK-1B, M8 glimmer in Q2 — held (A10, force 0.3), counted r121PaneLooks; no travel sound and no tv touch (rows 87/94/119's)", so, soNote);

  let tati = false, tNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("block");
    const a = P.row121PaneFrame(5, 2, 0), b = P.row121PaneFrame(5, 2, 900), c = P.row121PaneFrame(5, 2, 1800), d = P.row121PaneFrame(14, 3, 60000);
    tati = P.ROW121_STAGES === 12 && P.ROW121_STAGE_MS === 150 && !!rec &&
      !!a && a.twelfths === 5 && a.stage === 0 && a.shown === 0 && a.taken === 2 && a.standing === 5 &&
      !!b && b.stage === 6 && Math.abs(b.shown - 5 / 24) < 1e-12 && !!c && c.risen === true && Math.abs(c.shown - 5 / 12) < 1e-12 &&
      !!d && d.twelfths === 12 && d.shown === 1 &&
      a.verb === "FILL" && a.family === "ANGULAR" && a.family === rec.family && a.primitive === "cube" && a.scentClass === "S-GLIMMER" &&
      P.row121PaneFrame(0, 1, 0) === null && P.row121PaneFrame(3, 4, 0) === null && P.row121PaneFrame(3, 1, -1) === null;
    tNote = `5 panes tw ${a && a.twelfths}, rise ${[a, b, c].map((x) => x && x.stage)}`;
  }
  pin("PIN-R121-2: Ta + Ti — the pane row's own quantity: the panes standing in the Workshop's viewport row, one twelfth each, through shapeRecipe('block') (ANGULAR cube, FILL), the taken pane's place on the frame; it rises in twelve 150 ms stages of seen time while the look stands and holds risen; invalid input resolves null", tati, tNote);

  pin("PIN-R121-3: the legs are WIRED at the pane-use act and DRAWN where the player looks, never data-only, and never gating the panes: row121PaneUse counts viewportMeshes and the taken pane; row121StepPane(now, dt) rides animate() at the end of the row69StepForm step chain (after row116StepMenu, re-anchored EE 6812: row44/row116 pins hold the nearer adjacencies), adding the frame's own dt while state.viewportLook stands, and draws the pane121 mark (the frame's S-GLIMMER accent via scentUiAccent, fill = the risen measure, the 'Pane k of n' line, dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass/stage), hidden when the look ends; the ROW121 blocks touch no pane refresh; the pane121 hook exposes the frame",
    /row116StepMenu\(now, dt\);[^\n]*\n  row121StepPane\(now, dt\); \/\/ ROW121/.test(g) &&
      g.includes("row121Standing = viewportMeshes.length;") && g.includes("row121Taken = viewportMeshes.indexOf(vm) + 1;") &&
      g.includes("pane121-mark") && g.includes("pane121-fill") && g.includes("Pane ${f.taken} of ${f.standing}") &&
      g.includes("pane121: () => row121PaneLast || null") &&
      !/stepViewportPanes|viewportPanes|\.render\(/.test((block("// ROW121-RUNTIME-BEGIN", "// ROW121-RUNTIME-END") || "").replace(/^\/\/.*$/gm, "")));

  pin("PIN-R121-G (GUARD): row 121's shipped legs stand — useViewport still fires m4bTouch(121) once the pane is resolved, viewportFrameColor still tints the frame bars with scentSurfaceClass('frame') (S-GLIMMER), and the panes still refresh frame-locked through stepViewportPanes",
    /function useViewport\(vm\) \{\n  if \(!vm\) return;\n  m4bTouch\(121, \{\}\);/.test(g) &&
      g.includes('return scentSurfaceTint(state.workshopLights ? 0x2a2f3a : 0xdfe8ff, scentSurfaceClass("frame"));') &&
      g.includes("function stepViewportPanes("));

  return { pins };
}
