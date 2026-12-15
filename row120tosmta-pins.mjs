// ROW120-TOSMTA (EE 4758): PIN-R120-* — F-GAME-144 music flows with
// events (row 120): the missing touch->sound (To), smell->color (Sm)
// and taste->shape (Ta) legs, keyed to the music answering a game
// event (music._doAudible's audible swap).
// runRow120ToSmTa(gameUrl) reads one tree's game3.js (+ its world.js
// beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow120ToSmTa(gameUrl) {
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
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { IMPACT_MATERIALS, IMPACT_ACTIONS, materialForKind, materialForBlockName };")();
  } catch (err) { IMP = null; }

  let P = null;
  const pure = block("// ROW120TOSMTA-BEGIN", "// ROW120TOSMTA-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "scentClassFor", "scentClassForBlock", "scentSurfaceClass", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "scentUiAccent", "materialForKind", "materialForBlockName",
        pure + "\nreturn { ROW120_TOSMTA, ROW120_TOUCH, ROW120_BORE_SURFACE, row120EventFrame, playRow120Touch };")(
        H.shapeRecipe, W.scentClassFor, W.scentClassForBlock, W.scentSurfaceClass, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, W.scentUiAccent, IMP.materialForKind, IMP.materialForBlockName);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW120TOSMTA-BEGIN");
  pin("PIN-R120-0: game3.js carries the ROW120TOSMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 120, legs To+Sm+Ta, and music._doAudible's audible swap (the bar-line downbeat) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW120_TOSMTA.row === 120 && P.ROW120_TOSMTA.legs === "To+Sm+Ta" &&
      /music\._doAudible/.test(P.ROW120_TOSMTA.site) && /downbeat/.test(P.ROW120_TOSMTA.site));

  // the event subjects: each music state answers its own event
  let ev = false, evNote = "";
  if (P) {
    const b = P.row120EventFrame("BOSS", {}, 0), f = P.row120EventFrame("FIGHT", { kind: "husk" }, 0);
    const t = P.row120EventFrame("TRANSIT", { ground: "STONE" }, 0), e = P.row120EventFrame("EXPLORE", { ground: "GRASS" }, 0);
    ev = !!b && !!f && !!t && !!e && b.subject === "guardian" && f.subject === "husk" && t.subject === "bore" && e.subject === "GRASS" &&
      P.row120EventFrame("BASE", {}, 3) === null && P.row120EventFrame("FIGHT", {}, 0) === null && P.row120EventFrame("FIGHT", { kind: "nobody" }, 0) === null &&
      P.row120EventFrame("NONSENSE", { kind: "husk" }, 0) === null;
    evNote = [b, f, t, e].map((x) => x ? `${x.state}:${x.subject}` : "null").join(" ");
  }
  pin("PIN-R120-1: each answered state names its own event subject -- BOSS the guardian, FIGHT the aggro monster's kind, TRANSIT the tunnel's bore, EXPLORE the ground walked; BASE answers no event (no frame), and a fight with no readable foe or an unknown kind resolves nothing (never a forced subject)", ev, evNote);

  let to = false, toNote = "";
  if (P && IMP) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
    P.playRow120Touch(kit, P.row120EventFrame("BOSS", {}, 0));
    P.playRow120Touch(kit, P.row120EventFrame("FIGHT", { kind: "bouncer" }, 0));
    P.playRow120Touch(kit, P.row120EventFrame("EXPLORE", { ground: "GRASS" }, 0));
    P.playRow120Touch(kit, P.row120EventFrame("TRANSIT", { ground: "STONE" }, 0));
    const mutedKit = { ctx: {}, muted: true, stats: {}, impactSound: () => ({ ok: 1 }) };
    P.playRow120Touch(mutedKit, P.row120EventFrame("BOSS", {}, 0));
    to = calls.length === 4 &&
      calls[0][0] === IMP.materialForKind("guardian") && calls[0][1] === "A4" &&
      calls[1][0] === "M4" && calls[1][0] === IMP.materialForKind("bouncer") && calls[1][1] === "A4" &&
      calls[2][0] === IMP.materialForBlockName("GRASS") && calls[2][1] === "A8" &&
      calls[3][0] === "M3" && calls[3][1] === "A8" && calls.every((c) => c[2] === 0.35) &&
      kit.stats.r120Touches === 4 && !mutedKit.stats.r120Touches && P.playRow120Touch(kit, null) === null &&
      g.includes('120: { fam: "M4-F4", feature: "F-GAME-144 music flows with events", seam: null') &&
      g.includes('120: { fam: "M4B-F4", feature: "F-GAME-144 music flows with events", seam: null') &&
      !/m4Touch\(|m4bTouch\(|row7Touch|M8/.test(pure.replace(/\/\/.*$/gm, ""));
    toNote = JSON.stringify(calls.map((c) => c.slice(0, 2)));
  }
  pin("PIN-R120-2: the To leg is the row's own record ROW120_TOUCH (M4_ROWS[120] and M4B_ASSIGN[120] stay seam:null): the downbeat contact on the event subject's own material -- a foe's body through materialForKind at A4 (bouncer M4), the walked ground through materialForBlockName at A8 (stone M3), force 0.35, through sfx.impactSound, counted in sfx.stats.r120Touches (not while muted); not Row 7's glimmer touch, not an M4/M4B row re-labelled", to, toNote);

  let smta = false, smNote = "";
  if (P && H) {
    const b = P.row120EventFrame("BOSS", {}, 0), f = P.row120EventFrame("FIGHT", { kind: "husk" }, 5);
    const t = P.row120EventFrame("TRANSIT", { ground: "STONE" }, 30), e = P.row120EventFrame("EXPLORE", { ground: "GRASS" }, 3);
    smta = b.scentClass === "S-METAL" && b.scentClass === W.scentClassFor("guardian") && f.scentClass === W.scentClassFor("husk") && f.scentClass === "S-EMBER" &&
      t.scentClass === W.scentSurfaceClass("bore") && t.scentClass === "S-GLIMMER" && e.scentClass === W.scentClassForBlock("GRASS") && e.scentClass === "S-GROWTH" &&
      [b, f, t, e].every((x) => x.hex === W.SCENT_CLASSES[x.scentClass].hex && x.accent === W.scentUiAccent(x.scentClass, W.SCENT_UI_ALPHA_MAX) && !W.SCENT_CLASSES[x.scentClass].state) &&
      b.family === "BEAST" && b.silhouetteKey === H.shapeRecipe("monster:guardian", {}).silhouetteKey && f.family === "BEAST" &&
      t.family === "ANGULAR" && e.family === "ANGULAR" && e.primitive === H.shapeRecipe("block", {}).primitive &&
      [b, f, t, e].every((x) => x.verb === "FILL") &&
      b.twelfths === 0 && f.twelfths === 5 && f.filledSegments === 5 && Math.abs(f.fill - 5 / 12) < 1e-9 && f.fillPct === 42 && t.twelfths === 12 && e.twelfths === 3 &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{3,6}\b|rgba?\(/i.test(pure.replace(/\/\/.*$/gm, ""));
    smNote = [b, f, t, e].map((x) => `${x.state}:${x.scentClass}/${x.family}/${x.twelfths}`).join(" ");
  }
  pin("PIN-R120-3: the Sm + Ta legs are the event subject's own: GROK-1B class through the shipped routes (guardian S-METAL, husk S-EMBER via scentClassFor; the tunnel's bore S-GLIMMER via scentSurfaceClass; grass S-GROWTH via scentClassForBlock; state-marked refused; hex only from SCENT_CLASSES; accent via scentUiAccent at the cap; no colour literal); form through shapeRecipe -- a foe BEAST with its own silhouette key, the walked ground ANGULAR (block) -- verb FILL through the credit resolver, one twelfth per bar of the state's music (5 bars -> 5/12, capped at 12)", smta, smNote);

  const rt = block("// ROW120-RUNTIME-BEGIN", "// ROW120-RUNTIME-END");
  const da = g.slice(g.indexOf("  _doAudible(want, fade) {"));
  const daHead = da.slice(0, da.indexOf("\n  },"));
  const an = g.slice(g.indexOf("function animate() {"));
  const anBody = an.slice(0, an.indexOf("\n}\n"));
  pin("PIN-R120-4: the legs are wired at the audible answer and drawn while it plays: music._doAudible calls row120MusicAnswer(want) on prev !== want right after audibleState is set (typeof-guarded); the runtime reads the aggro foe by battleStep's 12-block predicate and the ground block under the fox, plays the touch, and paints the mark in #musictint (lower-right; BEAST hunched, ANGULAR square; accent border; fill to fillPct); animate() calls row120StepMusic(now), which reads music.gridForSlot(state).barIndex and takes the mark down when music.audibleState moves on; readable in play (musicEvent120 hook)",
    !!rt && /this\.audibleState = want;\n\s*if \(prev !== want && typeof row120MusicAnswer === "function"\) row120MusicAnswer\(want\);/.test(daHead) &&
      anBody.includes("row120StepMusic(now);") &&
      rt.includes("if (d <= 144 && d < bd)") && rt.includes("(!m.engaged && !m.aggro)") && rt.includes("sub.groundHeightAt(state.realm, gx, gz)") &&
      rt.includes("playRow120Touch(typeof sfx !== \"undefined\" ? sfx : null, f)") && rt.includes('$("musictint")') && rt.includes("right:10px;bottom:10px") &&
      rt.includes("linear-gradient(to top, ${f.accent} 0% ${f.fillPct}%") && rt.includes("music.gridForSlot(row120Cur.st)") &&
      rt.includes("music.audibleState !== row120Cur.st") &&
      g.includes("musicEvent120: () => row120MusicLast || null"));

  pin("PIN-R120-G (GUARD): row 120's shipped legs stand as shipped -- tick() still resolves musicResolveStateEx(bossOn, battleOn, transit, exploreOn) and transitions on change, exploration still needs musicExploreOn (> MUSIC_EXPLORE_AFTER_S), _doAudible still plays BOSS/FIGHT/TRANSIT/EXPLORE slots, Row 7's transition seam and q5ApplyMusicTint still stand in tick(), M4_ROWS[120]/M4B_ASSIGN[120] stay seam:null, and music.js and world.js carry no ROW120 code",
    g.includes("if (want !== this.curState) this.transition(want);") &&
      g.includes("const exploreOn = musicExploreOn(this.exploreWalkS) &&") &&
      g.includes('this.playSlot("BOSS", MUSIC_BOSS_FILE, fade);') && g.includes('this.playSlot("EXPLORE", MUSIC_EXPLORE_FILE, fade);') &&
      g.includes('if (typeof row7MusicTransition === "function") row7MusicTransition(this.curState);') && g.includes("q5ApplyMusicTint(this.curState);") &&
      g.includes('120: { fam: "M4-F4", feature: "F-GAME-144 music flows with events", seam: null') &&
      !/ROW120|row120/.test(readFileSync(new URL("./music.js", gameUrl), "utf8")) &&
      !/ROW120|row120/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")));

  return { pins };
}
