// ROW62ALL6 (EE 4193): PIN-R62-* — Door-harness fix (row 62):
// the telling door's check made real, all six legs (Si, So, To,
// Sm, Ta, Ti), pre-registered.
// runRow62All6(gameUrl) reads one tree's game3.js (+ its world.js
// beside it) and returns { pins: [...] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base this item builds on). On demo368
// every leg pin (0-6) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow62All6(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };
  const lineOf = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n", i); return j < 0 ? "" : g.slice(i, j); };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  let Q6 = null;
  try {
    const q6 = block("// Q6-BEGIN", "// Q6-END");
    if (q6) Q6 = new Function(q6 + "; return { surfaceRecipe };")();
  } catch (err) { Q6 = null; }

  let P = null;
  const pure = block("// ROW62ALL6-BEGIN", "// ROW62ALL6-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentSurfaceClass", "SCENT_CLASSES",
        pure + "\nreturn { ROW62_ALL6, ROW62_WAYS, ROW62_FRESH_MS, ROW62_FLASH_MS, ROW62_HISTORY, row62DoorWays, row62DoorCheck, row62DoorScentClass, row62DoorHex, row62DoorShapeFrame, row62DoorRecord, row62DoorTimeFrame, row62DoorFlashK };")(
        H.shapeRecipe, W.scentSurfaceClass, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }
  const good = { standing: true, plaqueBound: true, gableScale: 0.55, gableExpect: 0.55, lightTrue: true, panelReady: true, chartReadable: true, waitingReadable: true };

  const bi = g.indexOf("// ROW62ALL6-BEGIN");
  pin("PIN-R62-0: game3.js carries the ROW62ALL6 block in the carrier region (after ROW10SMTATI-END, before stepGrains — outside the Q4/Q6 blocks and outside the BA-1 wiring block); its record names row 62, all six legs, and the telling door's approach re-read site (doorStep / ba1CheckRecord)",
    !!P && bi > g.indexOf("// ROW10SMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW62_ALL6.row === 62 && P.ROW62_ALL6.legs === "Si+So+To+Sm+Ta+Ti" &&
      /doorStep/.test(P.ROW62_ALL6.site) && /ba1CheckRecord/.test(P.ROW62_ALL6.site));

  // Si: the check reads the door's own facts and the surface presents the result.
  let si = false, siNote = "";
  if (P && Q6) {
    const ok = P.row62DoorCheck(good);
    const bad = P.row62DoorCheck({ ...good, lightTrue: false });
    const bad2 = P.row62DoorCheck({ ...good, gableScale: 1, waitingReadable: false });
    const rec = P.row62DoorRecord(null, bad, 5000);
    const dt = P.row62DoorTimeFrame(rec, 8000, (ms) => 4100 + Math.floor(ms / 1000));
    const d = Q6.surfaceRecipe("provingdoor", { checks: { passed: bad.passed, failed: bad.failed, walked: bad.walked, gaveWay: bad.gaveWay, ageS: dt.ageS }, tellingsRead: 4, tellingsWaiting: 1, doorTime: dt });
    const dOk = Q6.surfaceRecipe("provingdoor", { checks: { passed: 6, failed: 0, walked: 6, gaveWay: [], ageS: 0 }, tellingsRead: 0, tellingsWaiting: 0, doorTime: P.row62DoorTimeFrame(P.row62DoorRecord(null, ok, 5000), 5000, null) });
    si = P.ROW62_WAYS.length === 6 && !!ok && ok.passed === 6 && ok.failed === 0 && ok.walked === 6 && ok.gaveWay.length === 0 &&
      !!bad && bad.passed === 5 && bad.failed === 1 && bad.gaveWay[0] === "the doorway light tells true" &&
      !!bad2 && bad2.failed === 2 && P.row62DoorCheck(null) === null && P.row62DoorCheck({}).failed === 6 &&
      !!d && d.danger === true && d.accent === "S-DANGER" && d.lines[0].startsWith("Walked 6 ways: 5 held, 1 gave way — last checked 3 seconds ago") &&
      d.lines.includes("Gave way: the doorway light tells true.") && d.lines.includes("Checked 1 time this visit, first in epoch 4105.") &&
      d.lines.includes("The check stays fresh 17 more seconds.") &&
      !!dOk && dOk.danger === false && dOk.accent === "S-GLIMMER" && dOk.lines[0] === "Walked 6 ways: 6 held, 0 gave way — checked just now." &&
      dOk.lines[0] !== "The way has not been checked yet this visit.";
    siNote = d ? d.lines.join(" | ") : "no descriptor";
  }
  pin("PIN-R62-1: the Si leg is the check's result itself: row62DoorCheck walks the six ways of the door's own standing state (stands / plaque / gable / light / panel / tellings) and the provingdoor descriptor — the plaque's and the report's lines — presents it: 'Walked 6 ways: N held, M gave way — checked just now / last checked N seconds ago', the way that gave way named in player words, the visit's check count with its opening epoch and the freshness left; a way giving way renders the S-DANGER state; the honest-empty 'not checked yet' line is gone once a check stands", si, siNote);

  let sm = false, smNote = "";
  if (P) {
    const f0 = P.row62DoorShapeFrame({ walked: 6, passed: 6 }), f1 = P.row62DoorShapeFrame({ walked: 6, passed: 5 });
    sm = P.row62DoorScentClass(0) === "S-GLIMMER" && P.row62DoorScentClass(0) === W.scentSurfaceClass("frame") &&
      P.row62DoorHex(0) === W.SCENT_CLASSES["S-GLIMMER"].hex && W.SCENT_CLASSES["S-GLIMMER"].state !== true &&
      P.row62DoorScentClass(1) === "S-DANGER" && W.SCENT_CLASSES["S-DANGER"].state === true &&
      P.row62DoorHex(2) === W.SCENT_CLASSES["S-DANGER"].hex &&
      !!f0 && f0.scentClass === "S-GLIMMER" && !!f1 && f1.scentClass === "S-DANGER" &&
      P.ROW62_FLASH_MS === 900 && P.row62DoorFlashK(0) === 1 && Math.abs(P.row62DoorFlashK(450) - 0.5) < 1e-12 && P.row62DoorFlashK(900) === 0 && P.row62DoorFlashK(-1) === 0;
    smNote = `rest ${P.row62DoorScentClass(0)} gave-way ${P.row62DoorScentClass(1)}`;
  }
  pin("PIN-R62-2: the Sm leg is GROK-1B's class for the door: the door is a frame — scentSurfaceClass('frame') = S-GLIMMER (BA-1's spec class; row 1's glow wears the same class on the same door: colour does not lie), hex from SCENT_CLASSES itself; S-DANGER only as the state overlay while a way gave way, never resting; the check event's class flash fades over ROW62_FLASH_MS 900", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const fresh = P.row62DoorShapeFrame({ walked: 6, passed: 6 });
    const stale = P.row62DoorShapeFrame({ walked: 6, passed: 6, stale: true });
    const split = P.row62DoorShapeFrame({ walked: 6, passed: 4, stale: true });
    const rec = H.shapeRecipe("credit", { twelfths: 8 });
    ta = !!fresh && fresh.family === "POINTED" && fresh.verb === "FILL" && fresh.twelfths === 12 && fresh.fill === 1 &&
      !!stale && stale.verb === "NOTCH" && stale.fill === 1 &&
      !!split && split.verb === "SPLIT" && split.twelfths === 8 && Math.abs(split.fill - rec.fill) < 1e-12 && split.segments === rec.segments && split.filledSegments === 8 &&
      ["FILL", "NOTCH", "SPLIT"].every((v) => ["SHRINK", "FILL", "NOTCH", "TURN", "SPLIT"].includes(v)) &&
      P.row62DoorShapeFrame(null) === null && P.row62DoorShapeFrame({ walked: 0, passed: 0 }) === null;
    taNote = split ? `split tw ${split.twelfths} verb ${split.verb}` : "no frame";
  }
  pin("PIN-R62-3: the Ta frame is POINTED (BA-1's family for this door, GROK-1C's arch) and changes only by GROK-1C verbs: FILL in twelfths of the ways that held (shapeRecipe('credit') measure) while fresh and whole; NOTCH once the check is stale (owed a fresh walk); SPLIT while a way gave way; invalid input resolves null", ta, taNote);

  let ti = false, tiNote = "";
  if (P) {
    const eeOf = (ms) => 4000 + Math.floor(ms / 1000);
    const ok = P.row62DoorCheck(good), bad = P.row62DoorCheck({ ...good, panelReady: false });
    const r1 = P.row62DoorRecord(null, ok, 5000);
    const r2 = P.row62DoorRecord(r1, bad, 9000);
    let rn = r2; for (let k = 0; k < 10; k++) rn = P.row62DoorRecord(rn, ok, 10000 + k * 1000);
    const t = P.row62DoorTimeFrame(r2, 19000, eeOf);
    const ts = P.row62DoorTimeFrame(r2, 29000, eeOf);
    ti = P.ROW62_FRESH_MS === 20000 && P.ROW62_HISTORY === 6 &&
      !!r1 && r1.openedAt === 5000 && r1.checks === 1 && r1.checkAt === 5000 && r1.history.length === 1 &&
      !!r2 && r2.openedAt === 5000 && r2.checks === 2 && r2.checkAt === 9000 && r2.failed === 1 && r2.history.length === 2 &&
      rn.checks === 12 && rn.history.length === 6 && rn.history[0].at === 14000 &&
      !!t && t.openedEE === 4005 && t.ageS === 10 && t.sinceOpenS === 14 && t.checks === 2 && Math.abs(t.phase - 0.5) < 1e-12 && t.stale === false && t.nextS === 10 &&
      t.history.length === 2 && t.history[0].ageS === 14 && t.history[0].held === true && t.history[1].ageS === 10 && t.history[1].held === false &&
      !!ts && ts.stale === true && ts.phase === 1 && ts.nextS === 0 && ts.ageS === 20 &&
      P.row62DoorTimeFrame(null, 1000, eeOf) === null && P.row62DoorTimeFrame(r2, 8000, eeOf) === null &&
      P.row62DoorRecord(null, null, 1000) === null && P.row62DoorRecord(null, ok, 0) === null;
    tiNote = t ? `age ${t.ageS} phase ${t.phase} ee ${t.openedEE} hist ${t.history.length}` : "no time frame";
  }
  pin("PIN-R62-4: the Ti leg is the visit's check history: row62DoorRecord opens at the first check this visit and renews at each later one (openedAt stands, checks count, checkAt moves, the last ROW62_HISTORY 6 results kept); row62DoorTimeFrame reads it against the live epoch clock — opening EE, age since the last check, the freshness phase across ROW62_FRESH_MS 20000 (DERIVED: the report's standing 20 s re-read), stale past it, and each kept result's own age; invalid records resolve null", ti, tiNote);

  // So + To: the check's own voice and the touch at the door's frame.
  let so = false, soNote = "";
  const rt = block("// ROW62-RUNTIME-BEGIN", "// ROW62-RUNTIME-END");
  if (rt) {
    try {
      const voiceSrc = funcBody("playRow62Voice");
      const V = new Function("materialForBlockName", voiceSrc + "\nreturn playRow62Voice;")((n) => (n === "WOOD" ? "M2" : "M6"));
      const calls = [];
      const kit = { ctx: {}, muted: false, stats: {}, impactSound(m, a, f) { calls.push([m, a, f].join("/")); return { m, a, f }; } };
      V(kit, "to", true); V(kit, "so", true); V(kit, "so", false);
      so = calls.join(",") === "M2/A4/0.4,M8/A10/0.3,M8/A9/0.4" && kit.stats.doorChecks62 === 2 && kit.stats.doorTouches62 === 1 &&
        V(null, "so", true) === null && V(kit, "nope", true) === null &&
        funcBody("row62DoorCheckFire").includes('playRow62Voice(kit, "to", check.failed === 0)') &&
        funcBody("row62DoorCheckFire").includes('playRow62Voice(kit, "so", check.failed === 0)');
      soNote = calls.join(",");
    } catch (err) { so = false; soNote = String(err); }
  }
  pin("PIN-R62-5: the So and To legs sound at the check event itself: row62DoorCheckFire plays playRow62Voice 'to' — the M2 wood placement thock (A4, BA-1's spec force 0.4) on the door's own frame material (materialForBlockName('WOOD')) — then 'so' — the M8 glimmer held hum (A10, 0.3) when every way held, the M8 break (A9, 0.4) when one gave way — counted in sfx.stats.doorTouches62 / doorChecks62", so, soNote);

  // The null-return path is gone for a worked visit; the seams stand on the player path.
  let nul = false, nulNote = "";
  if (pure && rt && H) {
    try {
      const src = pure + "\nvar row62DoorRec = null;\n" + funcBody("row62DoorCheckRecord") + "\n" + lineOf("ba1CheckRecord") +
        "\nreturn { set: (r) => { row62DoorRec = r; }, ba1CheckRecord, row62DoorRecord, row62DoorCheck };";
      const N = new Function("shapeRecipe", "scentSurfaceClass", "SCENT_CLASSES", "epochEE", src)(H.shapeRecipe, W.scentSurfaceClass, W.SCENT_CLASSES, (ms) => 4200);
      const before = N.ba1CheckRecord("door");
      N.set(N.row62DoorRecord(null, N.row62DoorCheck(good), Date.now()));
      const after = N.ba1CheckRecord("door");
      nul = before === null && !!after && after.passed === 6 && after.failed === 0 && after.walked === 6 && after.checks === 1 && !!after.doorTime && after.doorTime.openedEE === 4200 &&
        ["touch", "ladder", "contact"].every((s) => N.ba1CheckRecord(s) === null) &&
        !g.includes("function ba1CheckRecord(system) { return null; }");
      nulNote = `before ${before} after ${after ? after.passed + "/" + after.walked : after}`;
    } catch (err) { nul = false; nulNote = String(err); }
  }
  const ds = funcBody("doorStep");
  pin("PIN-R62-6: the null-return path is provably gone for a visit in which the door was worked: ba1CheckRecord('door') answers row62DoorCheckRecord — null before the first check, the record (passed / failed / walked / checks / the time frame) after — while touch / ladder / contact still answer null; and the seams stand on the player path: doorStep calls row62DoorCheckStep(d, now) on the line before ba1DoorPlaqueStep(d), ba1DrawDoorPlaque draws row62DrawPlaqueGlyph, ba1RenderProving renders row62RenderSection for provingdoor, animate() runs row62StepDoorCheck, and the doorCheck62 / doorShape62 play hooks expose the record and frame",
    nul && ds.indexOf("row62DoorCheckStep(d, performance.now());") >= 0 && ds.indexOf("row62DoorCheckStep(d, performance.now());") < ds.indexOf("ba1DoorPlaqueStep(d);") &&
      funcBody("row62DoorCheckStep").includes("if (d > 4.5) { row62DoorArmed = true; return null; }") &&
      funcBody("ba1DrawDoorPlaque").includes("row62DrawPlaqueGlyph(c, cv, performance.now());") &&
      funcBody("ba1RenderProving").includes('if (kind === "provingdoor") row62RenderSection(sec, facts);') &&
      funcBody("animate").includes("row62StepDoorCheck(now);") &&
      g.includes("doorCheck62: () =>") && g.includes("doorShape62: () => row62DoorShapeLast || null"), nulNote);

  pin("PIN-R62-G (GUARD): the door's shipped neighbours stand as shipped — BA-1's provingdoor spec line (S-GLIMMER, POINTED, ui/door, door/A4/0.4), the plaque's re-arm step (ba1DoorPlaqueStep's 4.5 law), buildTellingDoor building the plaque, doorStep's offer re-arm and offer edge, and row 1's toggleIdeas door-sound edge line — this row's legs ride the door's approach, never an edited shipped seam",
    g.includes('provingdoor: { row: 62, title: "The telling door", accent: "S-GLIMMER", shapeFamily: "POINTED",\n    sound: { family: "ui", arg: "door" }, touch: { material: "door", action: "A4", force: 0.4 } },') &&
      funcBody("ba1DoorPlaqueStep") === 'function ba1DoorPlaqueStep(d) {\n  if (d > 4.5) { ba1PlaqueArmed = true; return; }\n  if (ba1PlaqueArmed !== false) { ba1PlaqueArmed = false; ba1DrawDoorPlaque(); }\n}' &&
      funcBody("buildTellingDoor").includes("ba1BuildDoorPlaque(tellingDoor);") &&
      ds.includes("if (d > 4.5) doorArmed = true;") && ds.includes('if (d < 2.3 && doorArmed && panel && panel.style.display !== "block") {') &&
      funcBody("toggleIdeas").includes('if (show && !m5DoorWas) m5Seam(1, "ui", "door");'));

  return { pins };
}
