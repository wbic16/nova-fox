// ROW99-SOTOSMTA (EE 4749): PIN-R99-* — F-GAME-129 the text density
// cut (row 99): the missing sound (So), touch->sound (To),
// smell->color (Sm) and taste->shape (Ta) legs, keyed to a page of
// Joy's guide turning under the cut (#guide-btn's P3 branch).
// runRow99SoToSmTa(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-5)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow99SoToSmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }
  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { IMPACT_MATERIALS, IMPACT_ACTIONS, materialForKind, materialForBlockName };")();
  } catch (err) { IMP = null; }
  let GP = null;
  try {
    const i = g.indexOf("function guidePagesFor(lines) {");
    const j = g.indexOf("function guideStepPages(step) {");
    if (i >= 0 && j > i) GP = new Function(g.slice(i, j) + "; return guidePagesFor;")();
  } catch (err) { GP = null; }

  let P = null;
  const pure = block("// ROW99SOTOSMTA-BEGIN", "// ROW99SOTOSMTA-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "scentUiAccent", "IMPACT_MATERIALS", "IMPACT_ACTIONS", "materialForBlockName",
        pure + "\nreturn { ROW99_SOTOSMTA, ROW99_TOUCH, ROW99_SCENT_CLASS, ROW99_RIFFLE_GAP_S, ROW99_FLARE_MS, row99ScentClass, row99Twelfths, row99WordsHeld, row99PageFrame, playRow99Riffle, playRow99Touch };")(
        H.shapeRecipe, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, W.scentUiAccent, IMP.IMPACT_MATERIALS, IMP.IMPACT_ACTIONS, IMP.materialForBlockName);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW99SOTOSMTA-BEGIN");
  pin("PIN-R99-0: game3.js carries the ROW99SOTOSMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 99, legs So+To+Sm+Ta, and #guide-btn's F-GAME-129 P3 page-turn branch (state.guidePage, guideStepPages, renderGuide) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW99_SOTOSMTA.row === 99 && P.ROW99_SOTOSMTA.legs === "So+To+Sm+Ta" &&
      /#guide-btn/.test(P.ROW99_SOTOSMTA.site) && /P3/.test(P.ROW99_SOTOSMTA.site) && /guideStepPages/.test(P.ROW99_SOTOSMTA.site) && /renderGuide/.test(P.ROW99_SOTOSMTA.site));

  // the cut: real guide prose paged by the shipped guidePagesFor; the frame reads it
  let cut = false, cutNote = "";
  if (P && GP) {
    const para = "One two three four five six seven eight nine ten. Eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty. Twenty-one twenty-two twenty-three twenty-four twenty-five twenty-six twenty-seven twenty-eight. Twenty-nine thirty thirty-one thirty-two thirty-three thirty-four thirty-five thirty-six thirty-seven thirty-eight thirty-nine forty.";
    const pages = GP([para]);
    const f0 = P.row99PageFrame(pages, 0), f1 = P.row99PageFrame(pages, 1);
    const held0 = pages.slice(1).join(" ").split(/\s+/).filter(Boolean).length;
    cut = pages.length === 2 && !!f0 && !!f1 && f0.pages === 2 && f0.page === 0 && f1.page === 1 &&
      f0.wordsHeld === held0 && held0 > 0 && f1.wordsHeld === 0 &&
      P.row99PageFrame(GP(["A short line that fits on one page."]), 0) === null && P.row99PageFrame(null, 0) === null &&
      P.row99PageFrame(pages, 9).page === 1 && P.row99Twelfths(0, 3) === 4 && P.row99Twelfths(1, 3) === 8 && P.row99Twelfths(2, 3) === 12 &&
      P.row99Twelfths(0, 30) === 1 && P.row99WordsHeld(["a b", "c d e"], 0) === 3;
    cutNote = `${pages.length} pages; held at page 1: ${f0 && f0.wordsHeld} words`;
  }
  pin("PIN-R99-1: the frame is read off the cut itself: a 40-word paragraph paged by the shipped guidePagesFor yields 2 pages; page 1 holds back the remainder's words, the last page holds none; a step that fits one page (no cut) has no frame and turns nothing; an out-of-range page clamps; twelfths are the pages shown (1/3 -> 4, 2/3 -> 8, 3/3 -> 12; never below 1)", cut, cutNote);

  let so = false, soNote = "";
  if (P && IMP) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, noise: (o) => calls.push(o) };
    const pages = ["a", "b", "c"];
    const fa = P.row99PageFrame(pages, 1), fz = P.row99PageFrame(pages, 2);
    P.playRow99Riffle(kit, fa); P.playRow99Riffle(kit, fz);
    const m = IMP.IMPACT_MATERIALS[IMP.materialForBlockName("WOOD")];
    so = calls.length === 4 && calls.every((c) => c.type === "bandpass") &&
      calls[0].freq === m.baseFreq * 2 && Math.abs(calls[1].freq - m.baseFreq * 2 * (1 + 8 / 12)) < 1e-9 &&
      Math.abs(calls[3].freq - m.baseFreq * 4) < 1e-9 && calls[3].freq > calls[1].freq &&
      !calls[0].delay && calls[1].delay === P.ROW99_RIFFLE_GAP_S &&
      Math.abs(calls[0].decay - IMP.IMPACT_ACTIONS.A7.decay * 1.5) < 1e-9 &&
      kit.stats.pageTurns99 === 2 && P.playRow99Riffle(null, fa) === null && P.playRow99Riffle(kit, null) === null &&
      !/uiSound\(|"press"|signatureVoice|narration\./.test(pure.replace(/\/\/.*$/gm, ""));
    soNote = `riffle ${calls.map((c) => Math.round(c.freq)).join("/")} Hz`;
  }
  pin("PIN-R99-2: the So leg is the page itself turning: a two-slice paper riffle through the shipped kit.noise (bandpass at the page material's baseFreq x 2, the second slice 45 ms later at x (1 + twelfths/12) -- a later page turns brighter), counted in sfx.stats.pageTurns99; not the Q3 press re-labelled, not a voice", so, soNote);

  let to = false, toNote = "";
  if (P && IMP) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
    P.playRow99Touch(kit, P.row99PageFrame(["a", "b"], 1));
    const mutedKit = { ctx: {}, muted: true, stats: {}, impactSound: () => ({ ok: 1 }) };
    P.playRow99Touch(mutedKit, P.row99PageFrame(["a", "b"], 1));
    to = calls.length === 1 && calls[0][0] === IMP.materialForBlockName("WOOD") && calls[0][0] === "M2" &&
      calls[0][1] === "A7" && calls[0][2] === 0.3 && kit.stats.r99PageTouches === 1 && !mutedKit.stats.r99PageTouches &&
      P.ROW99_TOUCH.row === 99 && P.playRow99Touch(kit, null) === null &&
      g.includes('99: { fam: "M4-F5", feature: "F-GAME-129 text density cut", seam: null, why: "no scroll/tap event on a text surface" }');
    toNote = `calls ${JSON.stringify(calls)}`;
  }
  pin("PIN-R99-3: the To leg is the row's own record ROW99_TOUCH (M4_ROWS[99] stays seam:null): A7 (the lift-and-lay of a turned leaf) on the page's paper, materialForBlockName(\"WOOD\") = M2, force 0.3, through sfx.impactSound, counted in sfx.stats.r99PageTouches (not while muted)", to, toNote);

  let smta = false, smNote = "";
  if (P && H) {
    const f = P.row99PageFrame(["a", "b", "c"], 1), fl = P.row99PageFrame(["a", "b", "c"], 2);
    const ring = H.shapeRecipe("joy", {});
    smta = !!f && !!fl && f.scentClass === "S-GLIMMER" && P.row99ScentClass() === "S-GLIMMER" && !W.SCENT_CLASSES["S-GLIMMER"].state &&
      f.hex === W.SCENT_CLASSES["S-GLIMMER"].hex && f.accent === W.scentUiAccent("S-GLIMMER", W.SCENT_UI_ALPHA_MAX) &&
      f.family === "ROUND" && H.m6FamilyOf("joy") === "ROUND" && f.primitive === ring.primitive && f.appendages.join() === ring.appendages.join() &&
      f.verb === "FILL" && f.twelfths === 8 && f.sweepDeg === 240 && f.filledSegments === 8 && Math.abs(f.fill - 8 / 12) < 1e-9 &&
      fl.twelfths === 12 && fl.sweepDeg === 360 &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{3,6}\b|rgba?\(/i.test(pure.replace(/\/\/.*$/gm, ""));
    smNote = f ? `${f.scentClass} ${f.accent} ${f.family}/${f.verb} ${f.twelfths}/12` : "no frame";
  }
  pin("PIN-R99-4: the Sm + Ta legs: the page mark wears S-GLIMMER (Joy, small bright magic; state-marked refused; hex only from SCENT_CLASSES, the accent through scentUiAccent at the SCENT_UI_ALPHA_MAX cap; no colour literal in the block); the shape is shapeRecipe('joy') -> ROUND (octahedron-torus, its ring), verb FILL through the credit resolver: page 2 of 3 -> 8/12, a 240-degree sweep; the last page fills it", smta, smNote);

  const rt = block("// ROW99-RUNTIME-BEGIN", "// ROW99-RUNTIME-END");
  const rg = g.slice(g.indexOf("function renderGuide() {"));
  const rgEnd = rg.indexOf("\n}\n");
  const rgBody = rgEnd > 0 ? rg.slice(0, rgEnd) : "";
  const click = g.slice(g.indexOf('$("guide-btn").addEventListener("click", () => {'));
  const turnAt = click.indexOf("state.guidePage = (state.guidePage || 0) + 1;");
  const turnBranch = turnAt > 0 ? click.slice(turnAt, click.indexOf("return;", turnAt)) : "";
  pin("PIN-R99-5: the legs are wired on the cut's own surface: renderGuide draws the page mark (row99DrawMark(pages, page, btn)) beside the advance; #guide-btn's P3 page-turn branch calls row99PageTurn(step) after renderGuide shows the new page and before it returns (never on the step advance); the runtime plays the riffle and the touch, paints the mark's border and conic fill in the frame's accent at its sweep, flares it over ROW99_FLARE_MS; readable in play (pageTurn99 hook)",
    !!rt && rgBody.includes("row99DrawMark(pages, page, btn);") &&
      /renderGuide\(\);\s*\n\s*row99PageTurn\(step\);/.test(turnBranch) &&
      click.slice(0, click.indexOf("if (step && step.button) guideAdvance();")).split("row99PageTurn(").length === 2 &&
      rt.includes("playRow99Riffle(kit, f)") && rt.includes("playRow99Touch(kit, f)") &&
      rt.includes("conic-gradient(${f.accent} 0deg ${f.sweepDeg}deg") && rt.includes("1.5px solid ${f.accent}") &&
      rt.includes("ROW99_FLARE_MS") && rt.includes("btn.parentNode.insertBefore(mk, btn)") &&
      g.includes("pageTurn99: () => row99PageLast || null"));

  pin("PIN-R99-G (GUARD): row 99's shipped legs stand as shipped -- guidePagesFor still pages at 30 words, renderGuide still shows one page with the rest behind \"And then?\", the P3 branch still turns pages before the step advances, banterSay still defers behind a standing toast (proseBanterDeferred), M4_ROWS[99] stays seam:null, the Q3 press still rides guide-btn, and world.js carries no ROW99 code",
    g.includes("if (words.length <= 30) { pages.push(para); continue; }") &&
      g.includes("$(\"guide-lines\").innerHTML = `<p>${pages[page]}</p>`;") && g.includes('btn.textContent = "And then?";') &&
      g.includes("if (step && (state.guidePage || 0) < guideStepPages(step).length - 1) {") &&
      g.includes("if (proseBanterDeferred(nowIn, toast._visibleUntil || 0)) {") &&
      g.includes('99: { fam: "M4-F5", feature: "F-GAME-129 text density cut", seam: null') &&
      /"btn-speedrun", "guide-btn",/.test(g) &&
      !/ROW99|row99/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")));

  return { pins };
}
