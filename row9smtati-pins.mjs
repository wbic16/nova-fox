// ROW9SMTATI (EE 4179): PIN-R9-* — Flight gate (row 9):
// the missing smell->colour (Sm), taste->shape (Ta) and
// TIME (Ti) legs, pre-registered.
// runRow9SmTaTi(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [...] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the base). On demo368 every leg pin
// (0-4) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow9SmTaTi(gameUrl) {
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

  let P = null;
  const pure = block("// ROW9SMTATI-BEGIN", "// ROW9SMTATI-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentSurfaceClass", "SCENT_CLASSES",
        pure + "\nreturn { ROW9_SMTATI, ROW9_FLIGHT_SURFACE, ROW9_TICK_MS, row9FlightScentClass, row9FlightHex, row9FlightShapeFrame, row9FlightTimeFrame, row9FlightRecord };")(
        H.shapeRecipe, W.scentSurfaceClass, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW9SMTATI-BEGIN");
  pin("PIN-R9-0: game3.js carries the ROW9SMTATI block in the carrier region (after ROW7TOSMTA-END, before stepGrains — outside the Q4/Q5 blocks); its record names row 9, legs Sm+Ta+Ti, and the flight gate / toggleFlight site",
    !!P && bi > g.indexOf("// ROW7TOSMTA-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW9_SMTATI.row === 9 && P.ROW9_SMTATI.legs === "Sm+Ta+Ti" &&
      /flight/i.test(P.ROW9_SMTATI.site) && /toggleFlight/i.test(P.ROW9_SMTATI.site));

  let sm1 = false, smNote = "";
  if (P) {
    const f = P.row9FlightShapeFrame({ airborneMs: 4000 });
    sm1 = P.ROW9_FLIGHT_SURFACE === "coin" &&
      P.row9FlightScentClass() === "S-METAL" && P.row9FlightScentClass() === W.scentSurfaceClass("coin") &&
      P.row9FlightHex() === W.SCENT_CLASSES["S-METAL"].hex && P.row9FlightHex() === 0xffa726 &&
      !!f && f.scentClass === "S-METAL" && f.hex === 0xffa726;
    smNote = `cls ${P.row9FlightScentClass()} hex ${P.row9FlightHex()}`;
  }
  pin("PIN-R9-1: the Sm leg is the flight license's own GROK-1B class: the license in hand is metal (M4B row 9 names its material fixed:M4, metal; Row 61's derivation), and scentSurfaceClass('coin') = S-METAL (the metal purse's own entry, anchor #ffa726); row9FlightHex takes the hex from SCENT_CLASSES itself (state-marked classes refused, no hand hex, no new surface row), and the flight frame wears that class and hex", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const a = P.row9FlightShapeFrame({ airborneMs: 0 }), b = P.row9FlightShapeFrame({ airborneMs: 4000 }),
      c = P.row9FlightShapeFrame({ airborneMs: 12000 }), d = P.row9FlightShapeFrame({ airborneMs: 999999 });
    const rec = H.shapeRecipe("credit", { twelfths: 4 });
    ta1 = !!a && !!b && !!c && !!d && !!rec &&
      a.twelfths === 0 && a.fill === 0 &&
      b.twelfths === 4 && Math.abs(b.fill - 4 / 12) < 1e-12 && b.filledSegments === 4 && b.segments === 12 &&
      b.family === "ANGULAR" && b.family === rec.family && b.primitive === "shield-hex" && b.primitive === rec.primitive &&
      b.verb === "FILL" && Math.abs(b.fill - rec.fill) < 1e-12 &&
      c.twelfths === 12 && c.fill === 1 && d.twelfths === 12 &&
      P.row9FlightShapeFrame(null) === null && P.row9FlightShapeFrame({}) === null &&
      P.row9FlightShapeFrame({ airborneMs: -5 }) === null && P.row9FlightShapeFrame({ airborneMs: "x" }) === null;
    taNote = b ? `4s tw ${b.twelfths} fill ${b.fill} fam ${b.family}` : "no frame";
  }
  pin("PIN-R9-2: the Ta frame is the flight's own quantity, purely read, and its shape resolves through the M6 resolver itself: row9FlightShapeFrame({airborneMs}) keys shapeRecipe('credit', {twelfths}) — family ANGULAR, primitive shield-hex, verb FILL — with twelfths keyed to the feature's own quantity, the seconds the fox has spent airborne (0 -> 0, 4 s -> 4, 12 s -> 12, capped at 12); invalid input resolves null", ta1, taNote);

  let ti1 = false, tiNote = "";
  if (P) {
    const eeOf = (ms) => 4000 + Math.floor(ms / 1000);
    const t = P.row9FlightTimeFrame(1000, 2, 11000, 12600, eeOf);
    const r1 = P.row9FlightRecord(null, 0, null, 5000);
    const r2 = r1 ? P.row9FlightRecord(r1.openedAt, r1.flights, r1.flightAt, 9000) : null;
    ti1 = P.ROW9_TICK_MS === 3200 && !!t &&
      t.openedEE === 4001 && t.ageS === 11 && t.flights === 2 &&
      Math.abs(t.phase - 0.5) < 1e-12 && t.nextS === 2 && t.seamMs === 3200 &&
      !!r1 && r1.openedAt === 5000 && r1.flights === 1 && r1.flightAt === 5000 &&
      !!r2 && r2.openedAt === 5000 && r2.flights === 2 && r2.flightAt === 9000 &&
      P.row9FlightTimeFrame(0, 1, 0, 100, eeOf) === null &&
      P.row9FlightTimeFrame(5000, 1, 5000, 4000, eeOf) === null &&
      P.row9FlightRecord(null, 0, null, 0) === null;
    tiNote = t ? `age ${t.ageS} phase ${t.phase} ee ${t.openedEE}` : "no time frame";
  }
  pin("PIN-R9-3: the Ti leg is the flight's own session record: row9FlightRecord opens the record at the first flight and renews it at each later flight (openedAt stands, flights count, flightAt moves); row9FlightTimeFrame reads that record against the live epoch clock — opening EE named, age in seconds, flight count, and a phase filling across ROW9_TICK_MS 3200 (DERIVED: the grant toast's own window in toggleFlight) since the last flight began; invalid records resolve null", ti1, tiNote);

  pin("PIN-R9-4: the frames are DRAWN on the flight's own HUD surface, never data-only: row9StepFlight (the ROW9-RUNTIME block beside toggleFlight's world) rides animate() beside row104StepPresence, tracks state.flying through row9FlightRecord, and row9RenderFlight draws the ba2-9 glyph and the ba2-9-time line into #topleft (dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass, fill height = the frame's FILL measure, fill wearing the license's own S-METAL accent through scentUiAccent, and the panel's dataset.row9scent naming the class), and the flightShape9 / flightTime9 play hooks expose both frames",
    g.includes("row9StepFlight(now); // ROW9") &&
      g.includes("function row9StepFlight(now)") && g.includes("function row9RenderFlight(frame, time)") &&
      g.includes("ba2-9-glyph") && g.includes("ba2-9-time") && g.includes("row9scent") &&
      g.includes("flightShape9: () => row9FlightShapeLast || null") &&
      g.includes("flightTime9: () => row9FlightTimeLast || null"));

  pin("PIN-R9-G (GUARD): row 9's shipped legs stand as shipped — toggleFlight still gates on flightUnlocked and sounds m5Seam(9, 'ui', 'accept') on the grant, M4_ROWS[9] seam:null stands unedited and M4B_ASSIGN[9] still names the purchase-board read-back seam (A7, fixed:M4) — this row's new legs ride the flight itself in animate(), never a forced or edited shipped seam",
    g.includes('9: { fam: "M4-F6", feature: "Flight gate", seam: null') &&
      g.includes('feature: "Flight gate", action: "A7", mat: "fixed:M4"') &&
      g.includes('m5Seam(9, "ui", "accept")') &&
      g.includes("const gate = flightUnlocked(eco, BACKEND.sessionPaid, BACKEND.purchaseRows, playerName);"));

  return { pins };
}
