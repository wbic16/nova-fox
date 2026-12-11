// ROW-43-SMTA (EE 3968): PIN-R43-* — the water cue (F-GAME-85,
// row 43): the missing smell->colour (Sm) and taste->shape (Ta)
// legs, pre-registered. runRow43SmTa(gameUrl) reads one tree's
// game3.js (+ its world.js beside it) and returns
// { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree
// (every pin must pass) and on pristine demo368 (the base). On
// demo368 every leg pin (0-4) must FAIL by name and the GUARD
// must PASS.
import { readFileSync } from "node:fs";

export async function runRow43SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  // --- The Q4/M6 region supplies shapeRecipe (the row33 pins idiom) ---
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  // --- The pure block, run against the tree's own vocabulary ---
  let P = null;
  const pure = block("// ROW43SMTA-BEGIN", "// ROW43SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW43_SMTA, ROW43_WASH_BLOCK, ROW43_SILHOUETTE_KEY, row43WashScentClass, row43WashHex, row43WashShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW43SMTA-BEGIN");
  pin("PIN-R43-0: game3.js carries the ROW43SMTA block inside the Q4/M6 region (after ROW102-END, before Q4-END — the row33/66/102 placement, whose boundary guard bars only impactRecipe/sfx calls this block never makes); its record names row 43, legs Sm+Ta, kind water-cue, and the river-entry latch + stepWater sites",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW102-END") &&
      P.ROW43_SMTA.row === 43 && P.ROW43_SMTA.legs === "Sm+Ta" && P.ROW43_SMTA.kind === "water-cue" &&
      /riverEntryStep/.test(P.ROW43_SMTA.site) && /stepWater/.test(P.ROW43_SMTA.site));

  // --- Sm: the cue's colour is water's own GROK-1B class ---
  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.ROW43_WASH_BLOCK === "WATER" &&
      W.scentSurfaceClass("water") === null && W.scentSurfaceClass("river") === null &&
      W.scentClassForBlock("WATER") === "S-WATER" &&
      P.row43WashScentClass() === "S-WATER" && P.row43WashScentClass() === W.scentClassForBlock("WATER") &&
      P.row43WashHex() === W.SCENT_CLASSES["S-WATER"].hex && P.row43WashHex() === 0x6888e8 &&
      !W.SCENT_CLASSES["S-WATER"].state;
    smNote = `cls ${P.row43WashScentClass()} hex ${P.row43WashHex()}`;
  }
  pin("PIN-R43-1: the Sm frame's colour comes from GROK-1B's own table for water: there is no surface row for water/river (scentSurfaceClass answers null for both — no new surface row is added), so the cue resolves the shipped WATER block class, scentClassForBlock('WATER') = S-WATER (the sea and Delta's river are its source, world.js's own words), and row43WashHex() = SCENT_CLASSES['S-WATER'].hex (anchor #6888e8), never a hand-written hex and never a state-marked class", sm1, smNote);

  // --- Ta: the frame is the M6 resolver's FILL of the wash strength ---
  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row43WashShapeFrame({ strength: 1, pulses: 1 });
    const fh = P.row43WashShapeFrame({ strength: 0.5, pulses: 2 });
    const fq = P.row43WashShapeFrame({ strength: 0.25, pulses: 0 });
    const f0 = P.row43WashShapeFrame({ strength: 0, pulses: 0 });
    const rec = H.shapeRecipe("credit", { twelfths: 12 });
    ta1 = !!f1 && !!fh && !!fq && !!f0 && !!rec &&
      f1.verb === "FILL" && f1.family === "ANGULAR" && f1.family === rec.family &&
      f1.silhouetteKey === P.ROW43_SILHOUETTE_KEY &&
      f1.filledSegments === 12 && f1.fill === 1 && Math.abs(f1.arc - Math.PI * 2) < 1e-12 && f1.rippleScale === 1.5 &&
      fh.filledSegments === 6 && fh.fill === 0.5 && Math.abs(fh.arc - Math.PI) < 1e-12 && fh.rippleScale === 1.1 &&
      fq.filledSegments === 3 && fq.fill === 0.25 &&
      f0.filledSegments === 0 && f0.fill === 0 && f0.arc === 0 && f0.rippleScale === 0.7 &&
      f1.scentClass === "S-WATER" && f1.hex === 0x6888e8 && f1.strength === 1 &&
      P.row43WashShapeFrame({ strength: 2 }).filledSegments === 12 &&
      P.row43WashShapeFrame(null) === null && P.row43WashShapeFrame({}) === null &&
      P.row43WashShapeFrame({ strength: "x" }) === null && P.row43WashShapeFrame(42) === null;
    taNote = f1 ? `full fill ${f1.fill} seg ${f1.filledSegments} scale ${f1.rippleScale}` : "no frame";
  }
  pin("PIN-R43-2: the Ta frame resolves through the M6 resolver itself: row43WashShapeFrame(cue) keys shapeRecipe('credit', {twelfths}) to the cue's own strength (the M2 carrier: 1 at entry/pulse, cooling on the thermal tick) — verb FILL, family ANGULAR, twelfths = round(strength x 12) clamped (strength 1 -> 12/full arc/rippleScale 1.5, 0.5 -> 6, 0.25 -> 3, 0 -> 0), the frame carries the row's Sm class and hex, and garbage answers null", ta1, taNote);

  // --- Sm rendered: the ripple ring wears the class colour at the cue ---
  const fire = funcBody("row43WashFire");
  pin("PIN-R43-3: the Sm leg is rendered, not data-only. The river-entry latch calls row43WashFire() on the line after washCueEnter (the cue's own entry edge, beside its shipped beat/toast/touches); row43WashFire builds the ripple ring with the frame's own hex, re-sets a live ring's colour from the frame (setHex), adds it to the scene at the fox's position on the water plane, and records scentClass on the ring's userData",
    g.includes("row43WashFire(); // Row 43 Sm+Ta (EE 3968)") &&
      fire.includes("const frame = row43WashShapeFrame(xsWashCue);") &&
      fire.includes("color: frame.hex") &&
      fire.includes("washRipple43.material.color.setHex(frame.hex);") &&
      fire.includes("scene.add(washRipple43);") &&
      fire.includes("washRipple43.userData.scentClass = frame.scentClass;") &&
      fire.includes("waterSurfaceY(state.realm"));

  // --- Ta rendered: the ring's arc/scale follow the frame every frame ---
  const step = funcBody("row43StepWashRipple");
  const stepWater = funcBody("stepWater");
  pin("PIN-R43-4: the Ta leg is rendered, not data-only. stepWater calls row43StepWashRipple(now) beside stepWaterLife; the step re-reads the frame from xsWashCue every frame, re-fires at the fox when the cue's pulse count advances (the wade cadence re-fire), rebuilds the ring geometry with thetaLength = the frame's arc when filledSegments changes, scales the ring by the frame's rippleScale, fades opacity by the cooling strength, hides the ring when the cue has cooled out, and records the frame in washShape43 and on the ring's userData (shapeFamily / shapeVerb / silhouetteKey / filledSegments)",
    stepWater.includes("row43StepWashRipple(now); // Row 43 Sm+Ta (EE 3968)") &&
      step.includes("const frame = row43WashShapeFrame(xsWashCue);") &&
      step.includes("xsWashCue.pulses !== washPulses43") &&
      step.includes("new THREE.RingGeometry(0.42, 0.52, 48, 1, 0, Math.max(0.0001, frame.arc))") &&
      step.includes("washRipple43.scale.setScalar(frame.rippleScale);") &&
      step.includes("washRipple43.material.opacity = 0.6 * frame.strength;") &&
      step.includes("washShape43 = frame;") &&
      step.includes("washRipple43.userData.shapeVerb = frame.verb;") &&
      step.includes("washRipple43.userData.silhouetteKey = frame.silhouetteKey;"));

  // --- GUARD: the row's shipped legs stand as shipped ---
  pin("PIN-R43-G (GUARD): row 43's shipped legs stand as shipped — the entry latch still fires m4Touch(66)/m4Touch(102), playBeat('BEAT-wash') and the toast beside washCueEnter, the wade pulse still re-fires m4Touch(66) on washCueWade and washCueLeave still stops the clock out of the channel, WADE_PULSE_MS still stands at 960 in world.js, and stepWaterLife still runs the S-WATER scent source (the WATER feature's own leg, untouched)",
    g.includes("m4Touch(66, {}); m4Touch(102, {});") &&
      g.includes('playBeat("BEAT-wash")') &&
      g.includes('toast(BEAT_LINES["BEAT-wash"], 4000)') &&
      g.includes("washCueEnter(xsWashCue, performance.now())") &&
      g.includes("if (washCueWade(xsWashCue, performance.now())) m4Touch(66, {});") &&
      g.includes("else washCueLeave(xsWashCue);") &&
      W.WADE_PULSE_MS === 960 &&
      funcBody("stepWaterLife").includes('scentSrEncounterForClass("S-WATER")'));

  return { pins };
}
