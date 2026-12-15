// ROW67-SMTATI (EE 4762): PIN-R67-* — Historic variants (menu, first
// form) (row 67): the missing smell->color (Sm), taste->shape (Ta)
// and TIME (Ti) legs, keyed to choosing an earlier Nova Fox in the
// splash's #variants surface.
// runRow67SmTaTi(gameUrl) reads one tree's game3.js (+ world.js and
// page3.html beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow67SmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  let page = "";
  try { page = readFileSync(new URL("./page3.html", gameUrl), "utf8"); } catch (e) { page = ""; }
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf(`function ${name}(`); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j > i ? g.slice(i, j) : ""; };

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
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { materialForBlockName };")();
  } catch (err) { IMP = null; }

  let P = null;
  const pure = block("// ROW67SMTATI-BEGIN", "// ROW67SMTATI-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "scentUiAccent", "materialForBlockName",
        pure + "\nreturn { ROW67_SMTATI, ROW67_GROUND_BLOCK, ROW67_STAGE_MS, row67ScentClass, row67Depth, row67Stage, row67Frame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, W.scentUiAccent, IMP.materialForBlockName);
    } catch (err) { P = null; }
  }
  // the menu's own pins, read from page3.html's host script (the releases the select offers)
  let PINS = [];
  try { const m = /var PINS = (\[.*?\]);\n/.exec(page); PINS = m ? JSON.parse(m[1]) : []; } catch (e) { PINS = []; }
  const SHIP = (/const NF_SHIP_EE = "NF_SHIP_EE:(\d+)";/.exec(g) || [])[1];
  const OLDEST = PINS.length ? Math.min(...PINS.map((p) => Number(p.ee))) : null;

  const bi = g.indexOf("// ROW67SMTATI-BEGIN");
  pin("PIN-R67-0: game3.js carries the ROW67SMTATI pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 67, legs Sm+Ta+Ti, and the splash's #variants surface (#variant-pick, #variant-delta, animate) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW67_SMTATI.row === 67 && P.ROW67_SMTATI.legs === "Sm+Ta+Ti" &&
      /#variants/.test(P.ROW67_SMTATI.site) && /#variant-pick/.test(P.ROW67_SMTATI.site) && /#variant-delta/.test(P.ROW67_SMTATI.site) && /animate\(\)/.test(P.ROW67_SMTATI.site));

  let sm = false, smNote = "";
  if (P && IMP) {
    const f = PINS.length ? P.row67Frame(PINS[0].ee, SHIP, OLDEST, 3) : null;
    sm = !!f && P.ROW67_GROUND_BLOCK === "DIRT" && IMP.materialForBlockName("DIRT") === IMP.materialForBlockName("") && IMP.materialForBlockName("") === "M6" &&
      P.row67ScentClass() === W.scentClassForBlock("DIRT") && f.scentClass === "S-EARTH" && !W.SCENT_CLASSES["S-EARTH"].state &&
      f.hex === W.SCENT_CLASSES["S-EARTH"].hex && f.accent === W.scentUiAccent("S-EARTH", W.SCENT_UI_ALPHA_MAX) &&
      g.includes('67: { fam: "M4B-F6", feature: "Historic variants (67/70/72)", action: "A4", mat: "ground"') &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{3,6}\b|rgba?\(/i.test(pure.replace(/\/\/.*$/gm, ""));
    smNote = f ? `${f.scentClass} ${f.accent}` : "no frame";
  }
  pin("PIN-R67-1: the Sm leg wears the row's own ground: M4B_ASSIGN[67]'s mat 'ground' resolves M6 earth, DIRT is the block whose Q2 material is that same M6, and scentClassForBlock('DIRT') = S-EARTH (guarded: no class unless DIRT's material equals the row's ground; state-marked refused; hex only from SCENT_CLASSES; accent via scentUiAccent at the cap; no colour literal in the block)", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const depths = PINS.map((p) => P.row67Depth(p.ee, SHIP, OLDEST));
    const fOld = P.row67Frame(String(OLDEST), SHIP, OLDEST, 12);
    ta = PINS.length >= 2 && SHIP === "4517" && depths.every((d) => d >= 1 && d <= 12) && P.row67Depth(OLDEST, SHIP, OLDEST) === 12 &&
      P.row67Depth("1659", "4517", "1405") === 11 && P.row67Depth("4500", "4517", "1405") === 1 &&
      P.row67Depth("", SHIP, OLDEST) === 0 && P.row67Depth(SHIP, SHIP, OLDEST) === 0 && P.row67Frame("", SHIP, OLDEST, 5) === null &&
      !!fOld && fOld.family === "ANGULAR" && H.m6FamilyOf("block") === "ANGULAR" && fOld.primitive === H.shapeRecipe("block", {}).primitive &&
      fOld.verb === "FILL" && fOld.depth === 12 && fOld.twelfths === 12 && fOld.fillPct === 100 &&
      P.row67Frame("1659", "4517", "1405", 20).twelfths === 11 && Math.abs(P.row67Frame("1659", "4517", "1405", 6).fill - 0.5) < 1e-9;
    taNote = `pins ${PINS.map((p) => p.ee).join(",")} -> depths ${depths.join(",")}`;
  }
  pin("PIN-R67-2: the Ta leg is shapeRecipe('block') -> ANGULAR (cube), verb FILL through the credit resolver, keyed to the chosen release's era depth: (SHIP_EE - its EE) in twelfths of the menu's own span (SHIP_EE - the oldest pinned EE), at least 1 (EE 1659 -> 11/12, EE 1405 -> 12/12 on the 4517 base); today's Nova Fox is depth 0, no mark; the fill never passes the depth", ta, taNote);

  let ti = false, tiNote = "";
  if (P) {
    const T = P.ROW67_STAGE_MS;
    let s = { shown: 0, carryMs: 0 }, ticks = 0, trail = [];
    while (s.shown !== 11 && ticks < 40) { s = P.row67Stage(s.shown, 11, s.carryMs, T); ticks++; trail.push(s.shown); }
    const hold = P.row67Stage(11, 11, 0, 9 * T), part = P.row67Stage(4, 11, 0, T / 2), part2 = P.row67Stage(part.shown, 11, part.carryMs, T / 2);
    ti = T === 120 && ticks === 11 && trail.join() === "1,2,3,4,5,6,7,8,9,10,11" && hold.shown === 11 && hold.moved === 0 && hold.carryMs === 0 &&
      part.shown === 4 && part2.shown === 5;
    tiNote = `0->11 in ${ticks} ticks of ${T} ms`;
  }
  pin("PIN-R67-3: the Ti leg is the mark's own stage clock ROW67_STAGE_MS (120 ms): one twelfth per tick toward the chosen depth (EE 1659's 11/12 in 11 ticks), holding there without banking time, part-ticks carried", ti, tiNote);

  const rt = block("// ROW67-RUNTIME-BEGIN", "// ROW67-RUNTIME-END");
  const an = funcBody("animate");
  pin("PIN-R67-4: the legs are wired on the variants surface: game3's own change listener on #variant-pick calls row67Choose (resetting the staging); the mark is inserted right after #variant-delta and paints the accent border and a bottom-up fill to fillPct; animate() calls row67StepVariants(now), which runs only while #variants is in view (offsetParent) and stages with row67Stage toward row67Depth from window.NF_VARIANT_HOST.pins and SHIP_EE; readable in play (variantMark67 hook)",
    !!rt && rt.includes('r67Pick.addEventListener("change", () => row67Choose(r67Pick.value));') &&
      rt.includes("row67Shown = 0; row67Carry = 0;") && rt.includes("delta.parentNode.insertBefore(mk, delta.nextSibling)") &&
      rt.includes("1.5px solid ${f.accent}") && rt.includes("linear-gradient(to top, ${f.accent} 0% ${f.fillPct}%") &&
      rt.includes("box.offsetParent === null") && rt.includes("row67Stage(row67Shown, row67Depth(row67Choice, SHIP_EE, oldest), row67Carry, dt)") &&
      rt.includes("window.NF_VARIANT_HOST") && an.includes("row67StepVariants(now);") &&
      g.includes("variantMark67: () => row67VariantLast || null"));

  pin("PIN-R67-G (GUARD): row 67's shipped legs stand as shipped -- page3.html still carries the #variants select, #variant-delta and #variant-go with the NF-VARIANT-HOST script's own sync(), the Q3 #variant-go listener still sounds uiSound('press', {era}) and m4bTouch(67) (So/To, shared with 70/72), M4B_ASSIGN[67] still names A4 on ground for rows 67/70/72, page3.html carries no ROW67 code, and world.js carries none",
    page.includes('<select id="variant-pick" aria-label="Play an earlier Nova Fox"></select>') && page.includes('<div id="variant-delta"></div>') &&
      page.includes('id="variant-go"') && page.includes("if (delta) delta.textContent = pin ? pin.delta : \"\";") &&
      g.includes('sfx.uiSound("press", isFinite(era) && era > 0 ? { era } : {});') && g.includes("m4bTouch(67, {}); // M4b (EE 2876)") &&
      g.includes('67: { fam: "M4B-F6", feature: "Historic variants (67/70/72)", action: "A4", mat: "ground", force: 0.4, rows: [67, 70, 72]') &&
      !/ROW67|row67/.test(page) && !/ROW67|row67/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")));

  return { pins };
}
