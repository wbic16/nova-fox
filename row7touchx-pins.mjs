// ROW-7 To presence (EE 4730): PIN-R7X-* — the music's touch is keyed to
// the transition itself (from-state -> to-state). Shipped (EE 4173), every
// transition sounded the one record touch (M8 / A7 / 0.4): the swell into
// BOSS and the fall back to BASE touched alike. row7TransitionTouch now
// scales the force by the move in the Q5 weight, and the music tick's
// transition passes the state it left; musicTouch7 reads it in play.
// runRow7TouchX(gameUrl) reads one tree's game3.js (+ world.js beside it).
// test3.mjs runs it on this tree (all pass) and on pristine demo368, where
// every leg pin (0-2) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow7TouchX(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const rt = block("// ROW7-RUNTIME-BEGIN", "// ROW7-RUNTIME-END") || "";

  pin("PIN-R7X-0: the transition-keyed touch is in the tree: row7TransitionTouch(fromState, toState) in the ROW7TOSMTA block, row7Touch takes the state left, row7MusicTransition passes it at the transition (the first standing state still records silently), and NOVA_FOX3.musicTouch7 exposes the touch beside musicShape7",
    g.includes("function row7TransitionTouch(fromState, toState) {") &&
      g.includes("function row7Touch(state, fromState) {") &&
      /const from = row7MusicStateSeen;\n  row7MusicStateSeen = st;\n  if \(!first\) row7Touch\(st, from\);/.test(rt) &&
      g.includes("  musicTouch7: () => row7MusicTouchLast || null,"));

  let H = null, Q5 = null, IMP = null, P = null;
  try { const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END"); if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")(); } catch (e) { H = null; }
  try { const qb = block("// Q5-BEGIN", "// Q5-END"); if (qb) Q5 = new Function(qb + "; return { tellRecipe };")(); } catch (e) { Q5 = null; }
  try { const i = g.indexOf("const IMPACT_MATERIALS"), j = g.indexOf("function m4Resolve"); if (i >= 0 && j > i) IMP = new Function("WHISTLE_SEMITONES", "whistleNoteHz", g.slice(i, j) + "; return { impactRecipe };")(W.WHISTLE_SEMITONES, W.whistleNoteHz); } catch (e) { IMP = null; }
  const pure = block("// ROW7TOSMTA-BEGIN", "// ROW7TOSMTA-END");
  const calls = [];
  const sfx = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
  if (pure && H && Q5 && IMP && g.includes("function row7TransitionTouch(")) {
    try {
      P = new Function("tellRecipe", "shapeRecipe", "impactRecipe", "scentSurfaceClass", "SCENT_CLASSES", "sfx", "document", "$", "scentUiAccent",
        pure + "\n" + rt + "\nreturn { ROW7_TOUCH, row7TransitionTouch, row7TouchResolve, row7MusicTransition, touchLast: () => row7MusicTouchLast };")(
        Q5.tellRecipe, H.shapeRecipe, IMP.impactRecipe, W.scentSurfaceClass, W.SCENT_CLASSES, sfx, undefined, undefined, undefined);
    } catch (e) { P = null; }
  }

  let x1 = false, x1Note = "no block";
  if (P) {
    const up = P.row7TransitionTouch("BASE", "BOSS"), down = P.row7TransitionTouch("BOSS", "BASE"),
      level = P.row7TransitionTouch("EXPLORE", "TRANSIT"), fight = P.row7TransitionTouch("BASE", "FIGHT");
    x1 = !!up && !!down && !!level && !!fight &&
      up.force === 0.6 && up.motion === "rise" && up.delta === 3 && up.from === "BASE" && up.state === "BOSS" &&
      down.force === 0.2 && down.motion === "fall" && down.delta === -3 &&
      level.force === 0.4 && level.motion === "level" && fight.force === 0.533 &&
      [up, down, level, fight].every((t) => t.material === "M8" && t.action === "A7" && !!t.recipe) &&
      JSON.stringify(up.recipe) !== JSON.stringify(down.recipe) &&
      P.row7TransitionTouch("BASE", "NOPE") === null && P.row7TouchResolve("BOSS").force === 0.4;
    x1Note = `up ${up && up.force} down ${down && down.force} level ${level && level.force} fight ${fight && fight.force}`;
  }
  pin("PIN-R7X-1: the touch is keyed to the transition: row7TransitionTouch(from, to) keeps the record's material M8 and action A7 and scales the force by the move in the Q5 weight — BASE -> BOSS 0.6 (rise), BOSS -> BASE 0.2 (fall), EXPLORE -> TRANSIT 0.4 (level, the record's own), BASE -> FIGHT 0.533 — so a swell and a fall no longer touch alike (their impact recipes differ); an unknown state resolves null and row7TouchResolve's record touch stands at 0.4",
    x1, x1Note);

  let x2 = false, x2Note = "no block";
  if (P) {
    try {
      P.row7MusicTransition("BASE");
      const silent = calls.length === 0;
      P.row7MusicTransition("FIGHT");
      const t1 = P.touchLast();
      P.row7MusicTransition("FIGHT");
      const once = calls.length === 1;
      P.row7MusicTransition("BASE");
      const t2 = P.touchLast();
      x2 = silent && once && calls.length === 2 &&
        JSON.stringify(calls[0]) === JSON.stringify(["M8", "A7", 0.533, {}]) &&
        JSON.stringify(calls[1]) === JSON.stringify(["M8", "A7", 0.267, {}]) &&
        !!t1 && t1.from === "BASE" && t1.state === "FIGHT" && t1.motion === "rise" &&
        !!t2 && t2.from === "FIGHT" && t2.state === "BASE" && t2.motion === "fall" &&
        sfx.stats.r7TouchRows && sfx.stats.r7TouchRows["7"] === 2;
      x2Note = JSON.stringify(calls);
    } catch (e) { x2 = false; x2Note = String(e && e.message); }
  }
  pin("PIN-R7X-2: run the real row7MusicTransition with a stubbed sfx: the first standing state (BASE) records silently; BASE -> FIGHT sounds the glimmer touch at 0.533 (rise), a repeated FIGHT reading sounds nothing, FIGHT -> BASE sounds it at 0.267 (fall); musicTouch7's record names from, to and motion, and sfx.stats.r7TouchRows counts both",
    x2, x2Note);

  pin("PIN-R7X-G (GUARD): the music's shipped legs and records stand — q5ApplyMusicTint still paints #musictint at the tick transition reading curState, and M4_ROWS[7] / M4B_ASSIGN[7] still record seam:null (this touch rides the row's own record, never a forced M4 seam)",
    g.includes("q5ApplyMusicTint(this.curState); // Q5 (EE 2508)") && g.includes("function q5ApplyMusicTint(st)") &&
      g.includes('7: { fam: "M4-F4", feature: "Music wiring MW-1..MW-4", seam: null') &&
      g.includes('7:   { fam: "M4B-F4", feature: "Music wiring MW-1..MW-4", seam: null'));
  return { pins };
}
