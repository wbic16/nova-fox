// ROW90TOSMTATI (EE 4747): PIN-R90-* — the Nova Wiki player surface
// (row 90): the open act's own touch (To), scent (Sm), shape (Ta)
// and time (Ti) on a game-owned surface, pre-registered.
// runRow90(gameUrl) reads one tree's game3.js (+ world.js) and
// returns { pins }. On pristine demo368 every leg pin (0-3) must
// FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow90(gameUrl) {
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
    const q = block("// Q2-IMPACT-BEGIN", "// Q2-IMPACT-END");
    if (q) Q2 = new Function("whistleNoteHz", "WHISTLE_SEMITONES", "WHISTLE_BASE_HZ", q + "; return { materialForBlockName, M4_ROWS, m4Resolve };")(() => 440, [0], 440);
  } catch (err) { Q2 = null; }
  let P = null;
  const pure = block("// ROW90TOSMTATI-BEGIN", "// ROW90TOSMTATI-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES",
        pure + "\nreturn { ROW90_TOSMTATI, ROW90_BLOCK, ROW90_STAGES, ROW90_STAGE_MS, ROW90_HOLD_STAGES, ROW90_SHOW_MS, row90WikiScentClass, row90WikiFrame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW90TOSMTATI-BEGIN");
  pin("PIN-R90-0: game3.js carries the ROW90TOSMTATI block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 90, legs To+Sm+Ta+Ti, and the case \"wiki\" open site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW90_TOSMTATI.row === 90 && P.ROW90_TOSMTATI.legs === "To+Sm+Ta+Ti" && /case \\?"wiki\\?"/.test(P.ROW90_TOSMTATI.site));

  let tosm = false, tNote = "";
  if (P && Q2) {
    const rec = Q2.M4_ROWS && Q2.M4_ROWS["90"], r = Q2.m4Resolve(90, {}), r100 = Q2.M4_ROWS["100"];
    tosm = !!rec && !!rec.seam && rec.action === "A4" && rec.mat === "blockname:WOOD" && rec.force === 0.4 &&
      !!r100 && rec.mat === r100.mat && rec.action === r100.action && rec.fam === "M4-F5" &&
      !!r && r.material === Q2.materialForBlockName("WOOD") && r.material === "M2" &&
      P.ROW90_BLOCK === "WOOD" && P.row90WikiScentClass() === "S-GROWTH" && P.row90WikiScentClass() === W.scentClassForBlock("WOOD") &&
      !W.SCENT_CLASSES["S-GROWTH"].state;
    tNote = r ? `${r.material}/${r.action} ${P.row90WikiScentClass()}` : "unseamed";
  }
  pin("PIN-R90-1: To + Sm are the wiki panel's own surface in the codified M4-F5 idiom: M4_ROWS[90] seamed A4 / blockname:WOOD / 0.4 (as row 100's panel), m4Resolve(90) plays M2 wood; the class is scentClassForBlock('WOOD') = S-GROWTH, hex from SCENT_CLASSES, state classes refused", tosm, tNote);

  let tati = false, taNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("block");
    const a = P.row90WikiFrame(1, 0), b = P.row90WikiFrame(3, 1500), c = P.row90WikiFrame(3, 3000), d = P.row90WikiFrame(3, 4000), e = P.row90WikiFrame(20, 100);
    tati = P.ROW90_STAGES === 12 && P.ROW90_STAGE_MS === 250 && P.ROW90_HOLD_STAGES === 4 && P.ROW90_SHOW_MS === 4000 && !!rec &&
      !!a && a.twelfths === 1 && a.stage === 0 && a.shown === 0 && a.done === false &&
      !!b && b.twelfths === 3 && b.stage === 6 && Math.abs(b.shown - 0.125) < 1e-12 &&
      !!c && c.stage === 12 && Math.abs(c.shown - 0.25) < 1e-12 && c.done === false && !!d && d.done === true &&
      !!e && e.twelfths === 12 && e.fill === 1 &&
      b.verb === "FILL" && b.family === "ANGULAR" && b.family === rec.family && b.primitive === "cube" &&
      b.scentClass === "S-GROWTH" && b.hex === W.SCENT_CLASSES["S-GROWTH"].hex &&
      P.row90WikiFrame(0, 0) === null && P.row90WikiFrame(1, -1) === null;
    taNote = `stages ${[a, b, c].map((x) => x && x.stage)} shown ${b && b.shown}`;
  }
  pin("PIN-R90-2: Ta + Ti — the open's measure and its carried presentation: row90WikiFrame resolves shapeRecipe('block') (ANGULAR / cube), FILL one twelfth per open this visit, risen in twelve stages of 250 ms of SEEN time, held four, done at ROW90_SHOW_MS 4000; invalid input resolves null", tati, taNote);

  pin("PIN-R90-3: the legs are WIRED at the open act and DRAWN on the game's own surface, never only the external tab: handleFKey case \"wiki\" sounds m4Touch(90) and calls row90WikiOpen beside the shipped m5Seam(90) before window.open; row90StepWiki(now, dt) rides animate() beside row69StepForm adding the frame's own dt and draws the wiki90 mark beside #comms (S-GROWTH accent via scentUiAccent, fill = the risen measure, dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass/stage, the 'Nova Wiki — opened n' line), removed when done; the wiki90 hook exposes the frame",
    g.includes('    case "wiki": m5Seam(90, "ui", "open"); m4Touch(90, {}); row90WikiOpen(performance.now()); window.open(WIKI_URL, "_blank", "noopener"); break;') &&
      /row69StepForm\(now\);[^\n]*\n(?:  row44StepSandCue\(now\); \/\/ ROW44[^\n]*\n)?  row90StepWiki\(now, dt\); \/\/ ROW90/.test(g) &&
      g.includes("row90SeenMs += Math.max(0, Number(dt) || 0) * 1000;") && g.includes("wiki90-mark") && g.includes("wiki90-fill") &&
      g.includes("box.dataset.shapeVerb = f.verb;") && g.includes("wiki90: () => row90WikiLast || null"));

  pin("PIN-R90-G (GUARD): row 90's shipped legs stand — F1 still opens the Nova Wiki in a new tab through case \"wiki\" with the M5 open voice (m5Seam(90, \"ui\", \"open\")), and the #help line still names F1 the Nova Wiki",
    /case "wiki": m5Seam\(90, "ui", "open"\);[^\n]*window\.open\(WIKI_URL, "_blank", "noopener"\); break;/.test(g) &&
      readFileSync(new URL("./page3.html", gameUrl), "utf8").includes("<b>F1</b> the Nova Wiki"));

  return { pins };
}
