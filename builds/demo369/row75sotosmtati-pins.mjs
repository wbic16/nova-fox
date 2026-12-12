// ROW75SOTOSMTATI (EE 4193): PIN-R75-* — F-GAME-119
// landscape + viewport grid (row 75): the missing sound
// (So), touch->sound (To), smell->colour (Sm), taste->
// shape (Ta) and TIME (Ti) legs, pre-registered.
// runRow75SoToSmTaTi(gameUrl) reads one tree's game3.js
// (+ its world.js and page3.html beside it) and returns
// { pins: [...] }. test3.mjs runs it on this tree (every
// pin must pass) and on pristine demo368 (the baseline of
// record). On demo368 every leg pin (0-5) must FAIL by
// name and the GUARD must PASS.
import { readFileSync, existsSync } from "node:fs";

export async function runRow75SoToSmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const pageUrl = new URL("./page3.html", gameUrl);
  const page = existsSync(pageUrl) ? readFileSync(pageUrl, "utf8") : "";
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  // The shipped M6 resolver (Q4) and Q2 block-material resolver,
  // extracted verbatim from this tree.
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  let MB = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) MB = new Function(g.slice(i, j) + "; return { materialForBlockName, IMPACT_MATERIALS, IMPACT_ACTIONS };")();
  } catch (err) { MB = null; }

  let P = null;
  const pure = block("// ROW75SOTOSMTATI-BEGIN", "// ROW75SOTOSMTATI-END");
  if (pure && H && MB) {
    try {
      P = new Function("shapeRecipe", "materialForBlockName", "scentClassForBlock", "SCENT_CLASSES",
        pure + "\nreturn { ROW75_SOTOSMTATI, ROW75_LAND_Q, ROW75_GRID_Q, ROW75_PANEL_PX, ROW75_TICK_MS, row75GridMaterial, row75GridScentClass, row75GridHex, row75GridTwelfths, row75GridFrame, row75GridEdge, playRow75Voice, row75GridRecord, row75GridTimeFrame };")(
        H.shapeRecipe, MB.materialForBlockName, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }
  const mkKit = () => { const calls = []; return { calls, ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } }; };
  const mediaLine = (q) => page.includes(`@media ${q} {`);

  const bi = g.indexOf("// ROW75SOTOSMTATI-BEGIN");
  pin("PIN-R75-0: game3.js carries the ROW75SOTOSMTATI block in the carrier region (after ROW10SMTATI-END, before stepGrains — outside the Q4/Q5 blocks); its record names row 75, legs So+To+Sm+Ta+Ti and the matchMedia site, and its two conditions are the stylesheet's own F-GAME-119 conditions VERBATIM — ROW75_LAND_Q is page3.html's short-height block condition and ROW75_GRID_Q its panels-answer-to-height block condition (ROW75_PANEL_PX 700) — never MOBILE_PANEL_Q (row 69's first form)",
    !!P && bi > g.indexOf("// ROW10SMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW75_SOTOSMTATI.row === 75 && P.ROW75_SOTOSMTATI.legs === "So+To+Sm+Ta+Ti" &&
      /matchMedia/.test(P.ROW75_SOTOSMTATI.site) &&
      mediaLine(P.ROW75_LAND_Q) && mediaLine(P.ROW75_GRID_Q) && P.ROW75_PANEL_PX === 700 &&
      P.ROW75_LAND_Q.includes("max-height: 560px") && P.ROW75_GRID_Q === "(max-height: 700px)" &&
      !pure.includes("MOBILE_PANEL_Q") && !/const ROW75_\w+ = "\(max-width: 680px\), \(pointer: coarse\)"/.test(pure));

  let so1 = false, soNote = "";
  if (P && MB) {
    const kA = mkKit(), kB = mkKit();
    const a = P.playRow75Voice(kA, "so"), b = P.playRow75Voice(kB, "to");
    so1 = P.row75GridMaterial() === "M5" && P.row75GridMaterial() === MB.materialForBlockName("GLASS") &&
      MB.IMPACT_MATERIALS.M5.name === "glass" && MB.IMPACT_ACTIONS.A10.name === "hold" && MB.IMPACT_ACTIONS.A4.name === "placement" &&
      !!a && kA.calls.length === 1 && JSON.stringify(kA.calls[0]) === JSON.stringify(["M5", "A10", 0.3]) && kA.stats.gridLands75 === 1 && !kA.stats.gridRelays75 &&
      !!b && kB.calls.length === 1 && JSON.stringify(kB.calls[0]) === JSON.stringify(["M5", "A4", 0.4]) && kB.stats.gridRelays75 === 1 && !kB.stats.gridLands75 &&
      P.playRow75Voice(mkKit(), "nope") === null && P.playRow75Voice(null, "so") === null && P.playRow75Voice({}, "to") === null;
    soNote = `material ${P.row75GridMaterial()} so ${JSON.stringify(kA.calls[0])} to ${JSON.stringify(kB.calls[0])}`;
  }
  pin("PIN-R75-1: the So and To legs sound the form's own substance through the shipped vocabulary: row75GridMaterial() = materialForBlockName('GLASS') = M5 glass (the screen pane the grid lays its panels on); So = playRow75Voice(kit, 'so') -> impactSound(M5, 'A10' hold, 0.3) counted gridLands75 (the landscape dock engaging/releasing); To = playRow75Voice(kit, 'to') -> impactSound(M5, 'A4' placement, 0.4) counted gridRelays75 (the panels set down to height); no new material, action or table row", so1, soNote);

  let sm1 = false, smNote = "";
  if (P) {
    const f = P.row75GridFrame(true, true, 390);
    sm1 = P.row75GridScentClass() === "S-COLD" && P.row75GridScentClass() === W.scentClassForBlock("GLASS") &&
      P.row75GridHex() === W.SCENT_CLASSES["S-COLD"].hex && !W.SCENT_CLASSES["S-COLD"].state &&
      !!f && f.scentClass === "S-COLD" && f.hex === W.SCENT_CLASSES["S-COLD"].hex && f.material === "M5";
    smNote = `cls ${P.row75GridScentClass()} hex ${P.row75GridHex()}`;
  }
  pin("PIN-R75-2: the Sm leg is GROK-1B's own class for the same glass the touch sounds: row75GridScentClass() = scentClassForBlock('GLASS') = S-COLD ('cold air, steel, glass'), row75GridHex() = SCENT_CLASSES['S-COLD'].hex (never hand-written, never a state-marked class, no new table row) — touch (M5 glass) and smell (S-COLD) agree on what the grid is", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const a = P.row75GridFrame(true, true, 390), b = P.row75GridFrame(false, true, 650),
      c = P.row75GridFrame(false, false, 900), d = P.row75GridFrame(true, true, 20);
    const rec = H.shapeRecipe("credit", { twelfths: 7 });
    ta1 = !!a && !!b && !!c && !!d && !!rec &&
      a.twelfths === 7 && Math.abs(a.fill - 7 / 12) < 1e-12 && a.land === true && a.grid === true && a.heightPx === 390 &&
      b.twelfths === 11 && c.twelfths === 12 && c.fill === 1 && d.twelfths === 1 &&
      a.family === "ANGULAR" && a.family === rec.family && a.primitive === "shield-hex" && a.primitive === rec.primitive &&
      a.verb === "FILL" && a.filledSegments === a.twelfths && a.segments === 12 &&
      P.row75GridFrame("x", true, 390) === null && P.row75GridFrame(true, true, 0) === null &&
      P.row75GridFrame(true, true, "tall") === null && P.row75GridFrame(true) === null;
    taNote = a ? `390px tw ${a.twelfths} fam ${a.family}; 650 ${b && b.twelfths}; released ${c && c.twelfths}` : "no frame";
  }
  pin("PIN-R75-3: the Ta frame is the grid's own re-lay quantity, purely read, through the M6 resolver itself: row75GridFrame(land, grid, heightPx) keys shapeRecipe('credit', {twelfths}) — ANGULAR shield-hex, verb FILL — with twelfths = the share of the panel block's 700 px measure the viewport supplies (390 px -> 7, 650 px -> 11, clamped >= 1), 12 when the panels-to-height condition is released; invalid input resolves null", ta1, taNote);

  let ti1 = false, tiNote = "";
  if (P) {
    const eeOf = (ms) => 4000 + Math.floor(ms / 1000);
    const e0 = P.row75GridEdge(null, { land: false, grid: false });
    const e1 = P.row75GridEdge({ land: false, grid: false }, { land: true, grid: true });
    const e2 = P.row75GridEdge({ land: true, grid: true }, { land: false, grid: true });
    const e3 = P.row75GridEdge({ land: false, grid: true }, { land: false, grid: false });
    const e4 = P.row75GridEdge({ land: true, grid: true }, { land: true, grid: true });
    const r1 = P.row75GridRecord(null, 0, 0, { land: true, grid: true }, e1, 5000);
    const r2 = r1 ? P.row75GridRecord(r1.openedAt, r1.engages, r1.releases, { land: false, grid: true }, e2, 9000) : null;
    const t = P.row75GridTimeFrame(1000, 2, 1, 1000 + 210000, 1000 + 214000, eeOf);
    ti1 = P.ROW75_TICK_MS === W.EE_SECONDS * 1000 && P.ROW75_TICK_MS === 420000 &&
      !!e0 && e0.first === true && !e0.so && !e0.to &&
      !!e1 && e1.so && e1.to && !!e2 && e2.so && !e2.to && !!e3 && !e3.so && e3.to && !!e4 && !e4.so && !e4.to &&
      P.row75GridEdge(null, null) === null &&
      !!r1 && r1.openedAt === 5000 && r1.engages === 2 && r1.releases === 0 && r1.edges === 2 && r1.edgeAt === 5000 &&
      !!r2 && r2.openedAt === 5000 && r2.engages === 2 && r2.releases === 1 && r2.edges === 3 && r2.edgeAt === 9000 &&
      P.row75GridRecord(null, 0, 0, { land: true, grid: true }, e4, 5000) === null &&
      P.row75GridRecord(null, 0, 0, { land: true, grid: true }, e1, 0) === null &&
      !!t && t.openedEE === 4001 && t.ageS === 214 && t.sinceS === 4 && t.engages === 2 && t.releases === 1 && t.edges === 3 &&
      Math.abs(t.phase - 4000 / 420000) < 1e-12 && t.seamMs === 420000 &&
      P.row75GridTimeFrame(0, 1, 0, 0, 100, eeOf) === null && P.row75GridTimeFrame(5000, 1, 0, 5000, 4000, eeOf) === null;
    tiNote = t ? `age ${t.ageS} since ${t.sinceS} phase ${t.phase.toFixed(5)} ee ${t.openedEE}` : "no time frame";
  }
  pin("PIN-R75-4: the edges and the Ti record are the form's own: row75GridEdge marks the first read as standing (no sound) and thereafter So on a ROW75_LAND_Q change, To on a ROW75_GRID_Q change, each independently; row75GridRecord opens the form's session record at the first edge and renews it per edge (openedAt stands, engagements and releases counted per condition, edgeAt moves; no edge, no renewal); row75GridTimeFrame reads it against the live epoch clock — opening EE, age, seconds since the last re-lay, counts, and a phase across ROW75_TICK_MS = EE_SECONDS x 1000 (one EE, DERIVED); invalid records resolve null", ti1, tiNote);

  const rt = block("// ROW75-RUNTIME-BEGIN", "// ROW75-RUNTIME-END") || "";
  const ri = g.indexOf('window.addEventListener("resize", onResize);');
  const ai = g.indexOf("row10StepPortal(now); // ROW10");
  pin("PIN-R75-5: the legs fire at the form's own edges and are DRAWN on the form's own surface, never data-only: row75GridInit() runs at boot on the line after the shipped resize listener and registers row75GridFire as the change listener of both MediaQueryLists (ROW75_LAND_Q, ROW75_GRID_Q); row75GridFire sounds So/To and renews the record; row75StepGrid rides animate() beside row10StepPortal; row75RenderGrid draws the ba2-75 glyph (dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass, FILL height, S-COLD accent via scentUiAccent, dataset.row75scent) and the ba2-75-time line + phase bar in the landscape dock's reserved strip, shown while the dock is engaged; gridShape75 / gridTime75 play hooks expose both frames; the runtime never reads MOBILE_PANEL_Q",
    ri > 0 && g.indexOf("  row75GridInit(); // ROW75", ri) === ri + 'window.addEventListener("resize", onResize);\n'.length &&
      rt.includes("window.matchMedia(ROW75_LAND_Q)") && rt.includes("window.matchMedia(ROW75_GRID_Q)") &&
      rt.includes('mql.addEventListener("change", row75GridFire)') &&
      rt.includes('playRow75Voice(kit, "so")') && rt.includes('playRow75Voice(kit, "to")') &&
      rt.includes("row75GridRecord(") && rt.includes("row75GridTimeFrame(") &&
      ai > 0 && g.indexOf("  row75StepGrid(now); // ROW75", ai) > ai && g.indexOf("  row75StepGrid(now); // ROW75", ai) < ai + 300 &&
      rt.includes("ba2-75-glyph") && rt.includes("ba2-75-time") && rt.includes("ba2-75-phase") && rt.includes("row75scent") &&
      rt.includes("scentUiAccent(frame.scentClass)") && rt.includes('el.style.display = frame.land ? "block" : "none"') &&
      !rt.includes("MOBILE_PANEL_Q") &&
      g.includes("gridShape75: () => row75GridShapeLast || null") && g.includes("gridTime75: () => row75GridTimeLast || null"));

  pin("PIN-R75-G (GUARD): row 75's shipped Si leg and records stand as shipped — page3.html still carries the EE 1725 F-GAME-119 conditions (the stack block '(max-width: 680px), (pointer: coarse)', the short-height block and the panels-answer-to-height block), MOBILE_PANEL_Q (row 69's form) is unchanged, and M4B_ASSIGN[75] still records seam:null with its why — this row's legs ride their own record and listeners, never a forced or edited shipped seam",
    mediaLine("(max-width: 680px), (pointer: coarse)") &&
      mediaLine("(max-width: 680px) and (max-height: 560px), (pointer: coarse) and (max-height: 560px)") &&
      mediaLine("(max-height: 700px)") &&
      g.includes('const MOBILE_PANEL_Q = "(max-width: 680px), (pointer: coarse)";') &&
      g.includes('75:  { fam: "M4B-F6", feature: "F-GAME-119 landscape + viewport grid", seam: null, why: "F-GAME-119 is page3.html CSS layout (landscape media queries and the panel grid); game3.js has no grid-cell focus/select handler, and a landing on \'gridded terrain\' is every landing (Q2\'s shipped seam), not this row\'s" },'));

  return { pins };
}
