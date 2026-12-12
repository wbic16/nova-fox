// ROW11TOSMTI (EE 4193): PIN-R11-* — G-12 portraits (row 11):
// the missing touch->sound (To), smell->colour (Sm) and
// TIME (Ti) legs, pre-registered. Ta stands as shipped
// (per-kind silhouettes) and is guard-pinned, never re-booked.
// runRow11ToSmTi(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [...] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the base this item builds on).
// On demo368 every leg pin (0-4) must FAIL by name and the
// GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow11ToSmTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let MF = null;
  try {
    const i = g.indexOf("const IMPACT_KIND_MATERIAL");
    const j = g.indexOf("function materialForBlockName");
    if (i >= 0 && j > i) MF = new Function(g.slice(i, j) + "; return { materialForKind };")().materialForKind;
  } catch (err) { MF = null; }

  let P = null;
  const pure = block("// ROW11TOSMTI-BEGIN", "// ROW11TOSMTI-END");
  if (pure && MF) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "materialForKind",
        pure + "\nreturn { ROW11_TOSMTI, ROW11_TICK_MS, ROW11_TOUCH, row11PortraitScentClass, row11PortraitHex, row11PortraitTouchResolve, row11PortraitTimeFrame, row11PortraitRecord };")(
        W.scentClassFor, W.SCENT_CLASSES, MF);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW11TOSMTI-BEGIN");
  pin("PIN-R11-0: game3.js carries the ROW11TOSMTI block in the carrier region (after ROW10SMTATI-END, before stepGrains — outside the Q4/Q5 blocks); its record names row 11, legs To+Sm+Ti, and the G-12 portrait / startIntro site",
    !!P && bi > g.indexOf("// ROW10SMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW11_TOSMTI.row === 11 && P.ROW11_TOSMTI.legs === "To+Sm+Ti" &&
      /portrait/i.test(P.ROW11_TOSMTI.site) && /startIntro/i.test(P.ROW11_TOSMTI.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row11PortraitScentClass("guardian") === "S-METAL" &&
      P.row11PortraitScentClass("guardian") === W.scentClassFor("guardian") &&
      P.row11PortraitHex("guardian") === W.SCENT_CLASSES["S-METAL"].hex &&
      P.row11PortraitScentClass("husk") === "S-EMBER" &&
      P.row11PortraitScentClass("wisp") === "S-COLD" &&
      P.row11PortraitScentClass("surface") === "S-SWEET" &&
      P.row11PortraitScentClass("NOPE") === null && P.row11PortraitScentClass(null) === null && P.row11PortraitHex("NOPE") === null;
    smNote = `guardian cls ${P.row11PortraitScentClass("guardian")} hex ${P.row11PortraitHex("guardian")}`;
  }
  pin("PIN-R11-1: the Sm leg is the portrait subject's own GROK-1B class: the monster whose intro portrait is shown resolves through scentClassFor (guardian = S-METAL, husk = S-EMBER, wisp = S-COLD, surface = S-SWEET) and row11PortraitHex takes the hex from SCENT_CLASSES itself (state-marked classes refused, no hand hex, no new kind-table row); an unknown subject resolves null", sm1, smNote);

  let to1 = false, toNote = "";
  if (P && MF) {
    const a = P.row11PortraitTouchResolve("guardian");
    const b = P.row11PortraitTouchResolve("bouncer");
    const c = P.row11PortraitTouchResolve("moss");
    to1 = !!a && !!b && !!c &&
      a.material === MF("guardian") && a.material === "M1" &&
      b.material === MF("bouncer") && b.material === "M4" &&
      c.material === MF("moss") && c.material === "M6" &&
      a.action === "A4" && a.force === 0.4 && a.row === "11" && a.kind === "guardian" &&
      P.ROW11_TOUCH.action === "A4" && P.ROW11_TOUCH.force === 0.4 &&
      P.row11PortraitTouchResolve("NOPE") === null && P.row11PortraitTouchResolve(null) === null && P.row11PortraitTouchResolve("") === null;
    toNote = a ? `guardian mat ${a.material} act ${a.action} f ${a.force}` : "no touch";
  }
  pin("PIN-R11-2: the To leg is the portrait showing's own impact, purely resolved: row11PortraitTouchResolve(kind) takes the subject's OWN material through the shipped materialForKind (guardian = M1, bouncer = M4 spring-metal, moss = M6 earth — never a hand pitch), with the DERIVED placement action A4 at force 0.4 (ROW11_TOUCH: the portrait is placed on its card at the showing); an unknown subject resolves null", to1, toNote);

  let ti1 = false, tiNote = "";
  if (P) {
    const eeOf = (ms) => 4000 + Math.floor(ms / 1000);
    const t = P.row11PortraitTimeFrame(1000, 2, 11000, 12150, eeOf);
    const r1 = P.row11PortraitRecord(null, 0, null, 5000);
    const r2 = r1 ? P.row11PortraitRecord(r1.openedAt, r1.showings, r1.shownAt, 9000) : null;
    ti1 = P.ROW11_TICK_MS === 2100 && !!t &&
      t.openedEE === 4001 && t.ageS === 11 && t.showings === 2 &&
      Math.abs(t.phase - 1150 / 2100) < 1e-12 && t.nextS === 1 && t.seamMs === 2100 &&
      !!r1 && r1.openedAt === 5000 && r1.showings === 1 && r1.shownAt === 5000 &&
      !!r2 && r2.openedAt === 5000 && r2.showings === 2 && r2.shownAt === 9000 &&
      P.row11PortraitTimeFrame(0, 1, 0, 100, eeOf) === null &&
      P.row11PortraitTimeFrame(5000, 1, 5000, 4000, eeOf) === null &&
      P.row11PortraitRecord(null, 0, null, 0) === null;
    tiNote = t ? `age ${t.ageS} phase ${t.phase} ee ${t.openedEE}` : "no time frame";
  }
  pin("PIN-R11-3: the Ti leg is the portrait showings' own session record: row11PortraitRecord opens the record at the first portrait showing and renews it at each later showing (openedAt stands, showings count, shownAt moves); row11PortraitTimeFrame reads that record against the live epoch clock — opening EE named, age in seconds, showing count, and a phase filling across ROW11_TICK_MS 2100 (DERIVED: startIntro's own card window — state.introUntil = now + 2100, the card's 2.1 s animation and its 2100 ms setTimeout) since the last showing began; invalid records resolve null", ti1, tiNote);

  pin("PIN-R11-4: the legs are DRAWN and SOUNDED on the portrait showing's own surface, never data-only and never per frame: row11PortraitFire (the ROW11-RUNTIME block) fires in startIntro on the line after the shipped sfx.uiSound('preview') line, beside the drawPortraitFor call that shows the portrait; it sounds the touch once per showing through row11PortraitTouch (counted in sfx.stats.r11TouchRows) and row11RenderPortrait draws the ba11-scent bar and the ba11-time line into #introcard (the card's dataset.row11scent naming the class, the bar wearing the subject class's own accent through scentUiAccent, the time line's phase bar across the card window), row11StepPortrait rides animate() beside row10StepPortal only to age the standing time line, and the portraitScent11 / portraitTime11 / portraitTouch11 play hooks expose the frames",
    g.includes("row11PortraitFire(kind, performance.now()); // ROW11") &&
      g.includes("function row11PortraitFire(kind, now)") && g.includes("function row11StepPortrait(now)") &&
      g.includes("function row11RenderPortrait(scent, time)") && g.includes("function row11PortraitTouch(key)") &&
      g.includes("r11TouchRows") &&
      g.includes("ba11-scent") && g.includes("ba11-time") && g.includes("row11scent") &&
      g.includes("portraitScent11: () => row11PortraitScentLast || null") &&
      g.includes("portraitTime11: () => row11PortraitTimeLast || null") &&
      g.includes("portraitTouch11: () => row11PortraitTouchLast || null"));

  pin("PIN-R11-G (GUARD): row 11's shipped legs stand as shipped — drawPortraitFor still renders the fox, Joy and monster portraits, startIntro still shows the intro portrait through drawPortraitFor(introKindKey(kind), ic, { heartOpacity: 0.16 }) and sounds sfx.uiSound('preview', { value: 0.16 }) on that line, the per-kind silhouettes still stand authored in the 72x72 box through _portraitBody / _portraitPoly / _portraitStuds (the census-credited Ta leg, standing, never re-booked by this item), M4_ROWS[11] and M4B_ASSIGN[11] still stand seam:null unedited, and startIntro still sets state.introUntil = performance.now() + 2100 — this row's new legs ride the same showing in startIntro, never a forced or edited shipped seam",
    g.includes("function drawPortraitFor(who, canvas, opts)") &&
      g.includes('if (ic) drawPortraitFor(introKindKey(kind), ic, { heartOpacity: 0.16 });') &&
      g.includes('if (ic) sfx.uiSound("preview", { value: 0.16 });') &&
      g.includes("function _portraitBody(g, x, y, w, h, fill, stroke)") &&
      g.includes("function _portraitPoly(g, pts, fill)") &&
      g.includes("function _portraitStuds(g, list, fill, stroke)") &&
      g.includes('11: { fam: "M4-F6", feature: "G-12 portraits", seam: null, why: "design-named weak: no portrait selection event" }') &&
      g.includes('11:  { fam: "M4B-F6", feature: "G-12 portraits", seam: null, why: "portraits are canvases drawn by drawPortraitFor; no click/selection listener exists on #portrait, #intro-portrait, #banter-portrait or #joy-portrait" }') &&
      g.includes("state.introUntil = performance.now() + 2100;"));

  return { pins };
}
