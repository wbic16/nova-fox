// ROW72-SMTATI (EE 4765): PIN-R72-* — Variants trim to 2 anchors
// (row 72): the missing smell->color (Sm), taste->shape (Ta) and TIME
// (Ti) legs, keyed to the trim itself -- the registry cut down to
// exactly its two anchor pins, as the splash's #variants shows it.
// runRow72SmTaTi(gameUrl) reads one tree's game3.js (+ world.js,
// page3.html, variants-registry.json and regen-variants.py beside it)
// and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow72SmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const rd = (f) => { try { return readFileSync(new URL(`./${f}`, gameUrl), "utf8"); } catch (e) { return ""; } };
  const page = rd("page3.html"), regJson = rd("variants-registry.json"), regen = rd("regen-variants.py");
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf(`function ${name}(`); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j > i ? g.slice(i, j + 2) : ""; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }
  let ba2 = null;
  try { const src = funcBody("ba2PartClass"); ba2 = src ? new Function(src + "; return ba2PartClass;")() : null; } catch (e) { ba2 = null; }

  let P = null;
  const pure = block("// ROW72SMTATI-BEGIN", "// ROW72SMTATI-END");
  if (pure && H && ba2) {
    try {
      P = new Function("shapeRecipe", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "scentUiAccent", "ba2PartClass",
        pure + "\nreturn { ROW72_SMTATI, ROW72_ANCHORS, ROW72_STAGE_MS, row72Anchors, row72ScentClass, row72Bracket, row72Stage, row72Frame };")(
        H.shapeRecipe, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, W.scentUiAccent, ba2);
    } catch (err) { P = null; }
  }
  // the trim as the page emits it (page3.html's host script PINS) and as the registry records it
  let PINS = [], REG = null;
  try { const m = /var PINS = (\[.*?\]);\n/.exec(page); PINS = m ? JSON.parse(m[1]) : []; } catch (e) { PINS = []; }
  try { REG = JSON.parse(regJson); } catch (e) { REG = null; }
  const SHIP = (/const NF_SHIP_EE = "NF_SHIP_EE:(\d+)";/.exec(g) || [])[1];

  const bi = g.indexOf("// ROW72SMTATI-BEGIN");
  pin("PIN-R72-0: game3.js carries the ROW72SMTATI pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 72, legs Sm+Ta+Ti, the trim (NF_VARIANT_HOST.pins, LISTED_EES) and the #variants surface (#variants-trim72, animate) as the site; ROW72_ANCHORS is 2",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW72_SMTATI.row === 72 && P.ROW72_SMTATI.legs === "Sm+Ta+Ti" && P.ROW72_ANCHORS === 2 &&
      /NF_VARIANT_HOST\.pins/.test(P.ROW72_SMTATI.site) && /LISTED_EES/.test(P.ROW72_SMTATI.site) &&
      /#variants-trim72/.test(P.ROW72_SMTATI.site) && /animate\(\)/.test(P.ROW72_SMTATI.site));

  let sm = false, smNote = "";
  if (P && ba2) {
    const f = P.row72Frame(PINS, SHIP, 12);
    const ages = PINS.map((p) => Number(SHIP) - Number(p.ee));
    sm = !!f && PINS.length === 2 && ages.every((a) => ba2(a) === f.scentClass) && f.scentClass === "S-STONE" &&
      !W.SCENT_CLASSES["S-STONE"].state && f.hex === W.SCENT_CLASSES["S-STONE"].hex &&
      f.accent === W.scentUiAccent("S-STONE", W.SCENT_UI_ALPHA_MAX) &&
      P.row72ScentClass([{ ee: "4400" }, { ee: "1405" }], "4517") === null &&           // anchors in two strata: no class
      P.row72ScentClass([{ ee: "1659" }, { ee: "1405" }, { ee: "900" }], "4517") === null && // not the trim: no class
      !/0x[0-9a-f]{6}|#[0-9a-f]{3,6}\b|rgba?\(|"S-[A-Z]+"/i.test(pure.replace(/\/\/.*$/gm, ""));
    smNote = f ? `${f.scentClass} ${f.accent} (anchor ages ${ages.join(",")})` : "no frame";
  }
  pin("PIN-R72-1: the Sm leg wears the anchors' agreed stratum: each anchor's class from the shipped build-age route ba2PartClass(SHIP_EE - its EE), standing only when the two agree (else none) and only for exactly two pins -- S-STONE on the base (state-marked refused; hex only from SCENT_CLASSES; accent via scentUiAccent at the cap; no colour literal or class literal in the block)", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const f = P.row72Frame(PINS, SHIP, 12);
    ta = !!f && SHIP === "5114" && f.family === "ANGULAR" && H.m6FamilyOf("block") === "ANGULAR" && f.primitive === H.shapeRecipe("block", {}).primitive &&
      f.verb === "FILL" && f.gap === 254 && f.span === 3709 && f.twelfths === 1 && f.filledSegments === H.shapeRecipe("credit", { twelfths: 1 }).filledSegments &&
      f.cells.length === 12 && f.cells.filter((c) => c.filled).length === 1 && f.cells[0].filled && !f.cells[11].filled &&
      P.row72Bracket([{ ee: "3000" }, { ee: "1405" }], "4517") === 7 && P.row72Bracket([{ ee: "4516" }, { ee: "1" }], "4517") === 12 &&
      P.row72Bracket([{ ee: "1405" }], "4517") === 0 && P.row72Frame([], "4517", 12) === null;
    taNote = f ? `gap ${f.gap} of span ${f.span} -> ${f.twelfths}/12` : "no frame";
  }
  pin("PIN-R72-2: the Ta leg is shapeRecipe('block') -> ANGULAR (cube), verb FILL through the credit resolver, keyed to the trim's own bracket: the gap between the two anchor EEs in twelfths of the span from the oldest anchor to SHIP_EE, rounded up (254 of 3709 -> 1/12 on the base), filled at the track's left; anything but two anchors draws nothing", ta, taNote);

  let ti = false, tiNote = "";
  if (P) {
    const T = P.ROW72_STAGE_MS;
    let s = { shown: 0, carryMs: 0 }, ticks = 0;
    const seenAt = [];
    while (s.shown < 12 && ticks < 40) { s = P.row72Stage(s.shown, s.carryMs, T); ticks++; const f = P.row72Frame(PINS, SHIP, s.shown); seenAt.push(f ? f.cells.filter((c) => c.seen).length : -1); }
    const f1 = P.row72Frame(PINS, SHIP, 1), f11 = P.row72Frame(PINS, SHIP, 11), f12 = P.row72Frame(PINS, SHIP, 12);
    const hold = P.row72Stage(12, 0, 9 * T), part = P.row72Stage(3, 0, T / 2), part2 = P.row72Stage(part.shown, part.carryMs, T / 2);
    ti = T === 150 && ticks === 12 && seenAt.join() === "1,2,3,4,5,6,7,8,9,10,11,12" &&
      f1.cells[11].seen && !f1.cells[0].seen && !f11.cells[0].seen && f12.cells[0].seen && f12.cells[0].filled &&
      hold.shown === 12 && hold.moved === 0 && hold.carryMs === 0 && part.shown === 3 && part2.shown === 4;
    tiNote = `0->12 cells in ${ticks} ticks of ${T} ms, bracket seen last`;
  }
  pin("PIN-R72-3: the Ti leg is the track's own stage clock ROW72_STAGE_MS (150 ms): one cell per tick revealed from today (right) back to the oldest anchor (left), the anchored bracket arriving last, holding at 12 without banking time, part-ticks carried", ti, tiNote);

  const rt = block("// ROW72-RUNTIME-BEGIN", "// ROW72-RUNTIME-END");
  const an = funcBody("animate");
  pin("PIN-R72-4: the legs are wired on the #variants surface: the track #variants-trim72 is appended to #variants (twelve cells, accent border, accent fill on the bracket, hidden until revealed); animate() calls row72StepTrim(now), which runs only while #variants is in view (offsetParent), restages from empty when it returns, and reads window.NF_VARIANT_HOST.pins and SHIP_EE -- never #variant-pick (Row 67's subject); readable in play (variantsTrim72 hook)",
    !!rt && rt.includes('mk.id = "variants-trim72"') && rt.includes("box.appendChild(mk)") && rt.includes("for (let i = 0; i < 12; i++)") &&
      rt.includes("c.style.border = `1px solid ${f.accent}`") && rt.includes('c.style.background = cell.filled ? f.accent : "transparent"') &&
      rt.includes('c.style.visibility = cell.seen ? "visible" : "hidden"') && rt.includes("box.offsetParent === null") &&
      rt.includes("row72Stage(row72Shown, row72Carry, dt)") && rt.includes("window.NF_VARIANT_HOST") && !/variant-pick/.test(rt.replace(/\/\/.*$/gm, "")) &&
      an.includes("row72StepTrim(now);") && g.includes("variantsTrim72: () => row72TrimLast || null"));

  pin("PIN-R72-G (GUARD): row 72's shipped trim stands as shipped -- regen-variants.py still lists LISTED_EES = [\"1405\", \"1659\"], variants-registry.json still holds exactly the pins 1659 and 1405, page3.html's embedded PINS still carries those two in that order with the #variants select, #variant-delta and #variant-go, the shared #variant-go press still sounds uiSound('press', {era}) and m4bTouch(67) for rows [67, 70, 72], and page3.html and world.js carry no ROW72 code",
    regen.includes('LISTED_EES = ["1405", "1659"]') && !!REG && Array.isArray(REG.pins) && REG.pins.map((p) => p.ee).join() === "1659,1405" &&
      PINS.map((p) => p.ee).join() === "1659,1405" && page.includes('id="variants"') && page.includes('<select id="variant-pick"') &&
      page.includes('<div id="variant-delta"></div>') && page.includes('id="variant-go"') &&
      g.includes('sfx.uiSound("press", isFinite(era) && era > 0 ? { era } : {});') && g.includes("m4bTouch(67, {}); // M4b (EE 2876)") &&
      g.includes('rows: [67, 70, 72]') && !/ROW72|row72/.test(page) && !/ROW72|row72/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")));

  return { pins };
}
