// ROW116SMTATI (EE 4755): PIN-R116-* — F-GAME-140, the menu row is not
// busy (row 116): the menu's own smell->colour (Sm), taste->shape (Ta)
// and TIME (Ti), pre-registered. runRow116(gameUrl) reads one tree's
// game3.js (+ world.js, menufold.js) and returns { pins }. On pristine
// demo368 every leg pin (0-3) must FAIL by name and the GUARD must PASS.
import { readFileSync, existsSync } from "node:fs";

export async function runRow116(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const mfUrl = new URL("./menufold.js", gameUrl);
  const MF = existsSync(mfUrl) ? await import(mfUrl.href) : null;
  const block = (a, b) => { const i = g.indexOf(a), j = i >= 0 ? g.indexOf(b, i + a.length) : -1; return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null, Q2 = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  try {
    const q = block("// Q2-IMPACT-BEGIN", "// Q2-IMPACT-END");
    if (q) Q2 = new Function("whistleNoteHz", "WHISTLE_SEMITONES", "WHISTLE_BASE_HZ", q + "; return { M4_ROWS };")(() => 440, [0], 440);
  } catch (err) { Q2 = null; }
  let P = null;
  const pure = block("// ROW116SMTATI-BEGIN", "// ROW116SMTATI-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES",
        pure + "\nreturn { ROW116_SMTATI, ROW116_BLOCK, ROW116_STAGES, ROW116_STAGE_MS, row116ScentClass, row116MenuFrame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW116SMTATI-BEGIN");
  pin("PIN-R116-0: game3.js carries the ROW116SMTATI block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 116, legs Sm+Ta+Ti, and the toggleMenu site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW116_SMTATI.row === 116 && P.ROW116_SMTATI.legs === "Sm+Ta+Ti" && /toggleMenu/.test(P.ROW116_SMTATI.site));

  let sm = false, smNote = "";
  if (P && Q2) {
    const rec = Q2.M4_ROWS && Q2.M4_ROWS["116"];
    sm = !!rec && rec.mat === "blockname:" + P.ROW116_BLOCK && P.row116ScentClass() === "S-GROWTH" &&
      P.row116ScentClass() === W.scentClassForBlock("WOOD") && !W.SCENT_CLASSES["S-GROWTH"].state;
    smNote = `${rec && rec.mat} -> ${P.row116ScentClass()}`;
  }
  pin("PIN-R116-1: the Sm leg is the class the menu's own touch carries: M4_ROWS[116]'s material blockname:WOOD through scentClassForBlock = S-GROWTH (touch and smell agree), hex from SCENT_CLASSES, state classes refused", sm, smNote);

  let tati = false, tNote = "";
  if (P && H) {
    const total = MF ? MF.MENU_PRIMARY.length + MF.MENU_MORE.length : 11;
    const rec = H.shapeRecipe("block");
    const folded = P.row116MenuFrame(4, total, 1800), open = P.row116MenuFrame(11, total, 1800), phone = P.row116MenuFrame(1, total, 1800),
      s0 = P.row116MenuFrame(4, total, 0), s6 = P.row116MenuFrame(11, total, 900), held = P.row116MenuFrame(11, total, 60000);
    tati = total === 11 && P.ROW116_STAGES === 12 && P.ROW116_STAGE_MS === 150 && !!rec &&
      !!folded && folded.twelfths === 4 && !!open && open.twelfths === 12 && !!phone && phone.twelfths === 1 &&
      !!s0 && s0.stage === 0 && s0.shown === 0 && !!s6 && s6.stage === 6 && Math.abs(s6.shown - 0.5) < 1e-12 &&
      !!held && held.risen === true && held.shown === 1 &&
      folded.verb === "FILL" && folded.family === "ANGULAR" && folded.family === rec.family && folded.primitive === "cube" &&
      folded.hex === W.SCENT_CLASSES["S-GROWTH"].hex &&
      P.row116MenuFrame(12, 11, 0) === null && P.row116MenuFrame(4, 0, 0) === null && P.row116MenuFrame(4, 11, -1) === null;
    tNote = `folded ${folded && folded.twelfths} open ${open && open.twelfths} phone ${phone && phone.twelfths}`;
  }
  pin("PIN-R116-2: Ta + Ti — the menu row's own busyness: the doors of MENU_PRIMARY + MENU_MORE (eleven) standing rendered, in twelfths, through shapeRecipe('block') (ANGULAR / cube, FILL): folded 4 -> 4/12, 'more' open 11 -> 12/12, a phone's 1 -> 1/12; it rises in twelve 150 ms stages of seen time while the menu is open and holds risen; invalid input resolves null", tati, tNote);

  const tm = block("function toggleMenu(force) {", "function closeMenu()");
  pin("PIN-R116-3: the legs are WIRED at the menu's open act and DRAWN on the menu, never data-only: toggleMenu's open branch calls row116MenuOpen after openPanel('menu') (counting the row's rendered doors from MENU_PRIMARY / MENU_MORE); row116StepMenu(now, dt) rides animate() beside row69StepForm and, while #menu stands open, draws the menu116 mark under the menu's heading (S-GROWTH accent via scentUiAccent, fill = the risen measure, the 'Menu row: n of 11 doors standing' line, dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass/stage), removed at close; the menu116 hook exposes the frame",
    !!tm && tm.includes('openPanel("menu"); row116MenuOpen();') &&
      /row69StepForm\(now\);[^\n]*\n  row116StepMenu\(now, dt\); \/\/ ROW116/.test(g) &&
      g.includes("MENU_PRIMARY.concat(MENU_MORE)") && g.includes('menu.insertBefore(m, head ? head.nextSibling : menu.firstChild);') &&
      g.includes("menu116-fill") && g.includes("Menu row: ${f.standing} of ${f.total} doors standing") &&
      g.includes("menu116: () => row116MenuLast || null"));

  pin("PIN-R116-G (GUARD): row 116's shipped legs stand — toggleMenu still sounds uiSound open/close and m4Touch(116) on the hand on the menu rows, and menufold.js still folds four primary doors and seven more",
    !!tm && tm.includes('sfx.uiSound(show ? "open" : "close");') && tm.includes("m4Touch(116, {});") &&
      !!MF && MF.MENU_PRIMARY.length === 4 && MF.MENU_MORE.length === 7);

  return { pins };
}
