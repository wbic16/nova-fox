// ROW115-SMTATI (EE 4753): PIN-R115-* — F-GAME-139 the board panel
// is not busy (row 115): the missing smell->color (Sm), taste->shape
// (Ta) and TIME (Ti) legs, keyed to the board panel's own mark.
// runRow115SmTaTi(gameUrl) reads one tree's game3.js (+ world.js and
// boardfold.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow115SmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const BF = await import(new URL("./boardfold.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// ROW115SMTATI-BEGIN", "// ROW115SMTATI-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "scentUiAccent",
        pure + "\nreturn { ROW115_SMTATI, ROW115_BLOCK, ROW115_STAGE_MS, row115ScentClass, row115Foldable, row115Target, row115Stage, row115MarkFrame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, W.scentUiAccent);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW115SMTATI-BEGIN");
  pin("PIN-R115-0: game3.js carries the ROW115SMTATI pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 115, legs Sm+Ta+Ti, and the board panel (#board, toggleBoard, BOARD_GROUPS, animate) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW115_SMTATI.row === 115 && P.ROW115_SMTATI.legs === "Sm+Ta+Ti" &&
      /#board/.test(P.ROW115_SMTATI.site) && /toggleBoard/.test(P.ROW115_SMTATI.site) && /BOARD_GROUPS/.test(P.ROW115_SMTATI.site) && /animate\(\)/.test(P.ROW115_SMTATI.site));

  // Ti: the stage clock walks the shown fill one twelfth per tick toward the target, holds, and leaves
  let ti = false, tiNote = "";
  if (P) {
    const T = P.ROW115_STAGE_MS;
    let s = { shown: 0, carryMs: 0 }, ticks = 0, trail = [];
    while (s.shown !== 12 && ticks < 50) { s = P.row115Stage(s.shown, 12, s.carryMs, T); ticks++; trail.push(s.shown); }
    const hold = P.row115Stage(12, 12, 0, 10 * T);
    const leave = P.row115Stage(12, 5, 0, T);
    const part = P.row115Stage(3, 9, 0, T / 2), part2 = P.row115Stage(part.shown, 9, part.carryMs, T / 2);
    const burst = P.row115Stage(0, 12, 0, 3 * T);
    ti = ticks === 12 && trail.join() === "1,2,3,4,5,6,7,8,9,10,11,12" &&
      hold.shown === 12 && hold.moved === 0 && hold.holding && hold.carryMs === 0 &&
      leave.shown === 11 && leave.moved === 1 && !leave.holding &&
      part.shown === 3 && part.moved === 0 && part2.shown === 4 &&
      burst.shown === 3 && burst.moved === 3 && T === 90;
    tiNote = `0->12 in ${ticks} ticks; leave 12->${leave.shown}; half-ticks 3->${part.shown}->${part2.shown}`;
  }
  pin("PIN-R115-1: the Ti leg is the mark's own stage clock, ROW115_STAGE_MS (90 ms): each tick moves the shown fill ONE twelfth toward the target (empty to full in 12 ticks), it holds at the target without banking time, it leaves a twelfth a tick when the target drops, and part-ticks carry to the next", ti, tiNote);

  let sm = false, smNote = "";
  if (P) {
    const f = P.row115MarkFrame(2, 5, 5);
    sm = !!f && P.ROW115_BLOCK === "WOOD" && P.row115ScentClass() === W.scentClassForBlock("WOOD") && f.scentClass === "S-GROWTH" &&
      !W.SCENT_CLASSES["S-GROWTH"].state && f.hex === W.SCENT_CLASSES["S-GROWTH"].hex &&
      f.accent === W.scentUiAccent("S-GROWTH", W.SCENT_UI_ALPHA_MAX) &&
      g.includes('115: { fam: "M4-F5", feature: "F-GAME-139 board panel not busy", action: "A4", mat: "blockname:WOOD"') &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{3,6}\b|rgba?\(/i.test(pure.replace(/\/\/.*$/gm, ""));
    smNote = f ? `${f.scentClass} ${f.accent}` : "no frame";
  }
  pin("PIN-R115-2: the Sm leg wears the board's own material class: M4_ROWS[115]'s WOOD through the shipped block table, scentClassForBlock('WOOD') = S-GROWTH (state-marked refused; hex only from SCENT_CLASSES; the accent through scentUiAccent at the SCENT_UI_ALPHA_MAX cap; no colour literal in the block)", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const foldable = P.row115Foldable(BF.BOARD_GROUPS);
    const f = P.row115MarkFrame(2, foldable, P.row115Target(2, foldable)), full = P.row115MarkFrame(5, 5, 12);
    const cube = H.shapeRecipe("block", {});
    ta = foldable === 5 && BF.BOARD_GROUPS.length === 6 &&
      [0, 1, 2, 3, 4, 5].map((k) => P.row115Target(k, 5)).join() === "0,2,5,7,10,12" && P.row115Target(3, 0) === 0 && P.row115Target(9, 5) === 12 &&
      !!f && f.family === "ANGULAR" && H.m6FamilyOf("block") === "ANGULAR" && f.primitive === cube.primitive && f.verb === "FILL" &&
      f.target === 5 && f.twelfths === 5 && f.filledSegments === 5 && Math.abs(f.fill - 5 / 12) < 1e-9 && f.fillPct === 42 &&
      full.fillPct === 100 && P.row115MarkFrame(0, 5, 0).fillPct === 0;
    taNote = `foldable ${foldable}; 2 open -> ${f && f.twelfths}/12`;
  }
  pin("PIN-R115-3: the Ta leg is shapeRecipe('block') -> ANGULAR (cube), verb FILL through the credit resolver, keyed to the board's own quantity: of the BOARD_GROUPS that fold (5 of the shipped 6; G0 never folds) the share shown open, in twelfths (0..5 open -> 0,2,5,7,10,12), the square's fill rising from the floor", ta, taNote);

  const rt = block("// ROW115-RUNTIME-BEGIN", "// ROW115-RUNTIME-END");
  const an = g.slice(g.indexOf("function animate() {"));
  const anBody = an.slice(0, an.indexOf("\n}\n"));
  pin("PIN-R115-4: the legs are wired on the open board: animate() calls row115StepBoard(now) every frame; it runs only while #board is up (style.display 'block'), stages from empty at each opening, counts open groups from the bodies' computed display (BOARD_GROUPS, .bsec-body), steps row115Stage on the ROW115_STAGE_MS clock and paints the square in the board's own title (#board > h2) -- the accent border and a linear fill to fillPct; readable in play (boardMark115 hook)",
    !!rt && anBody.includes("row115StepBoard(now);") &&
      rt.includes('el.style.display === "block"') && rt.includes("row115Shown = 0;") &&
      rt.includes("for (const g of BOARD_GROUPS)") && rt.includes("getComputedStyle(body).display !== \"none\"") &&
      rt.includes("row115Stage(row115Shown, row115Target(open, foldable), row115Carry, dt)") && rt.includes("ROW115_STAGE_MS") &&
      rt.includes('document.querySelector("#board > h2")') && rt.includes("1.5px solid ${f.accent}") &&
      rt.includes("linear-gradient(to top, ${f.accent} 0% ${f.fillPct}%") &&
      g.includes("boardMark115: () => row115MarkLast || null"));

  pin("PIN-R115-G (GUARD): row 115's shipped legs stand as shipped -- toggleBoard still sounds sfx.uiSound open/close and m4Touch(115) and shows/hides #board, the fold glue still flips .on with uiSound('fold'), M4_ROWS[115] still names WOOD A4, BOARD_GROUPS is the shipped six, and world.js and boardfold.js carry no ROW115 code",
    g.includes('sfx.uiSound(show ? "open" : "close"); // Q3 (EE 2482): the board panel\'s open/close') &&
      g.includes("m4Touch(115, {}); // M4 (EE 2869): row 115") && g.includes('el.style.display = show ? "block" : "none";') &&
      g.includes('sfx.uiSound("fold", { open });') && g.includes('sec.classList.toggle("on", open);') &&
      g.includes('115: { fam: "M4-F5", feature: "F-GAME-139 board panel not busy", action: "A4", mat: "blockname:WOOD"') &&
      BF.BOARD_GROUPS.map((x) => x.key).join() === "state,scores,purse,carry,road,form" &&
      !/ROW115|row115/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")) &&
      !/ROW115|row115/.test(readFileSync(new URL("./boardfold.js", gameUrl), "utf8")));

  return { pins };
}
