// ROW98-SOTO (EE 4150): PIN-R98-* — F-GAME-128 galaxies
// move slowly (row 98): the missing sound (So) and
// touch->sound (To) legs, pre-registered.
// runRow98SoTo(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the base). On demo368 every leg pin
// (0-4) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow98SoTo(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  // The shipped block-material resolver, extracted verbatim from this
  // tree's Q2 block (IMPACT_BLOCK_MATERIAL + materialForBlockName).
  let MB = null;
  try {
    const i = g.indexOf("const IMPACT_BLOCK_MATERIAL");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) MB = new Function(g.slice(i, j) + "; return { materialForBlockName };")();
  } catch (err) { MB = null; }

  let P = null;
  const pure = block("// ROW98SOTO-BEGIN", "// ROW98SOTO-END");
  if (pure && MB) {
    try {
      P = new Function("galaxyDriftAngle", "materialForBlockName", "sfx",
        pure + "\nreturn { ROW98_SOTO, row98GalaxyMaterial, row98DriftFrame, playRow98Voice, row98DriftStep, driftLast: () => row98DriftLast };")(
        W.galaxyDriftAngle, MB.materialForBlockName, undefined);
    } catch (err) { P = null; }
  }
  const mkKit = () => { const calls = []; return { calls, ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } }; };

  const bi = g.indexOf("// ROW98SOTO-BEGIN");
  pin("PIN-R98-0: game3.js carries the ROW98SOTO block in the carrier region (after GRAIN-CARRIER-END, before stepGrains — the playGrainVoice precedent's own home, outside the Q4 blocks, whose P9/P12 guards forbid a Q2 resolver call or a material field inside Q4); its record names row 98, legs So+To, and the galaxy drift site",
    !!P && bi > g.indexOf("// GRAIN-CARRIER-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW98_SOTO.row === 98 && P.ROW98_SOTO.legs === "So+To" &&
      /galaxyDriftAngle|drift/i.test(P.ROW98_SOTO.site));

  let m1 = false, mNote = "";
  if (P && MB) {
    m1 = P.row98GalaxyMaterial() === "M8" && P.row98GalaxyMaterial() === MB.materialForBlockName("CRYSTAL") &&
      MB.materialForBlockName("CRYSTAL") === "M8";
    mNote = `material ${P.row98GalaxyMaterial()}`;
  }
  pin("PIN-R98-1: the voices' material is the galaxies' own substance through the shipped resolver: row98GalaxyMaterial() = materialForBlockName('CRYSTAL') = M8 glimmer (starstuff, per the Q2 block table) — pitched only from the realm musical table inside impactRecipe, never a hand pitch, never a hand hex, no new material or table row", m1, mNote);

  let f1 = false, fNote = "";
  if (P) {
    const a = P.row98DriftFrame(0), b = P.row98DriftFrame(95), c = P.row98DriftFrame(105),
      d = P.row98DriftFrame(2995), e = P.row98DriftFrame(3005);
    f1 = !!a && !!b && !!c && !!d && !!e &&
      a.degree === 0 && a.twelfth === 0 && Math.abs(a.degrees) < 1e-9 &&
      b.degree === 9 && Math.abs(b.degrees - 9.5) < 1e-9 &&
      c.degree === 10 && Math.abs(c.degrees - 10.5) < 1e-9 &&
      d.twelfth === 9 && e.twelfth === 10 && e.degree === 300 &&
      a.material === "M8" && e.material === "M8" &&
      P.row98DriftFrame(null) === null && P.row98DriftFrame("95") === null &&
      P.row98DriftFrame(-1) === null && P.row98DriftFrame(NaN) === null &&
      P.row98DriftFrame(Infinity) === null && P.row98DriftFrame(undefined) === null;
    fNote = b ? `deg@95s ${b.degrees} twelfth@3005s ${e && e.twelfth}` : "no frame";
  }
  pin("PIN-R98-2: the drift frame is the row's own quantity, purely read: row98DriftFrame(tSeconds) derives degrees from galaxyDriftAngle itself (0.1 deg/s — 9.5 deg at 95 s, 10.5 at 105 s), degree = floor(degrees), twelfth = floor(degrees/30) (a twelfth of the full turn), the frame carries the M8 material; garbage (null, a string, negative, NaN, Infinity, undefined) resolves null", f1, fNote);

  let v1 = false, vNote = "";
  if (P) {
    const kit = mkKit();
    const rTo = P.playRow98Voice(kit, "to"), rSo = P.playRow98Voice(kit, "so");
    const rBad = P.playRow98Voice(kit, "bogus"), rNull = P.playRow98Voice(null, "to");
    v1 = !!rTo && !!rSo && rBad === null && rNull === null &&
      kit.calls.length === 2 && kit.calls[0][0] === "M8" && kit.calls[0][1] === "A8" && kit.calls[0][2] === 0.2 &&
      kit.calls[1][0] === "M8" && kit.calls[1][1] === "A10" && kit.calls[1][2] === 0.3 &&
      kit.stats.galaxySteps98 === 1 && kit.stats.galaxyHolds98 === 1;
    vNote = `calls ${JSON.stringify(kit.calls)}`;
  }
  pin("PIN-R98-3: the two voices are the shipped impact envelopes on the galaxies' material, each counted under its own counter (the playGrainVoice grammar): To = impactSound(M8, 'A8', 0.2) counted galaxySteps98 (the step envelope — one step of the turning sky); So = impactSound(M8, 'A10', 0.3) counted galaxyHolds98 (the held-hum E-HOLD envelope — the turn's held note); an unknown leg or a missing kit sounds nothing", v1, vNote);

  let s1 = false, sNote = "";
  if (pure && MB) {
    try {
      const kit = mkKit();
      const Q = new Function("galaxyDriftAngle", "materialForBlockName", "sfx",
        pure + "\nreturn { row98DriftStep, driftLast: () => row98DriftLast };")(
        W.galaxyDriftAngle, MB.materialForBlockName, kit);
      Q.row98DriftStep(0);            // first read: records the standing state, fires nothing
      Q.row98DriftStep(5000);         // 0.5 deg: no edge
      const afterCalm = kit.calls.length;
      Q.row98DriftStep(10500);        // 1.05 deg: degree edge -> To only
      const afterDeg = kit.calls.length;
      Q.row98DriftStep(11500);        // 1.15 deg: no edge
      const afterHold = kit.calls.length;
      Q.row98DriftStep(300500);       // 30.05 deg: twelfth edge -> So, and a degree edge -> To
      s1 = afterCalm === 0 && afterDeg === 1 && kit.calls[0][1] === "A8" &&
        afterHold === 1 && kit.calls.length === 3 && kit.calls[1][1] === "A10" && kit.calls[2][1] === "A8" &&
        kit.stats.galaxySteps98 === 2 && kit.stats.galaxyHolds98 === 1 &&
        Q.driftLast().degree === 30 && Q.driftLast().twelfth === 1;
      sNote = `calls ${JSON.stringify(kit.calls)}`;
    } catch (err) { s1 = false; sNote = String(err); }
  }
  pin("PIN-R98-4: the step fires at the row's own event, not per frame and never at load: row98DriftStep's first read only records the standing state (the M4b row 9 precedent); a sub-degree advance sounds nothing; crossing a whole degree sounds To (A8) once; crossing a twelfth of a turn sounds So (A10) once beside that degree's To; the frame is recorded in row98DriftLast, exposed by the galaxy98 play hook beside hitD2",
    s1 && g.includes("row98DriftStep(now); // ROW98") &&
      g.includes("galaxy98: () => row98DriftLast || null"), sNote);

  pin("PIN-R98-G (GUARD): row 98's shipped legs stand as shipped — the drift still turns the galaxy projection every frame (Si/Ti: both rotation.y lines byte-identical), the galaxies still wear the realm's galaxyTint (Sm: skyGalaxies.material.color from atmo.galaxyTint in updateSkyForPalette), and the M4 pass's own record stands unedited (M4_ROWS[98] seam:null — this row's voices ride its own block, as the grain carrier's did, never a forced M4 seam)",
    g.includes("if (skyGalaxies) skyGalaxies.rotation.y = galaxyDriftAngle(now / 1000);") &&
      g.includes("if (skyGalaxyGlows) skyGalaxyGlows.rotation.y = galaxyDriftAngle(now / 1000);") &&
      g.includes("if (skyGalaxies) skyGalaxies.material.color.set(atmo.galaxyTint);") &&
      g.includes('98: { fam: "M4-F6", feature: "F-GAME-128 galaxies move slowly", seam: null'));

  return { pins };
}
