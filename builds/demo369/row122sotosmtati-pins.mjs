// ROW122-SOTOSMTATI (EE 4752): PIN-R122-* — Graphics #7 the visual
// bar (row 122): the missing sound (So), touch->sound (To),
// smell->color (Sm), taste->shape (Ta) and TIME (Ti) legs on the
// Esc menu's visual-bar lines (#visualbar-lines), never faking a
// verdict (the record stays honest-empty).
// runRow122SoToSmTaTi(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-6)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow122SoToSmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const fnSrc = (head) => { const i = g.indexOf(head); if (i < 0) return null; const j = g.indexOf("\n}\n", i); return j > i ? g.slice(i, j + 3) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }
  // Q6's bar names and verdict reader, extracted verbatim from this tree's Q6 block.
  try {
    const a = g.indexOf("const Q6_BAR_NAMES"), b = g.indexOf("// BA-1 (EE 2972): the proving report", a);
    if (H && a >= 0 && b > a) { const Q = new Function(g.slice(a, b) + "; return { Q6_BAR_NAMES, Q6_BAR_LABELS, q6BarVerdict };")(); H.Q6_BAR_NAMES = Q.Q6_BAR_NAMES; H.q6BarVerdict = Q.q6BarVerdict; }
  } catch (err) { /* left undefined: P stays null */ }
  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { materialForBlockName };")();
  } catch (err) { IMP = null; }
  let BA = null;
  try { const s = fnSrc("function ba2PartClass(age) {"); if (s) BA = new Function(s + "; return { ba2PartClass };")(); } catch (err) { BA = null; }

  let P = null;
  const pure = block("// ROW122SOTOSMTATI-BEGIN", "// ROW122SOTOSMTATI-END");
  if (pure && H && H.Q6_BAR_NAMES && IMP && BA) {
    try {
      P = new Function("shapeRecipe", "Q6_BAR_NAMES", "q6BarVerdict", "ba2PartClass", "SCENT_CLASSES", "SCENT_BLOCK_CLASS", "materialForBlockName", "epochEE", "WHISTLE_SEMITONES", "WHISTLE_BASE_HZ",
        pure + "\nreturn { ROW122_SOTOSMTATI, ROW122_TOUCH, ROW122_WALK_MS, ROW122_HOLD_MS, row122BarFrame, row122WalkStep, playRow122 };")(
        H.shapeRecipe, H.Q6_BAR_NAMES, H.q6BarVerdict, BA.ba2PartClass, W.SCENT_CLASSES, W.SCENT_BLOCK_CLASS, IMP.materialForBlockName, W.epochEE, W.WHISTLE_SEMITONES, W.WHISTLE_BASE_HZ);
    } catch (err) { P = null; }
  }
  const msAt = (ee) => ((ee - 1) * W.EE_SECONDS + W.EE_EPOCH_UNIX + 5) * 1000;

  const bi = g.indexOf("// ROW122SOTOSMTATI-BEGIN");
  pin("PIN-R122-0: game3.js carries the ROW122SOTOSMTATI pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 122, legs So+To+Sm+Ta+Ti, and #visualbar-lines / q6RenderVisualBar / the #menu-visualbar press / animate() as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW122_SOTOSMTATI.row === 122 && P.ROW122_SOTOSMTATI.legs === "So+To+Sm+Ta+Ti" &&
      /#visualbar-lines/.test(P.ROW122_SOTOSMTATI.site) && /q6RenderVisualBar/.test(P.ROW122_SOTOSMTATI.site) && /#menu-visualbar/.test(P.ROW122_SOTOSMTATI.site) && /animate\(\)/.test(P.ROW122_SOTOSMTATI.site));

  let ta = false, taNote = "";
  if (P && H) {
    const f0 = P.row122BarFrame(null, msAt(4600), 4517);
    const f3 = P.row122BarFrame({ surfaces: { light: "current", sky: "aged", ground: { verdict: "current" }, frames: "pending" } }, msAt(4600), 4517);
    const all = {}; for (const k of H.Q6_BAR_NAMES) all[k] = "current";
    const f6 = P.row122BarFrame({ surfaces: all }, msAt(4600), 4517);
    ta = !!f0 && !!f3 && !!f6 && f0.surfaces === 6 && H.Q6_BAR_NAMES.length === 6 &&
      f0.judged === 0 && f0.twelfths === 0 && f3.judged === 3 && f3.twelfths === 6 && f6.judged === 6 && f6.twelfths === 12 &&
      f3.judgedBy.join(",") === "true,false,true,true,false,false" &&
      f0.family === "ANGULAR" && H.m6FamilyOf("credit") === "ANGULAR" && f0.primitive === "shield-hex" && f0.verb === "FILL" &&
      P.row122BarFrame(null, NaN, 4517) === null && !/q6VisualBarRecord\s*=|function q6VisualBarRecord/.test(pure);
    taNote = `judged 0/3/6 -> tw ${f0 && f0.twelfths}/${f3 && f3.twelfths}/${f6 && f6.twelfths}`;
  }
  pin("PIN-R122-1: the Ta frame is the bar's own measure, never a faked verdict: judged surfaces (q6BarVerdict current/aged) of the six it enumerates (Q6_BAR_NAMES) in twelfths — 0 for the honest-empty record, 6 for three judged, 12 for all — through the M6 measuring class shapeRecipe('credit', {twelfths}) -> ANGULAR shield-hex FILL; the block defines no record of its own", ta, taNote);

  let sm = false, smNote = "";
  if (P && BA) {
    const fa = P.row122BarFrame(null, msAt(4517), 4517), fb = P.row122BarFrame(null, msAt(4750), 4517), fc = P.row122BarFrame(null, msAt(5600), 4517);
    sm = fa.scentClass === "S-COLD" && fb.scentClass === "S-GROWTH" && fc.scentClass === "S-STONE" &&
      [fa, fb, fc].every((f) => f.scentClass === BA.ba2PartClass(f.age) && f.hex === W.SCENT_CLASSES[f.scentClass].hex) &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{6}/i.test(pure);
    smNote = `age 0 ${fa.scentClass}, 233 ${fb.scentClass}, 1083 ${fc.scentClass}`;
  }
  pin("PIN-R122-2: the Sm class is the build the bar names, through the shipped build-age route ba2PartClass(epochEE - SHIP_EE) (the same route Row 14 / Row 117 use: age 0 S-COLD, 233 S-GROWTH, 1083 S-STONE); hex only from SCENT_CLASSES; no hex literal", sm, smNote);

  let ti = false, tiNote = "";
  if (P) {
    const T = P.ROW122_WALK_MS, Hd = P.ROW122_HOLD_MS, W1 = P.row122WalkStep;
    const steps = []; for (let k = 0; k < 12; k++) steps.push(W1(k * T / 12 + 1, 6));
    ti = T === 3000 && Hd === 1000 &&
      steps.every((s, k) => s.twelfths === k + 1 && !s.holding) && steps.map((s) => s.surface).join(",") === "0,0,1,1,2,2,3,3,4,4,5,5" &&
      W1(T + 10, 6).holding === true && W1(T + Hd + 1, 6).twelfths === 1 && W1(-1, 6) === null && W1(10, 0) === null;
    tiNote = `surfaces ${steps.map((s) => s.surface).join(",")}`;
  }
  pin("PIN-R122-3: the Ti leg is the bar walked while it is open: row122WalkStep steps a reading mark in twelfths of ROW122_WALK_MS (12 x 250 ms) across the six surfaces (two twelfths each: 0,0,1,1,…,5,5), holds ROW122_HOLD_MS, then walks again; garbage resolves null", ti, tiNote);

  let so = false, soNote = "";
  if (P && IMP) {
    const tones = [], hits = [];
    const kit = { ctx: {}, muted: false, stats: {}, tone: (hz, o) => tones.push([hz, o]), impactSound: (...a) => { hits.push(a); return { ok: 1 }; } };
    const f0 = P.row122BarFrame(null, msAt(4750), 4517);
    const f3 = P.row122BarFrame({ surfaces: { light: "current", sky: "aged", ground: "current" } }, msAt(4750), 4517);
    P.playRow122(kit, f0); const t0 = tones.slice(); P.playRow122(kit, f3);
    so = t0.length === 6 && t0.every((t) => t[1].peak === 0.025) && t0[0][0] === W.WHISTLE_BASE_HZ / 2 && t0[5][0] > t0[4][0] && t0[5][1].delay > t0[4][1].delay &&
      tones[6][1].peak === 0.05 && tones[7][1].peak === 0.025 &&
      hits.length === 2 && hits[0][0] === IMP.materialForBlockName(f0.block) && f0.block === "GRASS" && hits[0][1] === "A4" &&
      Math.abs(hits[0][2] - 0.25) < 1e-9 && Math.abs(hits[1][2] - 0.45) < 1e-9 &&
      kit.stats.barReads122 === 2 && kit.stats.r122BarTouches === 2 && P.playRow122(null, f0) === null && P.ROW122_TOUCH.row === 122 &&
      !/uiSound|menuOpen|m5Seam|playBeat/.test(pure.replace(/\/\/.*$/gm, ""));
    soNote = `notes ${t0.length}, touch ${JSON.stringify(hits.map((h) => h.slice(0, 3)))}`;
  }
  pin("PIN-R122-4: the So + To legs are the bar's own: playRow122 strikes one note per enumerated surface (six) on the realm WHISTLE table from WHISTLE_BASE_HZ/2 through kit.tone — a judged surface at 0.05, an unjudged one at 0.025 — counted in sfx.stats.barReads122; and the row's own record ROW122_TOUCH (A4, 0.25 + 0.4 x judged/6; M4_ROWS[122] / M4B_ASSIGN[122] stay seam:null) on the first GROK-1B block wearing the class (S-GROWTH -> GRASS), counted in sfx.stats.r122BarTouches; not the menu's uiSound", so, soNote);

  const rt = block("// ROW122-RUNTIME-BEGIN", "// ROW122-RUNTIME-END");
  pin("PIN-R122-5: the draw is on the bar's own lines: row122RenderBar reads row122BarFrame(q6VisualBarRecord(), …) — the honest record — sets each .q6line's left rule to the class accent and inserts a six-segment bar (judged segments filled) at the head of #visualbar-lines; it runs after q6RenderVisualBar on the menu open and on the #menu-visualbar press",
    !!rt && rt.includes("row122BarFrame(q6VisualBarRecord(), Date.now(), Number(SHIP_EE))") && rt.includes('$("visualbar-lines")') &&
      rt.includes('el.querySelectorAll(".q6line")') && rt.includes("scentUiAccent(f.scentClass)") && rt.includes("el.insertBefore(g, el.firstChild)") &&
      rt.includes("f.judgedBy[i]") &&
      g.includes('openPanel("menu"); q6RenderVisualBar(); if (typeof row122RenderBar === "function") row122RenderBar(); q6RenderReport();'));

  const an = block("function animate() {", "humTick(now);");
  pin("PIN-R122-6: the sound and the walk are wired where the player meets the bar: the #menu-visualbar press calls row122BarPress with whether it opened the lines (sound only on opening); animate() steps row122StepBar(now), which walks only while #menu and #visualbar-lines both stand open, marks the walked line and segment, and touches the DOM only when the twelfth changes; readable in play (barShape122 hook)",
    !!rt && !!an && an.includes("row122StepBar(now)") &&
      g.includes('if (el) el.style.display = el.style.display === "block" ? "none" : "block"; if (typeof row122BarPress === "function") row122BarPress(!!(el && el.style.display === "block")); });') &&
      rt.includes("if (!opened || !f) return f;") && rt.includes("playRow122(") &&
      rt.includes('el.style.display === "block" && menu && menu.style.display === "block"') && rt.includes("row122WalkStep(now - row122OpenAt, f.surfaces)") &&
      rt.includes("if (key === row122WalkKey) return w;") &&
      g.includes("barShape122: () => row122BarLast || null"));

  pin("PIN-R122-G (GUARD): row 122's shipped legs stand as shipped — q6VisualBarRecord still returns null (honest-empty), q6RenderVisualBar still renders surfaceRecipe('visualbar', q6VisualBarRecord()) and the 'not yet walked' state, toggleMenu still renders the bar on open, the #menu-visualbar press still toggles #visualbar-lines, and M4_ROWS[122] / M4B_ASSIGN[122] stay seam:null",
    g.includes("function q6VisualBarRecord() { return null; }") &&
      g.includes('function q6RenderVisualBar() {\n  const desc = surfaceRecipe("visualbar", q6VisualBarRecord());\n  q6RenderLines("visualbar-lines", desc);') &&
      g.includes('if (st && desc) st.textContent = "not yet walked";') &&
      g.includes('openPanel("menu"); q6RenderVisualBar();') &&
      g.includes('$("menu-visualbar").addEventListener("click", () => { q6RenderVisualBar(); const el = $("visualbar-lines"); if (el) el.style.display = el.style.display === "block" ? "none" : "block";') &&
      g.includes('122: { fam: "M4-F6", feature: "Graphics #7 the visual bar", seam: null') &&
      g.includes('122: { fam: "M4B-F6", feature: "Graphics #7 the visual bar", seam: null'));

  return { pins };
}
