// ROW68-SOTOSMTA (EE 4744): PIN-R68-* — the telemetry client
// emitter (row 68): the missing sound (So), touch->sound (To),
// smell->color (Sm) and taste->shape (Ta) legs, on the Esc menu's
// "Where you have been" report (the #menu-report press that opens
// it, q6RenderReport / q6ReportCounters).
// runRow68SoToSmTa(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-5)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow68SoToSmTa(gameUrl) {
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
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { materialForBlockName };")();
  } catch (err) { IMP = null; }

  let P = null;
  const pure = block("// ROW68SOTOSMTA-BEGIN", "// ROW68SOTOSMTA-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "scentSurfaceClass", "SCENT_CLASSES", "materialForBlockName", "REALMS", "WHISTLE_SEMITONES", "WHISTLE_BASE_HZ",
        pure + "\nreturn { ROW68_SOTOSMTA, ROW68_TOUCH, row68Walked, row68ReportFrame, playRow68Voice, playRow68Touch };")(
        H.shapeRecipe, W.scentSurfaceClass, W.SCENT_CLASSES, IMP.materialForBlockName, W.REALMS, W.WHISTLE_SEMITONES, W.WHISTLE_BASE_HZ);
    } catch (err) { P = null; }
  }
  const N = W.REALMS.length;

  const bi = g.indexOf("// ROW68SOTOSMTA-BEGIN");
  pin("PIN-R68-0: game3.js carries the ROW68SOTOSMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 68, legs So+To+Sm+Ta, and the #menu-report press that opens the Where-you-have-been report (q6RenderReport) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW68_SOTOSMTA.row === 68 && P.ROW68_SOTOSMTA.legs === "So+To+Sm+Ta" &&
      /#menu-report/.test(P.ROW68_SOTOSMTA.site) && /q6RenderReport/.test(P.ROW68_SOTOSMTA.site));

  let ta = false, taNote = "";
  if (P && H) {
    const f0 = P.row68ReportFrame({ realms: {}, crossings: 0, deaths: 0, durS: 0 });
    const f1 = P.row68ReportFrame({ realms: { nova: 3 }, crossings: 0 });
    const f3 = P.row68ReportFrame({ realms: { nova: 1, ashfall: 2, delta: 1, bogus: 5, logos: 0 }, crossings: 2 });
    const all = {}; for (const r of W.REALMS) all[r.id] = 1;
    const fa = P.row68ReportFrame({ realms: all, crossings: 9 });
    ta = !!f0 && !!f1 && !!f3 && !!fa &&
      f0.walked === 0 && f0.twelfths === 0 && f1.walked === 1 && f1.twelfths === Math.max(1, Math.round(12 / N)) &&
      f3.walked === 3 && f3.twelfths === Math.round(36 / N) && fa.walked === N && fa.twelfths === 12 && fa.fill === 1 && f3.realmsTotal === N &&
      f3.family === "ANGULAR" && H.m6FamilyOf("credit") === "ANGULAR" && f3.primitive === "shield-hex" && f3.verb === "FILL" &&
      P.row68ReportFrame({ disabled: true }) === null && P.row68ReportFrame(null) === null;
    taNote = `REALMS ${N} tw 0/${f1 && f1.twelfths}/${f3 && f3.twelfths}/${fa && fa.twelfths}`;
  }
  pin("PIN-R68-1: the Ta frame is the wander's own measure: realms walked (the report's realms counted against the REALMS table; unknown ids and zero counts ignored) in twelfths of REALMS.length (0 before any realm, at least 1 once one stands, 12 for all), resolved through the M6 measuring class shapeRecipe('credit', {twelfths}) -> family ANGULAR, primitive shield-hex, verb FILL; a disabled emitter (no wander kept) resolves null", ta, taNote);

  let sm = false, smNote = "";
  if (P) {
    const fc = P.row68ReportFrame({ realms: { nova: 1 }, crossings: 1 }), fn = P.row68ReportFrame({ realms: { nova: 1 }, crossings: 0 });
    sm = !!fc && !!fn && fc.scentClass === "S-GLIMMER" && fc.scentClass === W.scentSurfaceClass("rift") && fc.hex === W.SCENT_CLASSES["S-GLIMMER"].hex &&
      fn.scentClass === null && fn.hex === null && !/0x[0-9a-f]{6}|#[0-9a-f]{6}/i.test(pure);
    smNote = `crossed ${fc && fc.scentClass} uncrossed ${fn && fn.scentClass}`;
  }
  pin("PIN-R68-2: the Sm class is what the report holds, through GROK-1B: a wander that records a crossing (each is a rift crossing) wears scentSurfaceClass('rift') = S-GLIMMER with its hex from SCENT_CLASSES; a wander that never crossed wears no class (colour must not lie); no hex literal stands in the block", sm, smNote);

  let to = false, toNote = "";
  if (P && IMP) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
    const fc = P.row68ReportFrame({ realms: {}, crossings: 3 }), fn = P.row68ReportFrame({ realms: (() => { const o = {}; for (const r of W.REALMS) o[r.id] = 1; return o; })(), crossings: 0 });
    P.playRow68Touch(kit, fc); P.playRow68Touch(kit, fn);
    to = calls.length === 2 && calls[0][0] === IMP.materialForBlockName("CRYSTAL") && calls[0][0] === "M8" && calls[0][1] === "A4" && Math.abs(calls[0][2] - 0.2) < 1e-9 &&
      calls[1][0] === IMP.materialForBlockName("") && calls[1][0] === "M6" && Math.abs(calls[1][2] - 0.6) < 1e-9 &&
      kit.stats.r68ReportTouches === 2 && P.ROW68_TOUCH.row === 68 && P.playRow68Touch(null, fc) === null;
    toNote = `calls ${JSON.stringify(calls.map((c) => c.slice(0, 3)))}`;
  }
  pin("PIN-R68-3: the To leg is the row's own record ROW68_TOUCH (M4_ROWS[68] / M4B_ASSIGN[68] stay seam:null): the shipped placement envelope A4 at force 0.2 + 0.4 x fill, on the material that agrees with the smell — a crossed wander M8 (materialForBlockName('CRYSTAL'), the stuff S-GLIMMER names), an uncrossed one M6 (the ground) — counted in sfx.stats.r68ReportTouches", to, toNote);

  let so = false, soNote = "";
  if (P) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, tone: (hz, o) => calls.push([hz, o]) };
    const f1 = P.row68ReportFrame({ realms: { nova: 1 }, crossings: 0 });
    const f3 = P.row68ReportFrame({ realms: { nova: 1, ashfall: 1, delta: 1 }, crossings: 0 });
    const all = {}; for (const r of W.REALMS) all[r.id] = 1;
    const fa = P.row68ReportFrame({ realms: all, crossings: 0 });
    const n1 = P.playRow68Voice(kit, f1), c1 = calls.length;
    const n3 = P.playRow68Voice(kit, f3);
    const na = P.playRow68Voice(kit, fa);
    const muted = { ctx: {}, muted: true, stats: {}, tone: () => {} };
    P.playRow68Voice(muted, f3);
    const p3 = calls.slice(c1, c1 + 3);
    so = n1 === 1 && n3 === 3 && na === 5 && calls.length === 9 &&
      Math.abs(calls[0][0] - W.WHISTLE_BASE_HZ / 2) < 1e-9 &&
      p3[0][0] < p3[1][0] && p3[1][0] < p3[2][0] && p3[0][1].delay === 0 && p3[2][1].delay > p3[1][1].delay &&
      kit.stats.reportReads68 === 3 && !muted.stats.reportReads68 && P.playRow68Voice(null, f1) === null &&
      !/uiSound|menuOpen|m5Seam|playBeat/.test(pure.replace(/\/\/.*$/gm, ""));
    soNote = `notes ${n1}/${n3}/${na}`;
  }
  pin("PIN-R68-4: the So leg is the report reading itself back: playRow68Voice strikes one rising note per realm walked (1..5) on the realm WHISTLE table from WHISTLE_BASE_HZ/2 through the shipped kit.tone at stepped delays, counted in sfx.stats.reportReads68 (not when muted); not the menu's open sound, not Q3's uiSound", so, soNote);

  const rt = block("// ROW68-RUNTIME-BEGIN", "// ROW68-RUNTIME-END");
  pin("PIN-R68-5: the legs are wired on the report's own surface: the #menu-report press calls row68ReportPress with whether it opened the report (sound and touch only on opening); the menu open re-draws through row68RenderReport after q6RenderReport; the runtime reads q6ReportCounters(), draws the ANGULAR FILL glyph (height = fill) and the scentUiAccent rule into #report-lines, and plays playRow68Voice + playRow68Touch; readable in play (reportShape68 hook)",
    !!rt &&
      g.includes('if (el) el.style.display = el.style.display === "block" ? "none" : "block"; if (typeof row68ReportPress === "function") row68ReportPress(!!(el && el.style.display === "block")); });') &&
      g.includes('q6RenderReport(); if (typeof row68RenderReport === "function") row68RenderReport(); ba1RenderProving();') &&
      rt.includes("row68ReportFrame(q6ReportCounters())") && rt.includes('$("report-lines")') &&
      rt.includes("scentUiAccent(f.scentClass)") && rt.includes("Math.round(f.fill * 100)") &&
      rt.includes("if (!opened || !f) return f;") && rt.includes("playRow68Voice(kit, f)") && rt.includes("playRow68Touch(kit, f)") &&
      g.includes("reportShape68: () => row68ReportLast || null"));

  pin("PIN-R68-G (GUARD): row 68's shipped legs stand as shipped — M4_ROWS[68] and M4B_ASSIGN[68] stay seam:null (the own-record route), q6RenderReport still renders surfaceRecipe('report', q6ReportCounters()), q6ReportCounters still reads window.NF_TELEM.state() and its durS (Ti), the report descriptor still titles 'Where you have been', and the #menu-report press still toggles #report-lines",
    g.includes('68: { fam: "M4-F6", feature: "Telemetry client emitter", seam: null') &&
      g.includes('68:  { fam: "M4B-F6", feature: "Telemetry client emitter", seam: null') &&
      g.includes('function q6RenderReport() {\n  q6RenderLines("report-lines", surfaceRecipe("report", q6ReportCounters()));\n}') &&
      g.includes("window.NF_TELEM.state()") && g.includes("durS: st ? (st.durS || 0) : 0") &&
      g.includes('title: "Where you have been", lines }') &&
      g.includes('$("menu-report").addEventListener("click", () => { q6RenderReport(); const el = $("report-lines"); if (el) el.style.display = el.style.display === "block" ? "none" : "block";'));

  return { pins };
}
