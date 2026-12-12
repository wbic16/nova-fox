// ROW109TATI (EE 4167): PIN-R109-* — F-key map + action
// buttons + quick recall (row 109): the missing
// taste->shape (Ta) and TIME (Ti) legs, pre-registered.
// runRow109TaTi(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [...] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the base). On demo368 every leg pin
// (0-4) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow109TaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// ROW109TATI-BEGIN", "// ROW109TATI-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe",
        pure + "\nreturn { ROW109_TATI, ROW109_TICK_MS, row109BarShapeFrame, row109BarTimeFrame, row109PressRecord };")(
        H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW109TATI-BEGIN");
  pin("PIN-R109-0: game3.js carries the ROW109TATI block in the carrier region (after ROW104TOTA-END, before stepGrains — outside the Q4 blocks); its record names row 109, legs Ta+Ti, and the action-bar site in renderBar / fireBarEntry",
    !!P && bi > g.indexOf("// ROW104TOTA-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW109_TATI.row === 109 && P.ROW109_TATI.legs === "Ta+Ti" &&
      /renderBar|action bar/i.test(P.ROW109_TATI.site));

  let f1 = false, fNote = "";
  if (P && H) {
    const a = P.row109BarShapeFrame({ filled: 0, slots: 9 }), b = P.row109BarShapeFrame({ filled: 3, slots: 9 }),
      c = P.row109BarShapeFrame({ filled: 5, slots: 9 }), d = P.row109BarShapeFrame({ filled: 9, slots: 9 }),
      e = P.row109BarShapeFrame({ filled: 12, slots: 9 });
    const rec = H.shapeRecipe("credit", { twelfths: 7 });
    f1 = !!a && !!b && !!c && !!d && !!e && !!rec &&
      a.twelfths === 0 && a.fill === 0 &&
      b.twelfths === 4 && Math.abs(b.fill - 4 / 12) < 1e-12 &&
      c.twelfths === 7 && c.filledSegments === 7 && c.segments === 12 &&
      c.family === "ANGULAR" && c.family === rec.family && c.primitive === "shield-hex" && c.primitive === rec.primitive &&
      c.verb === "FILL" && Math.abs(c.fill - rec.fill) < 1e-12 &&
      d.twelfths === 12 && d.fill === 1 &&
      e.twelfths === 12 && e.filled === 9 &&
      P.row109BarShapeFrame(null) === null && P.row109BarShapeFrame({ filled: 1, slots: 0 }) === null;
    fNote = c ? `tw@5/9 ${c.twelfths} fill ${c.fill} fam ${c.family}` : "no frame";
  }
  pin("PIN-R109-1: the Ta frame is the bar's own quantity, purely read, and its shape resolves through the M6 resolver itself: row109BarShapeFrame({filled, slots}) keys shapeRecipe('credit', {twelfths}) — family ANGULAR, primitive shield-hex, verb FILL — with twelfths keyed to the feature's own quantity: the filled share of the bar's nine slots (0/9 -> 0, 3/9 -> 4, 5/9 -> 7, 9/9 -> 12, overfilled clamped to the bar); a missing record or a slotless bar resolves null", f1, fNote);

  let t1 = false, tNote = "";
  if (P) {
    const eeOf = (ms) => 4000 + Math.floor(ms / 100000);
    const f = P.row109BarTimeFrame(100000, 3, 101000, 102000, eeOf);
    const f0 = P.row109BarTimeFrame(100000, 0, null, 100500, eeOf);
    t1 = !!f && !!f0 && P.ROW109_TICK_MS === 2000 &&
      f.openedEE === 4001 && f.ageS === 2 && f.presses === 3 &&
      Math.abs(f.phase - 0.5) < 1e-12 && f.nextS === 1 && f.seamMs === 2000 &&
      f0.presses === 0 && Math.abs(f0.phase - 0.25) < 1e-12 &&
      P.row109BarTimeFrame(0, 0, null, 1000, eeOf) === null &&
      P.row109BarTimeFrame(100000, 0, null, 99999, eeOf) === null &&
      P.row109BarTimeFrame(null, 0, null, 1000, eeOf) === null;
    tNote = f ? `age ${f.ageS} phase ${f.phase} ee ${f.openedEE}` : "no time frame";
  }
  pin("PIN-R109-2: the Ti frame reads the bar's OWN session record against the live epoch clock: row109BarTimeFrame(openedAtMs, presses, pressAtMs, nowMs, eeOf) names the opening epoch (epochEE, world.js), the record's age in seconds, its press count, and its phase across ROW109_TICK_MS = 2000 (the bar's own press window — the 2000 ms toast window its verbs and the recall refusals already use) since the last press renewal, with nextS counting the window down; a record never opened or read before it opened resolves null", t1, tNote);

  let r1 = false, rNote = "";
  if (P) {
    const a = P.row109PressRecord(null, 0, null, 5000);
    const b = P.row109PressRecord(a.openedAt, a.presses, a.pressAt, 7000);
    const c = P.row109PressRecord(b.openedAt, b.presses, b.pressAt, 7500);
    r1 = !!a && !!b && !!c &&
      a.openedAt === 5000 && a.presses === 1 && a.pressAt === 5000 &&
      b.openedAt === 5000 && b.presses === 2 && b.pressAt === 7000 &&
      c.openedAt === 5000 && c.presses === 3 && c.pressAt === 7500 &&
      P.row109PressRecord(null, 0, null, NaN) === null && P.row109PressRecord(null, 0, null, -1) === null;
    rNote = c ? `presses ${c.presses} opened ${c.openedAt}` : "no record";
  }
  pin("PIN-R109-3: the press tick is the bar's own renewal mechanism, purely read: row109PressRecord(openedAt, presses, pressAt, nowMs) opens the record at the first press (a standing bar is not a press), counts exactly one renewal per press and moves only the press edge — the opening never moves; a press at no time resolves null. The runtime row109PressTick applies this record at the row's own firing sites", r1, rNote);

  pin("PIN-R109-4: the frames are DRAWN and READ on the bar itself, never data-only: row109RenderBar (the ROW109-RUNTIME block beside renderBar) draws the ba2-109 glyph into the bar's own slot wrap — dataset shapeFamily/shapeVerb/primitive/twelfths, fill height = the frame's FILL measure, fill wearing the recall key's own S-METAL accent through candLegsSm(109, CANDLEGS1_RECALL_CLASS) + scentUiAccent (the Sm leg stands census-credited there and is not re-booked) — and a ba2-109-time line naming the record's opening EE, age and press count with its phase bar; renderBar calls it under the shipped typeof-guard idiom, fireBarEntry and the #btn-recall click renew the record through the guarded row109PressTick, and the barShape109 / barTime109 play hooks expose both frames",
    g.includes('if (typeof row109RenderBar === "function") row109RenderBar(); // ROW109') &&
      g.includes("function row109RenderBar()") && g.includes("ba2-109-glyph") && g.includes("ba2-109-time") &&
      g.includes('if (typeof row109PressTick === "function") row109PressTick(); // ROW109') &&
      g.includes('$("btn-recall").addEventListener("click", () => { if (typeof row109PressTick === "function") row109PressTick(); }); // ROW109') &&
      g.includes("barShape109: () => row109BarShapeLast || null") &&
      g.includes("barTime109: () => row109BarTimeLast || null"));

  pin("PIN-R109-G (GUARD): row 109's shipped legs stand as shipped — the bar still renders its slots and touch mirror from barEntryLabel (Si: renderBar), recall still sounds its own travel voice (So: sfx.travelSound('recall') in recallHome, the refused recalls silent), the hand still lands on the row's own M4b seam (To: m4bTouch(109) in fireBarEntry and at the #btn-recall click, M4B_ROWS[109] naming fireBarEntry as the single firing site), the recall key still wears its own class glow (Sm: candLegsRecallGlow = scentUiAccent(candLegsSm(109, CANDLEGS1_RECALL_CLASS)) on the bar slot, the mirror and #btn-recall), and M4_ROWS[109] seam:null stands unedited — this row's new legs ride renderBar and the press sites, never a forced M4 seam",
    g.includes("function barEntryLabel(entry)") &&
      g.includes("function renderBar()") &&
      g.includes('sfx.travelSound("recall"); // Q3 (EE 2482)') &&
      g.includes('m4bTouch(109, { recall: entry.t === "recall" });') &&
      g.includes("function candLegsRecallGlow()") &&
      g.includes("return `0 0 5px ${scentUiAccent(candLegsSm(109, CANDLEGS1_RECALL_CLASS))}`;") &&
      g.includes('109: { fam: "M4-F5", feature: "F-key map + action buttons + quick recall", seam: null'));

  return { pins };
}
