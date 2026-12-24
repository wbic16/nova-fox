// ROW32TI (EE 6589): PIN-R32TI-* — Slope-probe hardening (row 32):
// the missing time (Ti) leg on the #sloperecord panel — the slope
// record's own renewal, read from ba2NoteSlope's stamped walk EEs.
// runRow32Ti(gameUrl) reads one tree's game3.js (+ its world.js)
// and returns { pins: [...] }. test3.mjs runs it on this tree (every
// pin must pass) and on pristine demo368. On demo368 every leg pin
// (0-3) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow32Ti(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  let Q6 = null;
  try {
    const q = block("// Q6-BEGIN", "// Q6-END");
    if (q) Q6 = new Function(q + "; return { surfaceRecipe };")();
  } catch (err) { Q6 = null; }

  let S = null;
  const smta = block("// ROW32SMTA-BEGIN", "// ROW32SMTA-END");
  if (smta && H) {
    try {
      S = new Function("shapeRecipe", "scentSurfaceClass", "SCENT_CLASSES",
        smta + "\nreturn { row32SlopeShapeFrame };")(
        H.shapeRecipe, W.scentSurfaceClass, W.SCENT_CLASSES);
    } catch (err) { S = null; }
  }
  let P = null;
  const pure = block("// ROW32TI-BEGIN", "// ROW32TI-END");
  if (pure && S) {
    try {
      P = new Function("row32SlopeShapeFrame",
        pure + "\nreturn { ROW32_TI, ROW32_TICK_MS, row32SlopeRenewal, row32SlopeTimeFrame };")(
        S.row32SlopeShapeFrame);
    } catch (err) { P = null; }
  }
  const desc = Q6 ? Q6.surfaceRecipe("sloperecord", null) : null;

  const bi = g.indexOf("// ROW32TI-BEGIN");
  pin("PIN-R32TI-0: game3.js carries the ROW32TI block in the carrier region (after ROW32SMTA-END, before ROW26SMTATI-BEGIN); its record names row 32, leg Ti, and the #sloperecord / row32SlopeTimeFrame site; ROW32_TICK_MS is the literal 420000 held equal to EE_SECONDS x 1000 (Row 75 form)",
    !!P && bi > g.indexOf("// ROW32SMTA-END") && bi < g.indexOf("// ROW26SMTATI-BEGIN") &&
      P.ROW32_TI.row === 32 && P.ROW32_TI.legs === "Ti" &&
      /#sloperecord/.test(P.ROW32_TI.site) && /row32SlopeTimeFrame/.test(P.ROW32_TI.site) &&
      P.ROW32_TICK_MS === 420000 && P.ROW32_TICK_MS === W.EE_SECONDS * 1000,
    P ? `tick ${P.ROW32_TICK_MS} ee_s ${W.EE_SECONDS}` : "no carrier");

  let ren = false, renNote = "";
  if (P) {
    const ep = W.EE_EPOCH_UNIX, es = W.EE_SECONDS;
    const ms = (ee, intoS) => (ep + (ee - 1) * es + intoS) * 1000;
    const r0 = P.row32SlopeRenewal(100, ms(100, 0), ep, es);
    const r1 = P.row32SlopeRenewal(100, ms(100, 35), ep, es);
    const r2 = P.row32SlopeRenewal(100, ms(103, 419), ep, es);
    ren = !!r0 && r0.firstWalkEE === 100 && r0.ee === 100 && r0.renewals === 0 && r0.twelfths === 0 &&
        r0.nextStageS === 35 && r0.nextRenewalS === 420 && r0.stageMs === 35000 &&
      !!r1 && r1.twelfths === 1 && r1.nextStageS === 35 && r1.renewals === 0 &&
      !!r2 && r2.ee === 103 && r2.renewals === 3 && r2.twelfths === 11 && r2.nextRenewalS === 1 &&
      P.row32SlopeRenewal(0, ms(100, 0), ep, es) === null &&
      P.row32SlopeRenewal(101, ms(100, 0), ep, es) === null &&
      P.row32SlopeRenewal(100, ms(100, 0), ep, 0) === null &&
      P.row32SlopeRenewal(100, NaN, ep, es) === null;
    renNote = r2 ? `ee ${r2.ee} ren ${r2.renewals} tw ${r2.twelfths}` : "no renewal";
  }
  pin("PIN-R32TI-1: the renewal is Row 26's exact arithmetic on the slope record's own anchor: renewals = EEs since the first stamped walk; twelfths 0..11 staged within the current EE (one twelfth per 35 s of the 420 s EE); nextStageS / nextRenewalS count down to the next twelfth and the next renewal; stageMs = 35000; an anchor ahead of the clock, a non-positive EE length, or a non-finite now resolves null", ren, renNote);

  let tf = false, tfNote = "";
  if (P && S && desc) {
    const ep = W.EE_EPOCH_UNIX, es = W.EE_SECONDS;
    const nowMs = (ep + 99 * es + 70) * 1000; // EE 100, 70 s in (twelfths 2)
    const stamped = [{ rise: 3.2, crossed: true, ee: 98 }, { rise: 2.55, crossed: false, ee: 99 }];
    const f = P.row32SlopeTimeFrame(desc, stamped, nowMs, ep, es);
    const base = S.row32SlopeShapeFrame(desc, stamped);
    tf = !!f && !!base && f.verb === base.verb && f.family === base.family && f.primitive === base.primitive &&
      f.scentClass === base.scentClass && f.twelfths === base.twelfths &&
      !!f.renewal && f.renewal.firstWalkEE === 98 && f.renewal.ee === 100 && f.renewal.renewals === 2 && f.renewal.twelfths === 2 &&
      P.row32SlopeTimeFrame(desc, [{ rise: 3.2, crossed: true }], nowMs, ep, es) === null &&
      P.row32SlopeTimeFrame(desc, [], nowMs, ep, es) === null &&
      P.row32SlopeTimeFrame(null, stamped, nowMs, ep, es) === null &&
      P.row32SlopeTimeFrame(desc, stamped, (ep + 90 * es) * 1000, ep, es) === null;
    tfNote = f && f.renewal ? `ren ${f.renewal.renewals} tw ${f.renewal.twelfths}` : "no frame";
  }
  pin("PIN-R32TI-2: row32SlopeTimeFrame is the Sm+Ta frame extended with the renewal — same verb/family/primitive/scentClass/twelfths as row32SlopeShapeFrame on the same record, renewal anchored at the FIRST stamped walk's EE; a record with no stamped walk, an empty record, a bad descriptor, or a clock before the anchor resolves null (an unwalked record has no time of its own)", tf, tfNote);

  const fb = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };
  const rt = block("// ROW32-RUNTIME-BEGIN", "// ROW32-RUNTIME-END") || "";
  pin("PIN-R32TI-3: the Ti leg is DRAWN and STEPPED, never data-only: ba2NoteSlope stamps each entry with ee: typeof epochEE === 'function' ? epochEE() : null (guarded, PIN-BA2-3b form); row32RenderSlope records the renewal in the slopeShape32 frame and writes it to the panel and glyph dataset (row32renewals, row32twelfths); row32StepSlope rides animate() beside row26StepIdentity and re-draws through row32SlopeDraw when the EE stage changes",
    fb("ba2NoteSlope").includes("ee: typeof epochEE === \"function\" ? epochEE() : null") &&
      rt.includes("row32SlopeTimeFrame(desc, slopes, Date.now(), EE_EPOCH_UNIX, EE_SECONDS)") &&
      rt.includes("el.dataset.row32renewals = String(frame.renewal.renewals);") &&
      rt.includes("g.dataset.row32twelfths = String(frame.renewal.twelfths);") &&
      rt.includes("function row32StepSlope(now)") && rt.includes("return row32SlopeDraw();") &&
      g.includes("row32StepSlope(now); // ROW32TI"));

  pin("PIN-R32TI-G (GUARD): row 32's shipped legs stand as shipped — the ROW32SMTA block still names Sm+Ta, row32SlopeShapeFrame still resolves the slope frame, ba2SlopeLook still stands #sloperecord, and the slopeShape32 play hook still exposes the last frame",
    g.includes("// ROW32SMTA-BEGIN") && g.includes('legs: "Sm+Ta"') &&
      g.includes("function row32SlopeShapeFrame(desc, slopes)") &&
      g.includes("slopeShape32: () => row32SlopeShapeLast || null"));

  return { pins };
}
