// ROW123TOSMTATI (EE 4751): PIN-R123-* — Graphics #8, the video
// tuning surface (row 123): the tuning act's executed touch (To),
// scent (Sm), shape (Ta) and time (Ti), pre-registered.
// runRow123(gameUrl) reads one tree's game3.js (+ world.js) and
// returns { pins }. On pristine demo368 every leg pin (0-3) must
// FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow123(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = i >= 0 ? g.indexOf(b, i + a.length) : -1; return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null, Q2 = null, VT = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  try {
    const q = block("// Q2-IMPACT-BEGIN", "// Q2-IMPACT-END");
    if (q) Q2 = new Function("whistleNoteHz", "WHISTLE_SEMITONES", "WHISTLE_BASE_HZ", q + "; return { materialForBlockName, M4_ROWS, m4Resolve };")(() => 440, [0], 440);
  } catch (err) { Q2 = null; }
  try { const v = block("const VIDEO_TUNING = {", "function clampVideoValue("); if (v) VT = new Function(v + "; return VIDEO_TUNING;")(); } catch (err) { VT = null; }
  let P = null;
  const pure = block("// ROW123TOSMTATI-BEGIN", "// ROW123TOSMTATI-END");
  if (pure && H && VT) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "VIDEO_TUNING",
        pure + "\nreturn { ROW123_TOSMTATI, ROW123_BLOCK, ROW123_STAGES, ROW123_STAGE_MS, ROW123_HOLD_STAGES, ROW123_SHOW_MS, row123ScentClass, row123TuneFrame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, VT);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW123TOSMTATI-BEGIN");
  pin("PIN-R123-0: game3.js carries the ROW123TOSMTATI block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 123, legs To+Sm+Ta+Ti, and the VIDEO_TUNING slider site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW123_TOSMTATI.row === 123 && P.ROW123_TOSMTATI.legs === "To+Sm+Ta+Ti" && /VIDEO_TUNING/.test(P.ROW123_TOSMTATI.site));

  // To: the call EXECUTES -- no m4Touch(123 survives after a "//" on any line, and every slider handler calls row123Tune.
  const handlers = ["vid-fov", "vid-fog", "vid-bright", "vid-stars", "vid-sky", "vid-galaxy", "vid-bob"];
  const next = { "vid-fov": '$("vid-fog")', "vid-fog": '$("vid-bright")', "vid-bright": '$("vid-stars")', "vid-stars": '$("vid-sky")', "vid-sky": '$("vid-galaxy")', "vid-galaxy": '$("vid-galaxy").addEventListener("change"', "vid-bob": '$("video-reset")' };
  const keys = { "vid-fov": "fov", "vid-fog": "fogScale", "vid-bright": "brightness", "vid-stars": "starDensity", "vid-sky": "skyBrightness", "vid-galaxy": "galaxyDensity", "vid-bob": "bobScale" };
  const deadLeft = g.split("\n").some((l) => { const c = l.indexOf("//"); return c > 0 && l.slice(0, c).trim() !== "" && l.slice(c).includes("m4Touch(123"); }); // a code line whose trailing comment holds the call (the census's dead-code defect)
  const wired = handlers.every((h) => { const s = block(`$("${h}").addEventListener("input"`, next[h]); return !!s && s.includes(`row123Tune("${keys[h]}", SETTINGS.${keys[h]});`); });
  const tuneBody = block("function row123Tune(key, value) {", "function row123StepTune(");
  let to = false, toNote = "";
  if (Q2) {
    const rec = Q2.M4_ROWS["123"], r = Q2.m4Resolve(123, {});
    to = !deadLeft && wired && !!tuneBody && /^\s*m4Touch\(123, \{\}\);/m.test(tuneBody) &&
      !!rec && !!rec.seam && rec.mat === "blockname:GLASS" && rec.action === "A4" && !!r && r.material === "M5" && r.material === Q2.materialForBlockName("GLASS");
    toNote = `dead ${deadLeft} wired ${wired} ${r && r.material}/${r && r.action}`;
  }
  pin("PIN-R123-1: the To leg EXECUTES — no code line carries m4Touch(123 in its trailing comment (the census's dead-code defect); every one of the seven slider input handlers calls row123Tune(key, SETTINGS.key) after the clamp, and row123Tune runs m4Touch(123, {}) as code: the seamed record A4 on blockname:GLASS -> M5", to, toNote);

  let smtati = false, sNote = "";
  if (P && H && VT) {
    const rec = H.shapeRecipe("credit", { twelfths: 6 });
    const mid = P.row123TuneFrame("fov", 80, null, 0), a = P.row123TuneFrame("fov", 110, 0.5, 0), b = P.row123TuneFrame("fov", 110, 0.5, 600),
      c = P.row123TuneFrame("fov", 110, 0.5, 1200), d = P.row123TuneFrame("fov", 110, 0.5, 2000), st = P.row123TuneFrame("starDensity", 0.25, null, 0);
    smtati = P.ROW123_BLOCK === "GLASS" && P.row123ScentClass() === "S-COLD" && P.row123ScentClass() === W.scentClassForBlock("GLASS") &&
      !W.SCENT_CLASSES["S-COLD"].state && P.ROW123_STAGES === 12 && P.ROW123_STAGE_MS === 100 && P.ROW123_HOLD_STAGES === 8 && P.ROW123_SHOW_MS === 2000 &&
      !!mid && mid.twelfths === 6 && mid.position === 0.5 && mid.verb === "FILL" && mid.family === "ANGULAR" && mid.family === rec.family && mid.primitive === "shield-hex" &&
      mid.hex === W.SCENT_CLASSES["S-COLD"].hex && !!st && st.twelfths === 3 &&
      !!a && a.stage === 0 && a.shown === 0.5 && !!b && b.stage === 6 && Math.abs(b.shown - 0.75) < 1e-12 &&
      !!c && c.stage === 12 && c.shown === 1 && c.settled === true && c.done === false && !!d && d.done === true &&
      P.row123TuneFrame("nope", 1, null, 0) === null && P.row123TuneFrame("fov", NaN, null, 0) === null && P.row123TuneFrame("fov", 80, null, -1) === null;
    sNote = `mid ${mid && mid.twelfths} settle ${[a, b, c].map((x) => x && x.shown)}`;
  }
  pin("PIN-R123-2: Sm + Ta + Ti on the tuning act — the glass panel's class scentClassForBlock('GLASS') = S-COLD (hex from SCENT_CLASSES); the measure is the active slider's position across its own VIDEO_TUNING range in twelfths through shapeRecipe('credit') (ANGULAR shield-hex FILL: fov 80 of 50..110 = 6/12, stars 0.25 = 3/12); the mark settles from its last fill to the new one in twelve 100 ms stages of seen time, holds eight, done at 2000 ms; invalid input resolves null", smtati, sNote);

  pin("PIN-R123-3: the legs are DRAWN on the tuning panel, never data-only: row123StepTune(now, dt) rides animate() beside row69StepForm, adds the frame's own dt, and draws the tune123 mark in the active slider's own .setrow (S-COLD accent through scentUiAccent, fill = the settling measure, dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass/stage/key), removed when done; the tune123 hook exposes the frame",
    /row69StepForm\(now\);[^\n]*\n  row123StepTune\(now, dt\); \/\/ ROW123/.test(g) &&
      g.includes("row123Seen += Math.max(0, Number(dt) || 0) * 1000;") && g.includes("const rowEl = input ? input.parentNode : null;") &&
      g.includes("tune123-mark") && g.includes("tune123-fill") && g.includes("m.dataset.key = f.key;") &&
      g.includes("tune123: () => row123TuneLast || null"));

  pin("PIN-R123-G (GUARD): row 123's shipped legs stand — the seven slider handlers still preview in sound (sfx.uiSound('preview', {value})), still clamp into SETTINGS through clampVideoValue and still save; the VIDEO_TUNING table's ranges stand",
    handlers.every((h) => { const s = block(`$("${h}").addEventListener("input"`, next[h]); return !!s && s.includes('sfx.uiSound("preview", { value: Number(e.target.value) });') && s.includes(`SETTINGS.${keys[h]} = clampVideoValue("${keys[h]}"`) && s.includes("saveSettings()"); }) &&
      !!VT && VT.fov.min === 50 && VT.fov.max === 110 && VT.starDensity.max === 1 && VT.bobScale.max === 2);

  return { pins };
}
