// ROW75-SOTOSMTA (EE 4766): PIN-R75S-* — F-GAME-119 landscape +
// viewport grid (row 75): the strengthening diff on the grid's own
// surface. The So/To/Sm/Ta legs landed at EE 4193 (ROW75SOTOSMTATI,
// pinned by PIN-R75-*); this unit restores the boot viewport sizing
// that landing broke and makes the Sm+Ta mark stand while the answer
// stands (from load, and re-filled on resize inside one answer).
// runRow75SoToSmTa(gameUrl) returns { pins: [{ id, ok, note }] }.
// On pristine demo368 (or pristine exo where demo368 is absent) every
// leg pin (0-3) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow75SoToSmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b, i); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const code = (t) => (t || "").replace(/\/\/.*$/gm, "");

  // PIN-R75S-0: the boot sizes the renderer to the stage
  const init = block("function initThree() {", "\n}\n");
  const initCode = code(init);
  pin("PIN-R75S-0: initThree calls onResize() as live code (not inside a comment) after registering the resize listener and row75GridInit, so the boot sizes the renderer to the stage and sets the camera aspect (the EE 4193 insertion had folded the call into its comment)",
    !!init && /window\.addEventListener\("resize", onResize\);/.test(initCode) && /row75GridInit\(\);/.test(initCode) &&
      /^\s*onResize\(\);/m.test(initCode) && initCode.indexOf("onResize();") > initCode.indexOf("row75GridInit();"));

  // execute the shipped pure block + the runtime block with stubs
  let H = null, IMP = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  try {
    const i = g.indexOf("const IMPACT_MATERIALS"), j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { materialForBlockName };")();
  } catch (err) { IMP = null; }
  const pure = block("// ROW75SOTOSMTATI-BEGIN", "// ROW75SOTOSMTATI-END");
  const rt = block("// ROW75-RUNTIME-BEGIN", "// ROW75-RUNTIME-END");
  const env = { land: false, grid: false, h: 900 };
  const mqls = [];
  const win = { get innerHeight() { return env.h; },
    matchMedia: (q) => { const m = { q, get matches() { return q.indexOf("560px") >= 0 ? env.land : env.grid; }, addEventListener: (_, fn) => { m.fn = fn; } }; mqls.push(m); return m; } };
  const hits = [];
  const sfx = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { hits.push(a); return { ok: 1 }; } };
  let R = null;
  if (pure && rt && H && IMP) {
    try {
      R = new Function("window", "document", "sfx", "epochEE", "scentUiAccent", "shapeRecipe", "materialForBlockName", "scentClassForBlock", "SCENT_CLASSES",
        pure + rt + "\nreturn { row75GridInit, row75GridFire, row75Stand: typeof row75GridStand === 'function' ? row75GridStand : null, shape: () => row75GridShapeLast };")(
        win, undefined, sfx, () => 4766, W.scentUiAccent, H.shapeRecipe, IMP.materialForBlockName, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (err) { R = null; }
  }
  let stand = false, standNote = "", refill = false, refillNote = "", edge = false, edgeNote = "";
  if (R) {
    try {
      Object.assign(env, { land: true, grid: true, h: 420 });
      R.row75GridInit();
      const s0 = R.shape();
      stand = !!s0 && s0.land === true && s0.twelfths === 7 && s0.scentClass === "S-COLD" && s0.family === "ANGULAR" && s0.verb === "FILL" && hits.length === 0;
      standNote = `boot frame ${s0 && s0.twelfths}/12 ${s0 && s0.scentClass}, sounds ${hits.length}`;
      env.h = 300;
      const r1 = R.row75Stand ? R.row75Stand() : null;
      const s1 = R.shape();
      refill = !!r1 && !!s1 && s1.twelfths === 5 && hits.length === 0 && g.includes('if (typeof row75GridStand === "function") row75GridStand();') &&
        /renderer\.setSize\(w, h\);\s*\n\s*if \(typeof row75GridStand === "function"\) row75GridStand\(\);/.test(block("function onResize() {", "\n}\n") + "\n}");
      refillNote = `resize 420->300 px: ${s0 && s0.twelfths} -> ${s1 && s1.twelfths}, sounds ${hits.length}`;
      Object.assign(env, { land: false, grid: true, h: 640 });
      const pending = R.row75Stand ? R.row75Stand() : "x";
      R.row75GridFire();
      const s2 = R.shape();
      edge = pending === null && hits.length === 1 && hits[0][1] === "A10" && sfx.stats.gridLands75 === 1 && !!s2 && s2.land === false;
      edgeNote = `pending ${pending}, edge sounds ${hits.map((h) => h[1]).join(",")}`;
    } catch (err) { standNote = String(err); }
  }
  pin("PIN-R75S-1: the Sm+Ta mark stands from load: row75GridInit's first read records the standing form AND draws it silently (row75GridStand) — a landscape boot at 420 px shows the S-COLD ANGULAR FILL frame at 7/12 with no sound", stand, standNote);
  pin("PIN-R75S-2: the Ta FILL follows the viewport inside one answer: onResize (after renderer.setSize) calls row75GridStand, which re-frames the panel-height share (420 -> 300 px: 7 -> 5 twelfths) silently", refill, refillNote);
  pin("PIN-R75S-3: a pending condition edge is left to row75GridFire: when the resize arrives before the matchMedia change, row75GridStand draws nothing, and the edge still sounds its shipped So (A10, gridLands75) once", edge, edgeNote);

  const css = readFileSync(new URL("./page3.html", gameUrl), "utf8");
  pin("PIN-R75S-G (GUARD): row 75's shipped legs stand as shipped — ROW75_LAND_Q / ROW75_GRID_Q are the page3.html grid conditions verbatim, row75GridFire sounds A10 (gridLands75) / A4 (gridRelays75) on M5 glass, the first read records the form (row75Seen = row75GridRead()), and M4B_ASSIGN's row 75 stays seam:null",
    !!pure && css.includes("@media (max-width: 680px) and (max-height: 560px), (pointer: coarse) and (max-height: 560px)") && css.includes("@media (max-height: 700px)") &&
      pure.includes('const ROW75_LAND_Q = "(max-width: 680px) and (max-height: 560px), (pointer: coarse) and (max-height: 560px)";') &&
      pure.includes('const ROW75_GRID_Q = "(max-height: 700px)";') &&
      pure.includes('{ action: "A10", force: 0.3, counter: "gridLands75" }') && pure.includes('{ action: "A4", force: 0.4, counter: "gridRelays75" }') &&
      !!rt && rt.includes("row75Seen = row75GridRead(); // the first read only records the standing form") &&
      g.includes('  75:  { fam: "M4B-F6", feature: "F-GAME-119 landscape + viewport grid", seam: null'));

  return { pins };
}
