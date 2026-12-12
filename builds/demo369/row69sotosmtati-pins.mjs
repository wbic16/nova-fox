// ROW69SOTOSMTATI (EE 4193): PIN-R69-* — F-GAME-119 mobile
// presentation, FIRST form (row 69): the missing sound (So),
// touch->sound (To), smell->colour (Sm), taste->shape (Ta)
// and TIME (Ti) legs, pre-registered. Si stands as shipped
// (page3.html's coarse-pointer gating + the phone block) and
// is guard-pinned, never re-booked. Row 75 (the landscape +
// viewport-grid form) is guard-pinned untouched.
// runRow69SoToSmTaTi(gameUrl) reads one tree's game3.js
// (+ its world.js and page3.html beside it) and returns
// { pins: [...] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the base this item builds on).
// On demo368 every leg pin (0-6) must FAIL by name and the
// GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow69SoToSmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const page = readFileSync(new URL("./page3.html", gameUrl), "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let MB = null;
  try {
    const i = g.indexOf("const IMPACT_BLOCK_MATERIAL");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) MB = new Function(g.slice(i, j) + "; return { materialForBlockName };")().materialForBlockName;
  } catch (err) { MB = null; }

  let P = null;
  const pure = block("// ROW69SOTOSMTATI-BEGIN", "// ROW69SOTOSMTATI-END");
  if (pure && MB) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "materialForBlockName",
        pure + "\nreturn { ROW69_SOTOSMTATI, ROW69_FORM_Q, ROW69_TICK_MS, ROW69_SHRINK_MS, ROW69_VOICE, ROW69_VERBS, row69FormState, row69FormEdge, row69FormScentClass, row69FormHex, row69FormMaterial, row69FormVoice, row69FormTouchResolve, row69FormShapeFrame, row69FormRecord, row69FormTimeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, MB);
    } catch (err) { P = null; }
  }
  const mpq = (g.match(/const MOBILE_PANEL_Q = "([^"]+)";/) || [])[1] || null;
  const verbMs = Number((g.match(/const M6_VOXEL_VERB_MS = (\d+);/) || [])[1]);

  const bi = g.indexOf("// ROW69SOTOSMTATI-BEGIN");
  pin("PIN-R69-0: game3.js carries the ROW69SOTOSMTATI block in the carrier region (after ROW11TOSMTI-END, before stepGrains — outside the Q4/Q5 blocks); its record names row 69, legs So+To+Sm+Ta+Ti, and the F-GAME-119 first-form site (coarse-pointer gating + the phone block); its stack query is MOBILE_PANEL_Q verbatim and its gate query the coarse half of the #help / #actionbar rules",
    !!P && bi > g.indexOf("// ROW11TOSMTI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW69_SOTOSMTATI.row === 69 && P.ROW69_SOTOSMTATI.legs === "So+To+Sm+Ta+Ti" &&
      /F-GAME-119/.test(P.ROW69_SOTOSMTATI.site) && /coarse/.test(P.ROW69_SOTOSMTATI.site) && /phone block/.test(P.ROW69_SOTOSMTATI.site) &&
      !!mpq && P.ROW69_FORM_Q.stack === mpq && page.includes(`@media ${mpq} {`) &&
      P.ROW69_FORM_Q.gate === "(pointer: coarse)" && page.includes(`@media ${P.ROW69_FORM_Q.gate} { #help { display: none !important; } }`));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row69FormScentClass() === "S-COLD" && P.row69FormScentClass() === W.scentClassForBlock("GLASS") &&
      P.row69FormHex() === W.SCENT_CLASSES["S-COLD"].hex && !W.SCENT_CLASSES["S-COLD"].state;
    smNote = `cls ${P.row69FormScentClass()} hex ${P.row69FormHex()}`;
  }
  pin("PIN-R69-1: the Sm leg is the form's own GROK-1B class: the presentation is the touch glass, so row69FormScentClass resolves scentClassForBlock('GLASS') = S-COLD (1b's alignment: glass -> S-COLD, the same substance its touch sounds), and row69FormHex takes the hex from SCENT_CLASSES itself — a resting class, never S-DANGER, no hand hex, no new table row", sm1, smNote);

  let so1 = false, soNote = "";
  if (P && MB) {
    const off = P.row69FormState(false, false, false), stack = P.row69FormState(true, false, false);
    const full = P.row69FormState(true, true, false), gate = P.row69FormState(false, false, true);
    const e = P.row69FormVoice("engage"), d = P.row69FormVoice("disengage");
    so1 = off.engaged === false && off.state === "off" && stack.state === "stack" && stack.parts === 1 &&
      full.state === "full" && full.parts === 2 && gate.state === "gate" && gate.gate === true && gate.stack === false &&
      P.row69FormEdge(null, full) === "engage" && P.row69FormEdge(null, off) === null &&
      P.row69FormEdge(off, stack) === "engage" && P.row69FormEdge(stack, off) === "disengage" &&
      P.row69FormEdge(stack, full) === "restate" && P.row69FormEdge(full, full) === null && P.row69FormEdge(off, off) === null &&
      P.row69FormEdge(full, null) === null &&
      !!e && !!d && e.material === MB("GLASS") && e.material === "M5" && d.material === "M5" &&
      e.action === "A10" && d.action === "A10" && e.force === 0.3 && d.force === 0.15 && e.leg === "So" && e.row === "69" &&
      P.row69FormVoice("restate") === null && P.row69FormVoice(null) === null && P.row69FormVoice("frame") === null;
    soNote = e ? `engage ${e.material}/${e.action}/${e.force} disengage ${d && d.force}` : "no voice";
  }
  pin("PIN-R69-2: the So leg is the form's own sound at its own edges: row69FormState reads the two conditions the stylesheet engages on (stack = the phone block, gate = coarse pointer OR the body.touch latch) and row69FormEdge names engage / disengage / restate (an opening read that finds the form engaged is an engagement; no edge on an unchanged state); row69FormVoice sounds engage and disengage only — the shipped held envelope A10 (E-HOLD) on the form's own material through materialForBlockName('GLASS') = M5, 0.3 engaging and 0.15 lifting; restate and garbage resolve null", so1, soNote);

  let to1 = false, toNote = "";
  if (P && MB) {
    const a = P.row69FormTouchResolve(true, false, "touch");
    to1 = !!a && a.material === MB("GLASS") && a.material === "M5" && a.action === "A4" && a.force === 0.4 && a.leg === "To" && a.row === "69" &&
      P.ROW69_VOICE.to.action === "A4" && P.ROW69_VOICE.to.force === 0.4 &&
      P.row69FormTouchResolve(true, true, "touch") === null &&
      P.row69FormTouchResolve(false, false, "touch") === null &&
      P.row69FormTouchResolve(true, false, "mouse") === null && P.row69FormTouchResolve(true, false, "pen") === null;
    toNote = a ? `touch ${a.material}/${a.action}/${a.force}` : "no touch";
  }
  pin("PIN-R69-3: the To leg is the form's own touch contact: row69FormTouchResolve sounds only a real touch (never a mouse or pen), only while the form is engaged, and only the FIRST contact of each engagement — the placement envelope A4 at 0.4 on the same M5 glass (the finger placed on the form's glass); a second contact in the same engagement resolves null", to1, toNote);

  let ta1 = false, taNote = "";
  if (P) {
    const full = P.row69FormShapeFrame(P.row69FormState(true, true, false), null);
    const stack = P.row69FormShapeFrame(P.row69FormState(true, false, false), null);
    const gate = P.row69FormShapeFrame(P.row69FormState(false, false, true), null);
    const off = P.row69FormState(false, false, false);
    const s0 = P.row69FormShapeFrame(off, 0), sh = P.row69FormShapeFrame(off, 130), s1 = P.row69FormShapeFrame(off, 260);
    ta1 = P.ROW69_SHRINK_MS === 260 && verbMs === P.ROW69_SHRINK_MS &&
      P.ROW69_VERBS.join(",") === "SHRINK,FILL,NOTCH,TURN,SPLIT" &&
      !!full && full.family === "ANGULAR" && full.verb === "FILL" && full.fill === 1 && full.filledSegments === 2 && full.segments === 2 &&
      !!stack && stack.fill === 0.5 && stack.bands.stack === true && stack.bands.gate === false &&
      !!gate && gate.fill === 0.5 && gate.bands.gate === true && gate.bands.stack === false &&
      full.primitive === stack.primitive && stack.primitive === gate.primitive &&
      !!s0 && s0.verb === "SHRINK" && s0.scale === 1 && s0.primitive === full.primitive &&
      !!sh && Math.abs(sh.scale - 0.5) < 1e-12 && sh.done === false && !!s1 && s1.scale === 0 && s1.done === true &&
      [full, stack, gate, s0, sh, s1].every((f) => P.ROW69_VERBS.indexOf(f.verb) >= 0) &&
      P.row69FormShapeFrame(off, null) === null && P.row69FormShapeFrame(off, -1) === null && P.row69FormShapeFrame(null, 0) === null;
    taNote = full ? `full ${full.verb} ${full.fill} stack ${stack && stack.fill} shrink@130 ${sh && sh.scale}` : "no shape";
  }
  pin("PIN-R69-4: the Ta leg is a GROK-1C frame keyed to the form's own state: family ANGULAR (the form holds the controls in its dress), one primitive (form-frame) whatever the state, and only 1c verbs — FILL by the parts that stand (gate band, stack band: 0, 1/2, 1) and SHRINK on disengage across ROW69_SHRINK_MS 260 (= the shipped M6_VOXEL_VERB_MS); a disengaged form with no shrink running, and garbage, resolve null", ta1, taNote);

  let ti1 = false, tiNote = "";
  if (P) {
    const eeOf = (ms) => 4000 + Math.floor(ms / 1000);
    const t = P.row69FormTimeFrame(1000, 2, 11000, 116000, eeOf);
    const r1 = P.row69FormRecord(null, 0, null, 5000);
    const r2 = r1 ? P.row69FormRecord(r1.openedAt, r1.engagements, r1.engagedAt, 9000) : null;
    ti1 = P.ROW69_TICK_MS === 420000 && P.ROW69_TICK_MS === W.EE_SECONDS * 1000 && !!t &&
      t.openedEE === 4001 && t.ageS === 115 && t.engagements === 2 &&
      Math.abs(t.phase - 105000 / 420000) < 1e-12 && t.nextS === 315 && t.seamMs === 420000 &&
      !!r1 && r1.openedAt === 5000 && r1.engagements === 1 && r1.engagedAt === 5000 &&
      !!r2 && r2.openedAt === 5000 && r2.engagements === 2 && r2.engagedAt === 9000 &&
      P.row69FormTimeFrame(0, 1, 0, 100, eeOf) === null &&
      P.row69FormTimeFrame(5000, 1, 5000, 4000, eeOf) === null &&
      P.row69FormRecord(null, 0, null, 0) === null;
    tiNote = t ? `age ${t.ageS} phase ${t.phase} ee ${t.openedEE}` : "no time frame";
  }
  pin("PIN-R69-5: the Ti leg is the form's engagements' own session record: row69FormRecord opens at the first engagement and renews at each later one (openedAt stands, engagements count, engagedAt moves); row69FormTimeFrame reads it against the live epoch clock — opening EE named, age in seconds, engagement count, and a phase filling across ROW69_TICK_MS 420000 (DERIVED: EE_SECONDS x 1000, the epoch the record is read against) since the last engagement; invalid records resolve null", ti1, tiNote);

  pin("PIN-R69-6: the legs are SOUNDED and DRAWN on the form's own surface at its own events, never data-only and never per frame: row69FormFire (the ROW69-RUNTIME block) is wired to the two media lists' change events, to a touchstart contact listener (row69FormContact) and to row69StepForm, which rides animate() beside row11StepPortrait; edges queue the So voice, the first touch of an engagement queues the To voice, and the step plays them through sfx.impactSound once audio can sound (counted in sfx.stats.r69FormRows / r69TouchRows); row69RenderForm draws the ba69-form chip — its border the S-COLD accent through scentUiAccent (dataset.row69scent), the ba69-shape canvas (FILL bands / SHRINK scale, dataset.row69verb) and the ba69-time line with its phase bar — and the touchFormState69 / touchFormScent69 / touchFormShape69 / touchFormTime69 / touchFormVoice69 / touchFormTouch69 play hooks expose the frames",
    g.includes("row69StepForm(now); // ROW69") &&
      g.indexOf("row69StepForm(now); // ROW69") > g.indexOf("row11StepPortrait(now); // ROW11") &&
      g.includes("function row69FormFire(reason, latched)") && g.includes("function row69FormContact(e)") &&
      g.includes("function row69StepForm(now)") && g.includes("function row69RenderForm(now)") && g.includes("function row69FormSound(a)") &&
      g.includes('mq.addEventListener("change", () => row69FormFire("media"))') &&
      g.includes('window.addEventListener("touchstart", row69FormContact, { capture: true, passive: true });') &&
      g.includes("sfx.impactSound(a.material, a.action, a.force, {})") &&
      g.includes("r69FormRows") && g.includes("r69TouchRows") &&
      g.includes("ba69-form") && g.includes("ba69-shape") && g.includes("ba69-time") && g.includes("ba69-phase") &&
      g.includes("row69scent") && g.includes("row69verb") && g.includes("scentUiAccent(scent.scentClass)") &&
      g.includes("touchFormState69: () => row69FormLast || null") &&
      g.includes("touchFormScent69: () => row69FormScentLast || null") &&
      g.includes("touchFormShape69: () => row69FormShapeLast || null") &&
      g.includes("touchFormTime69: () => row69FormTimeLast || null") &&
      g.includes("touchFormVoice69: () => row69FormVoiceLast || null") &&
      g.includes("touchFormTouch69: () => row69FormTouchLast || null"));

  pin("PIN-R69-G (GUARD): row 69's shipped Si leg stands as shipped and row 75 stands untouched — page3.html still gates #actionbar, #help and .notepad .key on (pointer: coarse) and on body.touch, still opens the phone block on (max-width: 680px), (pointer: coarse) with the console top sheet, still carries row 75's short-heights block on its own condition; game3.js still declares MOBILE_PANEL_Q with the stylesheet's string, the shipped touch latch still adds body.touch on the first touchstart, phoneUi131 still reads MOBILE_PANEL_Q, and M4B_ASSIGN[75] (row 75's grid form) still stands seam:null unedited — this row's legs read the form's conditions, never a forced or edited shipped seam",
    page.includes("  @media (pointer: coarse) { #actionbar { display: none !important; } }") &&
      page.includes("  body.touch #actionbar { display: none !important; }") &&
      page.includes("  @media (pointer: coarse) { #help { display: none !important; } }") &&
      page.includes("  body.touch #help { display: none !important; }") &&
      page.includes("  @media (pointer: coarse) { .notepad .key { display: none; } }") &&
      page.includes("  body.touch .notepad .key { display: none; }") &&
      page.includes("  @media (max-width: 680px), (pointer: coarse) {\n    #nfconsole { left: 6px; right: 6px; width: auto; top: 6px; z-index: 40; }") &&
      page.includes("  @media (max-width: 680px) and (max-height: 560px), (pointer: coarse) and (max-height: 560px) {") &&
      g.includes('const MOBILE_PANEL_Q = "(max-width: 680px), (pointer: coarse)";') &&
      g.includes('window.addEventListener("touchstart", () => {\n  document.body.classList.add("touch");\n}, { capture: true, once: true });') &&
      g.includes("function phoneUi131() {\n  return typeof window !== \"undefined\" &&\n    !!window.matchMedia && window.matchMedia(MOBILE_PANEL_Q).matches;") &&
      g.includes('75:  { fam: "M4B-F6", feature: "F-GAME-119 landscape + viewport grid", seam: null,'));

  return { pins };
}
