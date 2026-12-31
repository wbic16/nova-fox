// ROW27SOSMTATI (EE 4743): PIN-R27-* — F-GAME-60 Hall boss exits
// (row 27): the exit's own sound (So), scent (Sm), shape (Ta) and
// time (Ti), pre-registered. runRow27(gameUrl) reads one tree's
// game3.js (+ world.js) and returns { pins }. On pristine demo368
// every leg pin (0-4) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow27(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null, Q2 = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  try {
    const q = block("// Q2-IMPACT-BEGIN", "function impactRecipe(");
    if (q) Q2 = new Function(q + "; return { materialForBlockName, IMPACT_ACTIONS };")();
  } catch (err) { Q2 = null; }
  let P = null;
  const pure = block("// ROW27SOSMTATI-BEGIN", "// ROW27SOSMTATI-END");
  if (pure && H && Q2) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "materialForBlockName",
        pure + "\nreturn { ROW27_SOSMTATI, ROW27_BLOCK, ROW27_STAGES, ROW27_STAGE_MS, ROW27_RELEASE_MS, row27ExitEdge, row27HallScentClass, row27SoundResolve, row27ReleaseFrame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, Q2.materialForBlockName);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW27SOSMTATI-BEGIN");
  pin("PIN-R27-0: game3.js carries the ROW27SOSMTATI block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 27, legs So+Sm+Ta+Ti, and the playerInHall exit edge / slidersPullCross site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW27_SOSMTATI.row === 27 && P.ROW27_SOSMTATI.legs === "So+Sm+Ta+Ti" &&
      /playerInHall/.test(P.ROW27_SOSMTATI.site) && /slidersPullCross/.test(P.ROW27_SOSMTATI.site));

  let edge = false, eNote = "";
  if (P) {
    const E = P.row27ExitEdge;
    const climb = E(true, false, { sameRealm: true, bossDown: true }), port = E(true, false, { sameRealm: false, bossDown: true }),
      pull = E(true, false, { pulled: true, sameRealm: false, bossDown: false }), alive = E(true, false, { sameRealm: true, bossDown: false });
    edge = !!climb && climb.via === "climb" && !!port && port.via === "port" && !!pull && pull.via === "pull" && alive === null &&
      E(null, false, { bossDown: true }) === null && E(true, true, { bossDown: true }) === null && E(false, false, { bossDown: true }) === null &&
      E(false, true, { bossDown: true }) === null;
    eNote = JSON.stringify([climb, port, pull, alive]);
  }
  pin("PIN-R27-1: the exit event is the Hall's own: row27ExitEdge fires on playerInHall's true->false edge only — as 'climb' (still in the Hall's realm), 'port' (another realm) or 'pull' (the Hall lets go) — and, but for the pull, only once the Hall boss is down (F-GAME-60); the first read records, an entry never fires", edge, eNote);

  let sosm = false, sNote = "";
  if (P) {
    const a = P.row27SoundResolve();
    sosm = P.ROW27_BLOCK === "BRICK" && P.row27HallScentClass() === "S-STONE" && P.row27HallScentClass() === W.scentClassForBlock("BRICK") &&
      !W.SCENT_CLASSES["S-STONE"].state && !!a && a.material === "M3" && a.material === Q2.materialForBlockName("BRICK") &&
      a.action === "A10" && Q2.IMPACT_ACTIONS.A10.name === "hold" && a.force === 0.4;
    sNote = `${P.row27HallScentClass()} ${a && a.material}/${a && a.action}`;
  }
  pin("PIN-R27-2: So + Sm are what the exit lets go of — the Hall, built of BRICK: the stone's held hum (A10 'hold' on materialForBlockName('BRICK') = M3, force 0.4 — not the sliders travelSound) and scentClassForBlock('BRICK') = S-STONE, hex from SCENT_CLASSES, state classes refused", sosm, sNote);

  let tati = false, tNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("block");
    const f0 = P.row27ReleaseFrame(1000, 1000, "climb"), f6 = P.row27ReleaseFrame(1000, 4000, "port"), f12 = P.row27ReleaseFrame(1000, 7000, "pull");
    tati = P.ROW27_STAGES === 12 && P.ROW27_STAGE_MS === 500 && P.ROW27_RELEASE_MS === 6000 && !!rec &&
      !!f0 && f0.twelfths === 12 && f0.scale === 1 && f0.released === false && f0.via === "climb" &&
      !!f6 && f6.twelfths === 6 && f6.scale === 0.5 && !!f12 && f12.twelfths === 0 && f12.released === true &&
      f6.verb === "SHRINK" && f6.family === "ANGULAR" && f6.family === rec.family && f6.primitive === "cube" &&
      f6.scentClass === "S-STONE" && f6.hex === W.SCENT_CLASSES["S-STONE"].hex &&
      P.row27ReleaseFrame(0, 10) === null && P.row27ReleaseFrame(5000, 4000) === null;
    tNote = `tw ${[f0, f6, f12].map((x) => x && x.twelfths)}`;
  }
  pin("PIN-R27-3: Ta + Ti — the Hall's hold lets go in its own stages: row27ReleaseFrame resolves shapeRecipe('block') (ANGULAR / cube) with verb SHRINK, twelve 500 ms stages from the exit (ROW27_RELEASE_MS 6000) leaving 12 - n twelfths of hold, released at twelve — not the 8000 ms toast, not PULL_DELAY_MS; invalid times resolve null", tati, tNote);

  const pull = (() => { const i = g.indexOf("function slidersPullCross() {"); const j = i >= 0 ? g.indexOf("\n}\n", i) : -1; return i >= 0 && j > i ? g.slice(i, j) : ""; })();
  pin("PIN-R27-4: the legs are WIRED at the exit and DRAWN, never data-only: row27StepHall rides animate() beside row69StepForm, reads playerInHall() and the Hall boss, sounds row27HallSound (sfx.impactSound, counted r27HallExits) on the exit, and draws the hall27 mark beside #comms (S-STONE accent via scentUiAccent, scale = the SHRINK measure, dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass/via), removed when released; slidersPullCross notes the pull with row27NotePull; the hallExit27 / hallRelease27 hooks expose the frames",
    /row69StepForm\(now\);[^\n]*\n  row27StepHall\(now\); \/\/ ROW27/.test(g) &&
      pull.includes("  m4bTouch(27, {}); // M4b (EE 2876): row 27 — the Hall lets go (the exit beat)\n  row27NotePull(); // ROW27") &&
      g.includes('const isIn = typeof playerInHall === "function" ? !!playerInHall() : false;') &&
      g.includes("sfx.stats.r27HallExits = (sfx.stats.r27HallExits || 0) + 1;") &&
      g.includes("hall27-mark") && g.includes("m.dataset.via = f.via") &&
      g.includes("hallExit27: () => row27ExitLast || null") && g.includes("hallRelease27: () => row27ReleaseLast || null"));

  pin("PIN-R27-G (GUARD): row 27's shipped legs stand — slidersPullCross still toasts 'The hall lets go', crosses to Best Willow and sounds m4bTouch(27); the sliders landing sound stays row 54's travelSound; M4B_ASSIGN[27] still names the guardian A2 at that seam; the shaft's spiral climb comment stands in world.js",
    g.includes('toast("The hall lets go. Something in Best Willow has hold of you \\u2014 and pulls.", 8000);') &&
      g.includes('doCross({ type: "realm", realmId: "willow" }, {});') &&
      g.includes("  m4bTouch(27, {}); // M4b (EE 2876): row 27 — the Hall lets go (the exit beat)") &&
      g.includes('sfx.travelSound("sliders", { phase: "land" });') &&
      g.includes('27: { fam: "M4B-F6", feature: "F-GAME-60 Hall boss exits", action: "A2", mat: "kind:guardian", force: 0.4,') &&
      readFileSync(new URL("./world.js", gameUrl), "utf8").includes("F-GAME-60: the spiral runs the shaft's whole span"));

  return { pins };
}
