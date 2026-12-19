// ROW46TOSMTA (EE 4739): PIN-R46-* — F-GAME-87 Joy hum cue (row 46): the
// missing touch->sound (To), smell->colour (Sm) and taste->shape (Ta) legs,
// pre-registered. runRow46ToSmTa(gameUrl) reads one tree's game3.js (+ its
// world.js beside it). test3.mjs runs it on this tree (every pin must pass)
// and on pristine demo368: there every leg pin (0-4) must FAIL by name and
// the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow46ToSmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null, IMP = null, P = null;
  try { const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END"); if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")(); } catch (e) { H = null; }
  try { const i = g.indexOf("const IMPACT_MATERIALS"), j = g.indexOf("function m4Resolve"); if (i >= 0 && j > i) IMP = new Function("WHISTLE_SEMITONES", "whistleNoteHz", g.slice(i, j) + "; return { impactRecipe, materialForBlockName, IMPACT_MATERIALS, IMPACT_ACTIONS };")(W.WHISTLE_SEMITONES, W.whistleNoteHz); } catch (e) { IMP = null; }
  const pure = block("// ROW46TOSMTA-BEGIN", "// ROW46TOSMTA-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "impactRecipe", "materialForBlockName", "scentClassForBlock", "SCENT_CLASSES",
        pure + "\nreturn { ROW46_TOSMTA, ROW46_RECORD_BLOCK, ROW46_NOTE_CAP, ROW46_TOUCH, row46HumMaterial, row46HumScentClass, row46HumHex, row46HumFrame, row46TouchResolve };")(
        H.shapeRecipe, IMP.impactRecipe, IMP.materialForBlockName, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (e) { P = null; }
  }

  const bi = g.indexOf("// ROW46TOSMTA-BEGIN");
  pin("PIN-R46-0: game3.js carries the ROW46TOSMTA block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 46, legs To+Sm+Ta and the humTick / hum cue site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW46_TOSMTA.row === 46 && P.ROW46_TOSMTA.legs === "To+Sm+Ta" && /humTick/.test(P.ROW46_TOSMTA.site));

  let sm = false, smNote = "";
  if (P && IMP) {
    sm = P.ROW46_RECORD_BLOCK === "CRYSTAL" && P.row46HumScentClass() === "S-GLIMMER" && P.row46HumScentClass() === W.scentClassForBlock("CRYSTAL") &&
      P.row46HumHex() === W.SCENT_CLASSES["S-GLIMMER"].hex && !W.SCENT_CLASSES["S-GLIMMER"].state &&
      P.row46HumMaterial() === "M8" && IMP.materialForBlockName("CRYSTAL") === "M8" && IMP.IMPACT_MATERIALS.M8.name === "glimmer" &&
      H.shapeRecipe("joy").primitive === "octahedron-torus";
    smNote = `cls ${P.row46HumScentClass()} mat ${P.row46HumMaterial()}`;
  }
  pin("PIN-R46-1: the Sm leg is the cue's own stuff through GROK-1B: Joy's recorded shape is the joy recipe's octahedron core (a crystal's form), so CRYSTAL -> scentClassForBlock = S-GLIMMER, hex from SCENT_CLASSES itself, never a state-marked class — and the touch reads the same stuff, materialForBlockName('CRYSTAL') = M8 glimmer (touch and smell agree)", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const f0 = P.row46HumFrame(0), f1 = P.row46HumFrame(1), f8 = P.row46HumFrame(8), f16 = P.row46HumFrame(16), f20 = P.row46HumFrame(20);
    const rec = H.shapeRecipe("joy");
    ta = !!f0 && !!f1 && !!f8 && !!f16 && !!f20 && f1.family === "ROUND" && f1.family === rec.family && f1.primitive === rec.primitive &&
      f1.verb === "FILL" && f0.twelfths === 0 && f1.twelfths === 1 && f8.twelfths === 6 && Math.abs(f8.fill - 0.5) < 1e-12 &&
      f16.twelfths === 12 && f16.fill === 1 && f20.twelfths === 12 && f20.notes === 16 && f8.scentClass === "S-GLIMMER" &&
      P.row46HumFrame(-1) === null && P.row46HumFrame("x") === null;
    taNote = `0 ${f0 && f0.twelfths} 1 ${f1 && f1.twelfths} 8 ${f8 && f8.twelfths} 16 ${f16 && f16.twelfths}`;
  }
  pin("PIN-R46-2: the Ta leg is Joy's own M6 recipe and GROK-1C's FILL on the episode's own measure: row46HumFrame(notes) resolves shapeRecipe('joy') — ROUND, octahedron-torus — filled in twelfths of the notes sung this episode over the episode cap (1 -> 1/12, 8 -> 6/12, 16 -> full, past the cap stays full); invalid input resolves null", ta, taNote);

  let to = false, toNote = "";
  if (P && IMP) {
    const a = P.row46TouchResolve();
    to = P.ROW46_NOTE_CAP === W.HUM_EPISODE_NOTE_CAP && !!a && a.material === "M8" && a.action === "A7" && a.force === 0.3 &&
      IMP.IMPACT_ACTIONS.A7.name === "pickup" && !!a.recipe && JSON.stringify(a.recipe) === JSON.stringify(IMP.impactRecipe("M8", "A7", 0.3, {}));
    toNote = a ? `${a.material}/${a.action}/${a.force}` : "none";
  }
  pin("PIN-R46-3: the To leg resolves through the shipped impact vocabulary at the row's own record: row46TouchResolve() = impactRecipe(M8 glimmer, A7 pickup, 0.3) — DERIVED, the lightest glimmer touch — and ROW46_NOTE_CAP equals world.js HUM_EPISODE_NOTE_CAP (16)", to, toNote);

  const rt = block("// ROW46-RUNTIME-BEGIN", "// ROW46-RUNTIME-END") || "";
  let run = false, runNote = "no runtime";
  if (P && rt) {
    try {
      const calls = [];
      const sfx = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
      const mk = (tag) => { const e = { tag, children: [], dataset: {}, style: {}, className: "", textContent: "", parentNode: null,
        appendChild(c) { this.children.push(c); c.parentNode = this; return c; },
        querySelector(sel) { const cls = sel.slice(1); const walk = (n) => { for (const c of n.children) { if (c.className === cls) return c; const r = walk(c); if (r) return r; } return null; }; return walk(this); } };
        Object.defineProperty(e.style, "cssText", { set() {}, get() { return ""; } }); return e; };
      const bar = mk("div");
      const env = { humEpisodeActive: false, humSilenced: false, humEpisodeNotes: 0 };
      const R = new Function("row46TouchResolve", "row46HumFrame", "scentUiAccent", "sfx", "document", "$", "env",
        "var humEpisodeActive, humSilenced, humEpisodeNotes; const sync = () => { humEpisodeActive = env.humEpisodeActive; humSilenced = env.humSilenced; humEpisodeNotes = env.humEpisodeNotes; };\n" +
        rt + "\nreturn { touch: row46HumTouch, step: (n) => { sync(); return row46StepHum(n); }, last: () => row46HumLast };")(
        P.row46TouchResolve, P.row46HumFrame, W.scentUiAccent, sfx, { createElement: mk }, (id) => (id === "bottombar" ? bar : null), env);
      R.step(0);
      const quiet = bar.children.length === 0 || bar.children[0].style.display === "none";
      R.touch();
      const touched = calls.length === 1 && JSON.stringify(calls[0]) === JSON.stringify(["M8", "A7", 0.3, {}]) && sfx.stats.r46TouchRows["46"] === 1;
      env.humEpisodeActive = true; env.humEpisodeNotes = 8;
      R.step(1);
      const el = bar.children[0], gl = el && el.querySelector(".ba2-46-glyph"), fl = gl && gl.querySelector(".ba2-46-fill");
      const acc = W.scentUiAccent("S-GLIMMER");
      const drawn = !!el && el.style.display === "flex" && el.dataset.row46scent === "S-GLIMMER" && gl.dataset.shapeFamily === "ROUND" &&
        gl.dataset.shapeVerb === "FILL" && gl.dataset.twelfths === "6" && fl.style.height === "50%" && fl.style.background === acc &&
        el.querySelector(".ba2-46-line").textContent.includes("8/16") && R.last().twelfths === 6;
      env.humEpisodeNotes = 16; R.step(2);
      const full = fl.style.height === "100%";
      env.humSilenced = true; R.step(3);
      const hushed = el.style.display === "none" && R.last() === null && bar.children.length === 1;
      run = quiet && touched && drawn && full && hushed;
      runNote = JSON.stringify({ quiet, touched, drawn, full, hushed });
    } catch (e) { run = false; runNote = String(e && e.message); }
  }
  pin("PIN-R46-4: wired and drawn on the cue's own surface, never data-only: humTick calls row46HumTouch on the line after the shipped humTone line only at the episode's first note; row46StepHum rides animate(); the humCue46 hook exposes both frames; run with stubs, the real runtime is quiet at rest, the touch sounds [M8, A7, 0.3] counted in sfx.stats.r46TouchRows, a sounding episode at 8 notes draws the ROUND ba2-46 mark in #bottombar half-filled in S-GLIMMER (scentUiAccent) with 'Joy hums · 8/16', it stands full at 16, and a hush hides it",
    run &&
      /    sfx\.humTone\(humNoteHz\(humNoteStep\+\+\)[^\n]*\n    if \(humEpisodeNotes === 0\) row46HumTouch\(\); \/\/ ROW46/.test(g) &&
      /  row46StepHum\(now\); \/\/ ROW46/.test(g) && g.includes("humCue46: () => ({ shape: row46HumLast || null, touch: row46TouchLast || null })"), runNote);

  pin("PIN-R46-G (GUARD): row 46's shipped legs stand as shipped — humTick still sounds sfx.humTone(humNoteHz(...)) and the BEAT-dance cue, the 'Joy is humming along' toast stands, and M4_ROWS[46] / M4B_ASSIGN[46] still record seam:null (this row's touch rides its own record, never a forced M4 seam)",
    g.includes("sfx.humTone(humNoteHz(humNoteStep++), { peak: 0.06, decay: Math.max(0.25, sched.noteLengthMs / 1000) });") &&
      g.includes('playBeat("BEAT-dance");') && g.includes("Joy is humming along with you, Fox") &&
      g.includes('46: { fam: "M4-F4", feature: "F-GAME-87 Joy hum cue", seam: null') &&
      g.includes('46:  { fam: "M4B-F4", feature: "F-GAME-87 Joy hum cue", seam: null'));
  return { pins };
}
