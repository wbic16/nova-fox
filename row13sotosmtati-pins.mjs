// ROW13SOTOSMTATI (EE 4193): PIN-R13-* — X-factor game
// surfaces (row 13): the missing sound (So), touch->sound
// (To), smell->colour (Sm), taste->shape (Ta) and TIME (Ti)
// legs, pre-registered.
// runRow13SoToSmTaTi(gameUrl) reads one tree's game3.js
// (+ its world.js and xfactor.js beside it) and returns
// { pins: [...] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the base this item builds on).
// On demo368 every leg pin (0-6) must FAIL by name and the
// GUARD must PASS.
import { readFileSync } from "node:fs";

const fnv = (s) => { let h = 0x811c9dc5; for (let i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 0x01000193) >>> 0; } return h; };

export async function runRow13SoToSmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const xf = readFileSync(new URL("./xfactor.js", gameUrl), "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function m4Resolve");
    if (i >= 0 && j > i) IMP = new Function("WHISTLE_SEMITONES", "whistleNoteHz", g.slice(i, j) + "; return { impactRecipe };")(W.WHISTLE_SEMITONES, W.whistleNoteHz);
  } catch (err) { IMP = null; }

  let P = null;
  const pure = block("// ROW13SOTOSMTATI-BEGIN", "// ROW13SOTOSMTATI-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "scentSurfaceClass", "SCENT_CLASSES", "impactRecipe",
        pure + "\nreturn { ROW13_SOTOSMTATI, ROW13_TICK_MS, ROW13_TOUCH, ROW13_SEAMS, row13XFactorScentClass, row13XFactorHex, row13XFactorGranted, row13XFactorShapeFrame, row13XFactorVoice, row13TouchResolve, row13Touch, row13XFactorApplication, row13XFactorRecord, row13XFactorTimeFrame };")(
        H.shapeRecipe, W.scentSurfaceClass, W.SCENT_CLASSES, IMP.impactRecipe);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW13SOTOSMTATI-BEGIN");
  pin("PIN-R13-0: game3.js carries the ROW13SOTOSMTATI block in the carrier region (after ROW10SMTATI-END, before stepGrains — outside the Q4/Q5 blocks); its record names row 13, legs So+To+Sm+Ta+Ti, and the x-factor surface's own sites (the copy line, the Word line, the multiplier's application)",
    !!P && bi > g.indexOf("// ROW10SMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW13_SOTOSMTATI.row === 13 && P.ROW13_SOTOSMTATI.legs === "So+To+Sm+Ta+Ti" &&
      /xCopyLineNow/.test(P.ROW13_SOTOSMTATI.site) && /Word line/.test(P.ROW13_SOTOSMTATI.site) && /xCreditMultiplier/.test(P.ROW13_SOTOSMTATI.site));

  // So: the grant's own figure on the Sm class's pitch.
  let so = false, soNote = "";
  if (P) {
    const root = W.scentPadHz("S-METAL");
    const beat2 = P.row13XFactorVoice("beat", 2, root);
    const beat1 = P.row13XFactorVoice("beat", 1, root);
    const st1 = P.row13XFactorVoice("standing", 1, root);
    const st2 = P.row13XFactorVoice("standing", 2, root);
    const hz = (v) => v.map((n) => Math.round(n.hz * 1000) / 1000).join(",");
    so = Number.isFinite(root) && root > 0 &&
      !!beat2 && beat2.length === 4 && hz(beat2) === [1, 1.5, 2, 3].map((r) => Math.round(root * r * 1000) / 1000).join(",") &&
      !!beat1 && beat1.length === 3 && !!st1 && st1.length === 2 && !!st2 && st2.length === 3 &&
      beat2.every((n, i) => Math.abs(n.delay - i * 0.11) < 1e-12) &&
      P.row13XFactorVoice(null, 2, root) === null && P.row13XFactorVoice("beat", 2, 0) === null &&
      P.row13XFactorVoice("no-match", 2, root) === null &&
      g.includes("const notes = row13XFactorVoice(facts.welcomeState, facts.multiplier, typeof scentPadHz === \"function\" ? scentPadHz(frame.scentClass) : null);") &&
      g.includes("for (const n of notes) sfx.tone(n.hz, { type: \"sine\", peak: n.peak, decay: n.decay, delay: n.delay });") &&
      g.includes("  row13StepXFactor(now); // ROW13 (EE 4193)") &&
      g.includes("if (row13XFactorGranted(xCopyLineNow())) return row13XFactorFire(\"grant\");");
    soNote = beat2 ? `root ${root.toFixed(2)} beat2 ${hz(beat2)}` : "no voice";
  }
  pin("PIN-R13-1: the So leg is the grant's own sound at the surface's own event: row13XFactorVoice sounds a rising figure on the Sm class's pitch (scentPadHz('S-METAL')) — root+fifth on every granted login, the octave added on the granting login ('beat'), the twelfth added at multiplier 2 — played through sfx.tone by row13XFactorFire('grant') when row13StepXFactor (in animate()) sees xCopyLineNow() turn present; a non-grant welcome state or a bad pitch resolves null", so, soNote);

  // To: the row's own contact record, never a forced M4/M4B seam.
  let to = false, toNote = "";
  if (P && IMP) {
    const a = P.row13TouchResolve("word"), b = P.row13TouchResolve("accrue"), c = P.row13TouchResolve("draw");
    const ref = IMP.impactRecipe("M4", "A4", 0.4, {});
    const acc = P.row13XFactorApplication("accrue", 2, { tokensSpewed: 3, creditsMinted: 1 });
    const acc0 = P.row13XFactorApplication("accrue", 2, { tokensSpewed: 3, creditsMinted: 0 });
    const drw = P.row13XFactorApplication("draw", 2, { already: false, won: true, credits: 2 });
    to = P.ROW13_TOUCH.row === 13 && P.ROW13_TOUCH.material === "M4" && P.ROW13_TOUCH.action === "A4" && P.ROW13_TOUCH.force === 0.4 &&
      !!a && !!b && !!c && !!ref && JSON.stringify(a.recipe) === JSON.stringify(ref) && a.site === "word" &&
      P.row13TouchResolve("grant") === null && P.row13TouchResolve(null) === null &&
      P.row13Touch("word") === null && P.ROW13_SEAMS[13] === 1 &&
      !!acc && acc.renew === true && acc.touch === true && !!acc0 && acc0.renew === true && acc0.touch === false &&
      !!drw && drw.touch === true &&
      P.row13XFactorApplication("accrue", 1, { tokensSpewed: 3, creditsMinted: 1 }) === null &&
      P.row13XFactorApplication("accrue", 2, { tokensSpewed: 0, creditsMinted: 0 }) === null &&
      P.row13XFactorApplication("draw", 2, { already: true, won: true, credits: 2 }) === null &&
      P.row13XFactorApplication("draw", 2, { won: false, credits: 0 }) === null &&
      g.includes("  row13XFactorApply(\"accrue\", minted); // ROW13 (EE 4193)") &&
      g.includes("    row13XFactorApply(\"draw\", prize); // ROW13 (EE 4193)") &&
      g.includes("    row13DecorateBoard(bsEl); // ROW13 (EE 4193)") &&
      g.includes("if (!row13XFactorWordShown) { row13XFactorWordShown = true; row13Touch(\"word\"); }") &&
      g.includes("if (frame && a.touch) row13Touch(source);");
    toNote = a ? `M4/A4/0.4 recipe ${!!a.recipe} seams ${P.ROW13_SEAMS[13]}` : "no touch";
  }
  pin("PIN-R13-2: the To leg is the row's own contact in the shipped impact vocabulary (the ROW7_TOUCH precedent): ROW13_TOUCH = M4 metal / A4 placement / 0.4 resolves impactRecipe(M4, A4, 0.4) at the surface's own sites — the board's Word line presented (row13DecorateBoard, called from renderBoard) and a multiplied whole credit or multiplied prize landing (row13XFactorApply from ecoTick's accrue answer and the daily prize draw) — with an unknown site null and an unmultiplied answer never an application", to, toNote);

  // Sm: the grant's subject is credit.
  let sm = false, smNote = "";
  if (P) {
    const f = P.row13XFactorShapeFrame({ copyLine: "Yours — a gift of the wavefront.", multiplier: 2 });
    sm = P.row13XFactorScentClass() === "S-METAL" && P.row13XFactorScentClass() === W.scentSurfaceClass("credit") &&
      P.row13XFactorHex() === W.SCENT_CLASSES["S-METAL"].hex && !W.SCENT_CLASSES["S-METAL"].state &&
      !!f && f.scentClass === "S-METAL" && f.hex === W.SCENT_CLASSES["S-METAL"].hex &&
      P.row13XFactorShapeFrame({ copyLine: "", multiplier: 2 }) === null &&
      g.includes("const ROW13_SURFACE = \"credit\";") &&
      g.includes("wordRow.dataset.row13scent = frame.scentClass;") && g.includes("el.dataset.row13scent = frame.scentClass;");
    smNote = `cls ${P.row13XFactorScentClass()} hex ${P.row13XFactorHex()}`;
  }
  pin("PIN-R13-3: the Sm leg is the grant's own GROK-1B class: the grant's only play effect is the credit multiplier, and scentSurfaceClass('credit') = S-METAL — the same class the credit floaters wear — with the hex from SCENT_CLASSES itself (state-marked classes refused, no hand hex, no new surface row); the Word line and the #topleft panel wear it (dataset.row13scent); a session with no copy line (no grant) resolves null", sm, smNote);

  // Ta: the multiplier's own shape.
  let ta = false, taNote = "";
  if (P && H) {
    const a = P.row13XFactorShapeFrame({ copyLine: "Yours", multiplier: 2 });
    const b = P.row13XFactorShapeFrame({ copyLine: "Yours", multiplier: 1 });
    const rec = H.shapeRecipe("credit", { twelfths: 12 });
    ta = !!a && !!b && !!rec && a.multiplier === 2 && a.twelfths === 12 && a.fill === 1 &&
      b.multiplier === 1 && b.twelfths === 6 && Math.abs(b.fill - 0.5) < 1e-12 &&
      a.family === "ANGULAR" && a.family === rec.family && a.primitive === "shield-hex" && a.primitive === rec.primitive &&
      a.verb === "FILL" && a.filledSegments === a.twelfths && a.segments === 12 &&
      P.row13XFactorShapeFrame(null) === null && P.row13XFactorShapeFrame({}) === null &&
      P.row13XFactorShapeFrame({ multiplier: 2 }) === null;
    taNote = a ? `x2 tw ${a.twelfths} x1 tw ${b && b.twelfths} fam ${a.family}` : "no frame";
  }
  pin("PIN-R13-4: the Ta frame is the surface's own quantity, the read-back multiplier, and its shape resolves through the M6 resolver itself: row13XFactorShapeFrame keys shapeRecipe('credit', {twelfths}) — family ANGULAR, primitive shield-hex, verb FILL — at six twelfths per multiple (x2 = 12, full; x1 = 6, half); no grant resolves null", ta, taNote);

  // Ti: the grant's own session record.
  let ti = false, tiNote = "";
  if (P) {
    const eeOf = (ms) => 4000 + Math.floor(ms / 1000);
    const r0 = P.row13XFactorRecord(null, 5000, "grant");
    const rAgain = r0 ? P.row13XFactorRecord(r0, 7000, "grant") : null;
    const r1 = r0 ? P.row13XFactorRecord(r0, 9000, "accrue") : null;
    const r2 = r1 ? P.row13XFactorRecord(r1, 11000, "draw") : null;
    const t = r2 ? P.row13XFactorTimeFrame(r2, 17000, eeOf) : null;
    ti = P.ROW13_TICK_MS === 12000 &&
      !!r0 && r0.openedAt === 5000 && r0.applications === 0 && r0.renewAt === 5000 && r0.source === "grant" &&
      rAgain === r0 &&
      !!r1 && r1.openedAt === 5000 && r1.applications === 1 && r1.renewAt === 9000 && r1.source === "accrue" &&
      !!r2 && r2.applications === 2 && r2.source === "draw" &&
      !!t && t.openedEE === 4005 && t.ageS === 12 && t.applications === 2 && t.source === "draw" &&
      Math.abs(t.phase - 0.5) < 1e-12 && t.nextS === 6 && t.seamMs === 12000 &&
      P.row13XFactorRecord(null, 9000, "accrue") === null && P.row13XFactorRecord(null, 0, "grant") === null &&
      P.row13XFactorRecord(r0, 9000, "nope") === null &&
      P.row13XFactorTimeFrame(null, 100, eeOf) === null && P.row13XFactorTimeFrame(r0, 4000, eeOf) === null;
    tiNote = t ? `age ${t.ageS} phase ${t.phase} ee ${t.openedEE} apps ${t.applications}` : "no time frame";
  }
  pin("PIN-R13-5: the Ti leg is the grant's own session record (the 12 s toast is not the carrier): row13XFactorRecord opens at the granted read-back's landing (once per boot), renews at each multiplier application (accrual / draw: applications count, renewAt and source move, openedAt stands), and never opens from an application alone; row13XFactorTimeFrame reads it against the live epoch clock — opening EE, age, applications, last source, and a phase filling across ROW13_TICK_MS 12000 (DERIVED: the welcome beat's toast window); invalid records resolve null", ti, tiNote);

  pin("PIN-R13-6: the frames are DRAWN and HEARD on the surface, never data-only: row13RenderXFactor draws the ba2-13 glyph and the ba2-13-time line into #topleft (dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass, fill height = the FILL measure, fill in the class accent through scentUiAccent), row13DecorateBoard rules the Word line in the class accent and sets the ba2-13-word-glyph beside it, row13StepXFactor ages the time line every frame, and the xfactorShape13 / xfactorTime13 / xfactorVoice13 / xfactorTouch13 play hooks expose the frames",
    g.includes("function row13RenderXFactor(frame, time)") && g.includes("function row13DecorateBoard(bsEl)") &&
      g.includes("function row13XFactorFire(source)") && g.includes("function row13XFactorApply(source, facts)") &&
      g.includes("function row13StepXFactor(now)") &&
      g.includes("\"ba2-13-glyph\"") && g.includes("ba2-13-time") && g.includes("\"ba2-13-word-glyph\"") &&
      g.includes("const acc = typeof scentUiAccent === \"function\" ? scentUiAccent(frame.scentClass) : null;") &&
      g.includes("xfactorShape13: () => row13XFactorShapeLast || null") &&
      g.includes("xfactorTime13: () => row13XFactorTimeLast || null") &&
      g.includes("xfactorVoice13: () => row13XFactorVoiceLast || null") &&
      g.includes("xfactorTouch13: () => row13XFactorTouchLast || null"));

  const xs = block("// X-SURFACES-BEGIN", "// X-SURFACES-END");
  pin("PIN-R13-G (GUARD): row 13's shipped surface stands as shipped — the gateway answer flow (the X-SURFACES block: xFactorLogin, the toast, xCreditMultiplier, xCopyLineNow) and xfactor.js (parseXFactorAnswer / applyXFactorAnswer) are byte-identical (fnv pins), M4_ROWS[13] and M4B_ASSIGN[13] still stand null with their recorded whys, the board still pushes the Word line, ecoTick still accrues through xCreditMultiplier and the daily prize still draws through it, and the boot chain still calls xFactorLogin — this row's legs ride those events, never an edited shipped seam",
    !!xs && fnv(xs) === 4223049542 && xs.length === 3967 && fnv(xf) === 892056953 && xf.length === 7123 &&
      g.includes('  13: { fam: "M4-F6", feature: "X-factor game surfaces", seam: null, why: "design-named weak: no surface contact event" },') &&
      g.includes('  13:  { fam: "M4B-F6", feature: "X-factor game surfaces", seam: null, why: "the surface is a network answer rendered as a toast (xFactorLogin); no hand contact point exists, and the grant\'s arrival is row 9\'s seam" },') &&
      g.includes('    if (xCopyLineNow()) lines.push(["Word", xCopyLineNow()]);') &&
      g.includes("  const minted = accrue(eco, elapsed, xCreditMultiplier());") &&
      g.includes("    const prize = dailyPrizeDraw(eco, playerName, todayStr(), xCreditMultiplier());") &&
      g.includes("backendProbe().then(() => backendFlush()).then(() => presentLicenseKey()).then(() => xFactorLogin()).then(() => maybeShowAuthPrompt()).then(trailDone, trailDone);"));

  return { pins };
}
