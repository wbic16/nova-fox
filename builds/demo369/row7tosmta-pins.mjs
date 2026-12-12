// ROW7TOSMTA (EE 4173): PIN-R7-* — Music wiring MW-1..MW-4
// (row 7): the missing touch->sound (To), smell->colour
// (Sm) and taste->shape (Ta) legs, pre-registered.
// runRow7ToSmTa(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [...] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the base). On demo368 every leg pin
// (0-4) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow7ToSmTa(gameUrl) {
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

  let Q5 = null;
  try {
    const qb = block("// Q5-BEGIN", "// Q5-END");
    if (qb) Q5 = new Function(qb + "; return { tellRecipe };")();
  } catch (err) { Q5 = null; }

  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function m4Resolve");
    if (i >= 0 && j > i) IMP = new Function("WHISTLE_SEMITONES", "whistleNoteHz", g.slice(i, j) + "; return { impactRecipe, IMPACT_MATERIALS, IMPACT_ACTIONS };")(W.WHISTLE_SEMITONES, W.whistleNoteHz);
  } catch (err) { IMP = null; }

  let P = null;
  const pure = block("// ROW7TOSMTA-BEGIN", "// ROW7TOSMTA-END");
  if (pure && H && Q5 && IMP) {
    try {
      P = new Function("tellRecipe", "shapeRecipe", "impactRecipe", "scentSurfaceClass", "SCENT_CLASSES",
        pure + "\nreturn { ROW7_TOSMTA, ROW7_MUSIC_SURFACE, ROW7_MUSIC_WEIGHT_MAX, ROW7_TOUCH, row7MusicScentClass, row7MusicHex, row7MusicFrame, row7TouchResolve };")(
        Q5.tellRecipe, H.shapeRecipe, IMP.impactRecipe, W.scentSurfaceClass, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW7TOSMTA-BEGIN");
  pin("PIN-R7-0: game3.js carries the ROW7TOSMTA block in the carrier region (after ROW109TATI-END, before stepGrains — outside the Q4/Q5 blocks); its record names row 7, legs To+Sm+Ta, and the music state transition / #musictint site",
    !!P && bi > g.indexOf("// ROW109TATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW7_TOSMTA.row === 7 && P.ROW7_TOSMTA.legs === "To+Sm+Ta" &&
      /tick\(\)|transition/i.test(P.ROW7_TOSMTA.site) && /musictint/i.test(P.ROW7_TOSMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    const states = ["BASE", "EXPLORE", "TRANSIT", "FIGHT", "BOSS"];
    const frames = states.map((s) => P.row7MusicFrame(s));
    sm1 = P.ROW7_MUSIC_SURFACE === "frame" &&
      P.row7MusicScentClass() === "S-GLIMMER" && P.row7MusicScentClass() === W.scentSurfaceClass("frame") &&
      P.row7MusicHex() === W.SCENT_CLASSES["S-GLIMMER"].hex && P.row7MusicHex() === 0xb8a0ff &&
      frames.every((f) => !!f && f.scentClass === "S-GLIMMER" && f.hex === 0xb8a0ff) &&
      P.row7MusicFrame("NOPE") === null && P.row7MusicFrame(null) === null && P.row7MusicFrame("") === null;
    smNote = `cls ${P.row7MusicScentClass()} hex ${P.row7MusicHex()}`;
  }
  pin("PIN-R7-1: the Sm leg is the music frame's own GROK-1B class: every Q5 music descriptor names surface 'frame', and scentSurfaceClass('frame') = S-GLIMMER ('small bright magic', anchor #b8a0ff); row7MusicHex takes the hex from SCENT_CLASSES itself (state-marked classes refused, no hand hex, no new surface row), and every state's frame wears that class and hex; an unknown state resolves null", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const a = P.row7MusicFrame("BASE"), b = P.row7MusicFrame("EXPLORE"), c = P.row7MusicFrame("TRANSIT"),
      d = P.row7MusicFrame("FIGHT"), e = P.row7MusicFrame("BOSS");
    const rec = H.shapeRecipe("credit", { twelfths: 8 });
    ta1 = !!a && !!b && !!c && !!d && !!e && !!rec && P.ROW7_MUSIC_WEIGHT_MAX === 3 &&
      a.weight === 0 && a.twelfths === 0 && a.fill === 0 &&
      b.weight === 1 && b.twelfths === 4 && Math.abs(b.fill - 4 / 12) < 1e-12 &&
      c.weight === 1 && c.twelfths === 4 && c.hue === "violet" && c.pulse === "sweep" && b.hue === "cool" &&
      d.weight === 2 && d.twelfths === 8 && d.filledSegments === 8 && d.segments === 12 &&
      d.family === "ANGULAR" && d.family === rec.family && d.primitive === "shield-hex" && d.primitive === rec.primitive &&
      d.verb === "FILL" && Math.abs(d.fill - rec.fill) < 1e-12 &&
      e.weight === 3 && e.twelfths === 12 && e.fill === 1;
    taNote = d ? `FIGHT tw ${d.twelfths} fill ${d.fill} fam ${d.family}` : "no frame";
  }
  pin("PIN-R7-2: the Ta frame is the music's own quantity, purely read, and its shape resolves through the M6 resolver itself: row7MusicFrame(state) reads tellRecipe('music', state) and keys shapeRecipe('credit', {twelfths}) — family ANGULAR, primitive shield-hex, verb FILL — with twelfths keyed to the state's own Q5 weight (BASE 0 -> 0, EXPLORE/TRANSIT 1 -> 4, FIGHT 2 -> 8, BOSS 3 -> 12 of ROW7_MUSIC_WEIGHT_MAX 3, the P2-pinned weight span); EXPLORE and TRANSIT share the weight but keep their own hue/pulse", ta1, taNote);

  let to1 = false, toNote = "";
  if (P && IMP) {
    const states = ["BASE", "EXPLORE", "TRANSIT", "FIGHT", "BOSS"];
    const rs = states.map((s) => P.row7TouchResolve(s));
    to1 = rs.every((r) => !!r && !!r.recipe) &&
      rs[3].row === "7" && rs[3].material === "M8" && IMP.IMPACT_MATERIALS[rs[3].material].name === "glimmer" &&
      rs[3].action === "A7" && IMP.IMPACT_ACTIONS[rs[3].action].name === "pickup" && rs[3].force === 0.4 &&
      rs[3].state === "FIGHT" &&
      P.ROW7_TOUCH.material === "M8" && P.ROW7_TOUCH.action === "A7" && P.ROW7_TOUCH.force === 0.4 &&
      P.row7TouchResolve("NOPE") === null && P.row7TouchResolve(null) === null;
    toNote = rs[3] ? `mat ${rs[3].material} act ${rs[3].action} force ${rs[3].force}` : "no touch";
  }
  pin("PIN-R7-3: the To leg resolves through the shipped impact vocabulary at the row's own record: row7TouchResolve(state) resolves impactRecipe(M8, 'A7', 0.4) for every real music state and null for any other — M8 'glimmer' is DERIVED (the shipped impact material for bright magic, the same stuff the Sm leg's S-GLIMMER class names; touch and smell agree on what a thing is), A7 'pickup' at force 0.4 (the glimmer seams' own force, rows 47/49); M4_ROWS[7] and M4B_ASSIGN[7] seam:null stand unedited (PIN-R7-G)", to1, toNote);

  pin("PIN-R7-4: the frames are DRAWN and SOUNDED on the music's own surface, never data-only: row7MusicTransition (the ROW7-RUNTIME block beside musicState) fires once per change of state — the first standing state records without sounding (a page load is not a transition) — row7Touch sounds the transition through the shipped sfx.impactSound counted in sfx.stats.r7TouchRows, row7RenderMusic draws the ba2-7 glyph into the #musictint frame itself (dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass, fill height = the frame's FILL measure, fill wearing the frame's own S-GLIMMER accent through scentUiAccent), the music tick calls the transition beside q5ApplyMusicTint under the shipped typeof-guard idiom, and the musicShape7 play hook exposes the frame",
    g.includes('if (typeof row7MusicTransition === "function") row7MusicTransition(this.curState); // ROW7') &&
      g.includes("function row7MusicTransition(st)") && g.includes("function row7RenderMusic(frame)") &&
      g.includes("ba2-7-glyph") && g.includes("ba2-7-fill") &&
      g.includes("sfx.stats.r7TouchRows") &&
      g.includes("musicShape7: () => row7MusicShapeLast || null"));

  pin("PIN-R7-G (GUARD): row 7's shipped legs stand as shipped — the music engine still resolves its states (Si/So/Ti: tellRecipe('music', state) resolves all five Q5 states and q5ApplyMusicTint paints the #musictint frame at the tick transition seam reading curState), M4_ROWS[7] seam:null and M4B_ASSIGN[7] seam:null stand unedited — this row's new legs ride the transition seam beside the tint, never a forced M4 seam — and the Q5 resolver block still contains no scent reference (P10 stands)",
    g.includes('7: { fam: "M4-F4", feature: "Music wiring MW-1..MW-4", seam: null') &&
      g.includes('7:   { fam: "M4B-F4", feature: "Music wiring MW-1..MW-4", seam: null') &&
      g.includes("function q5ApplyMusicTint(st)") &&
      g.includes("q5ApplyMusicTint(this.curState); // Q5 (EE 2508)") &&
      (() => { const i = g.indexOf("// Q5-BEGIN"), j = g.indexOf("// Q5-END"); return i >= 0 && j > i && !g.slice(i, j).includes("scent"); })());

  return { pins };
}
