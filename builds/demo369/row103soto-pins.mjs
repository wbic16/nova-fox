// ROW103-SOTO (EE 4156): PIN-R103-* — Graphics #3 the
// sky & galaxies (row 103): the missing sound (So) and
// touch->sound (To) legs, pre-registered.
// runRow103SoTo(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the base). On demo368 every leg pin
// (0-4) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow103SoTo(gameUrl) {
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
  const pure = block("// ROW103SOTO-BEGIN", "// ROW103SOTO-END");
  if (pure && MB) {
    try {
      P = new Function("starField", "SKY_GALAXIES", "lightPhaseFor", "materialForBlockName", "sfx",
        pure + "\nreturn { ROW103_SOTO, row103SkyMaterial, row103SkyFrame, playRow103Voice, row103SkyStep, skyLast: () => row103SkyLast };")(
        W.starField, W.SKY_GALAXIES, W.lightPhaseFor, MB.materialForBlockName, undefined);
    } catch (err) { P = null; }
  }
  const mkKit = () => { const calls = []; return { calls, ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } }; };

  const bi = g.indexOf("// ROW103SOTO-BEGIN");
  pin("PIN-R103-0: game3.js carries the ROW103SOTO block in the carrier region (after ROW98SOTO-END, before stepGrains — the grain-carrier home, outside the Q4 blocks, whose P9/P12 guards forbid a Q2 resolver call or a material field inside Q4); its record names row 103, legs So+To, and the sky presentation site",
    !!P && bi > g.indexOf("// ROW98SOTO-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW103_SOTO.row === 103 && P.ROW103_SOTO.legs === "So+To" &&
      /refreshSkyForRealm|stepPhase|sky presentation/i.test(P.ROW103_SOTO.site));

  let m1 = false, mNote = "";
  if (P && MB) {
    m1 = P.row103SkyMaterial() === "M8" && P.row103SkyMaterial() === MB.materialForBlockName("CRYSTAL") &&
      MB.materialForBlockName("CRYSTAL") === "M8";
    mNote = `material ${P.row103SkyMaterial()}`;
  }
  pin("PIN-R103-1: the voices' material is the sky's own substance through the shipped resolver: row103SkyMaterial() = materialForBlockName('CRYSTAL') = M8 glimmer (starstuff — the stars and galaxies the sky presents are made of it, per the Q2 block table) — pitched only from the realm musical table inside impactRecipe, never a hand pitch, never a hand hex, no new material or table row", m1, mNote);

  let f1 = false, fNote = "";
  if (P) {
    const a = P.row103SkyFrame("nova", 100), b = P.row103SkyFrame("nova", 101),
      c = P.row103SkyFrame("nova", 103), d = P.row103SkyFrame("ashfall", 101);
    f1 = !!a && !!b && !!c && !!d &&
      a.realm === "nova" && a.stars === W.starField("nova").length && a.stars === 1400 &&
      a.galaxies === W.SKY_GALAXIES.length && a.galaxies === 6 && a.glows === 6 &&
      a.phase === 0 && b.phase === 1 && c.phase === 3 && d.realm === "ashfall" && d.phase === 1 &&
      a.material === "M8" && d.material === "M8" &&
      P.row103SkyFrame(null, 100) === null && P.row103SkyFrame("", 100) === null &&
      P.row103SkyFrame(123, 100) === null && P.row103SkyFrame("nova", "101") === null &&
      P.row103SkyFrame("nova", NaN) === null && P.row103SkyFrame("nova", Infinity) === null &&
      P.row103SkyFrame("nova", undefined) === null;
    fNote = a ? `stars ${a.stars} galaxies ${a.galaxies} phase@100 ${a.phase}` : "no frame";
  }
  pin("PIN-R103-2: the sky frame is the row's own composition, purely read: row103SkyFrame(realmId, ee) counts what buildSky presents (stars = starField(realm).length = 1400, galaxies = SKY_GALAXIES.length = 6, glows = one spiral glow disc per galaxy = 6) and reads the phased sky's own measure (phase = lightPhaseFor(ee).c — 0 at EE 100, 1 at 101, 3 at 103), the frame carries the M8 material; garbage (null/empty/non-string realm, string/NaN/Infinity/undefined EE) resolves null", f1, fNote);

  let v1 = false, vNote = "";
  if (P) {
    const kit = mkKit();
    const rTo = P.playRow103Voice(kit, "to"), rSo = P.playRow103Voice(kit, "so");
    const rBad = P.playRow103Voice(kit, "bogus"), rNull = P.playRow103Voice(null, "to");
    v1 = !!rTo && !!rSo && rBad === null && rNull === null &&
      kit.calls.length === 2 && kit.calls[0][0] === "M8" && kit.calls[0][1] === "A8" && kit.calls[0][2] === 0.2 &&
      kit.calls[1][0] === "M8" && kit.calls[1][1] === "A10" && kit.calls[1][2] === 0.3 &&
      kit.stats.skyPresents103 === 1 && kit.stats.skyPhases103 === 1;
    vNote = `calls ${JSON.stringify(kit.calls)}`;
  }
  pin("PIN-R103-3: the two voices are the shipped impact envelopes on the sky's material, each counted under its own counter (the playGrainVoice grammar): To = impactSound(M8, 'A8', 0.2) counted skyPresents103 (the step envelope — a new sky is set before the player); So = impactSound(M8, 'A10', 0.3) counted skyPhases103 (the held-hum E-HOLD envelope — the new phase's sky holds); an unknown leg or a missing kit sounds nothing", v1, vNote);

  let s1 = false, sNote = "";
  if (pure && MB) {
    try {
      const kit = mkKit();
      const Q = new Function("starField", "SKY_GALAXIES", "lightPhaseFor", "materialForBlockName", "sfx",
        pure + "\nreturn { row103SkyStep, skyLast: () => row103SkyLast };")(
        W.starField, W.SKY_GALAXIES, W.lightPhaseFor, MB.materialForBlockName, kit);
      Q.row103SkyStep("nova", 100);       // first read: records the standing sky, fires nothing
      Q.row103SkyStep("nova", 100);       // same sky, same phase: no edge
      const afterCalm = kit.calls.length;
      Q.row103SkyStep("nova", 101);       // phase edge (dawn -> day): So only
      const afterPhase = kit.calls.length;
      Q.row103SkyStep("ashfall", 101);    // a new realm's sky presented: To only
      const afterPresent = kit.calls.length;
      Q.row103SkyStep("ashfall", 103);    // phase edge again (day -> night): So only
      s1 = afterCalm === 0 && afterPhase === 1 && kit.calls[0][1] === "A10" &&
        afterPresent === 2 && kit.calls[1][1] === "A8" &&
        kit.calls.length === 3 && kit.calls[2][1] === "A10" &&
        kit.stats.skyPhases103 === 2 && kit.stats.skyPresents103 === 1 &&
        Q.skyLast().realm === "ashfall" && Q.skyLast().phase === 3;
      sNote = `calls ${JSON.stringify(kit.calls)}`;
    } catch (err) { s1 = false; sNote = String(err); }
  }
  pin("PIN-R103-4: the step fires at the row's own presentation events, not per frame and never at load: row103SkyStep's first read only records the standing sky (the M4b row 9 precedent); re-reading the same sky at the same phase sounds nothing; a phase advance sounds So (A10) once; a newly presented realm sky sounds To (A8) once; the frame is recorded in row103SkyLast, exposed by the sky103 play hook beside galaxy98; the step is wired at the sky's own presentation sites — the end of refreshSkyForRealm (the composition re-projected) and in stepPhase after the phased record is applied (the phase re-derived)",
    s1 && g.includes("row103SkyStep(realmId, epochEE()); // ROW103") &&
      g.includes("row103SkyStep(state.realm, epochEE(now)); // ROW103") &&
      g.includes("sky103: () => row103SkyLast || null"), sNote);

  pin("PIN-R103-G (GUARD): row 103's shipped legs stand as shipped — the sky is still built as buildSky builds it (Si: the dome, skyStars = mkPoints(starField(state.realm)), one spiral glow disc per SKY_GALAXIES galaxy), the presented bodies still wear the realm palette's tints (Sm: skyStars.material.color from atmo.starTint and skyGalaxies.material.color from atmo.galaxyTint in updateSkyForPalette), the drift still turns both galaxy layers every frame (Ti, shared with row 98 and untouched by this port), and the M4 pass's own record stands unedited (M4_ROWS[103] seam:null — this row's voices ride its own block, as the grain carrier's did, never a forced M4 seam)",
    g.includes("skyStars = mkPoints(starField(state.realm)") &&
      g.includes("for (const g of SKY_GALAXIES)") &&
      g.includes("if (skyStars) skyStars.material.color.set(atmo.starTint);") &&
      g.includes("if (skyGalaxies) skyGalaxies.material.color.set(atmo.galaxyTint);") &&
      g.includes("if (skyGalaxies) skyGalaxies.rotation.y = galaxyDriftAngle(now / 1000);") &&
      g.includes('103: { fam: "M4-F2", feature: "Graphics #3 the sky & galaxies", seam: null'));

  return { pins };
}
