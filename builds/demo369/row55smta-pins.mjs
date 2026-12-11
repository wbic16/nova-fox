// ROW-55-SMTA (EE 3996): PIN-R55-* — F-GAME-95, a landed strike
// visibly lands (row 55): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow55SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and returns
// { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree
// (every pin must pass) and on pristine demo368 (the base). On
// demo368 every leg pin (0-4) must FAIL by name and the GUARD
// must PASS.
import { readFileSync } from "node:fs";

export async function runRow55SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  // --- The Q4/M6 region supplies shapeRecipe (the row51 pins idiom) ---
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  // --- The pure block, run against the tree's own vocabulary ---
  let P = null;
  const pure = block("// ROW55SMTA-BEGIN", "// ROW55SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW55_SMTA, row55StruckScentClass, row55StruckHex, row55StrikeShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW55SMTA-BEGIN");
  pin("PIN-R55-0: game3.js carries the ROW55SMTA block inside the Q4/M6 region (after ROW51SMTA-END, before Q4-END); its record names row 55, legs Sm+Ta, kind landed-strike, and the m5LandedStrikeRows site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW51SMTA-END") &&
      P.ROW55_SMTA.row === 55 && P.ROW55_SMTA.legs === "Sm+Ta" && P.ROW55_SMTA.kind === "landed-strike" &&
      /m5LandedStrikeRows/.test(P.ROW55_SMTA.site));

  // --- Sm: the struck body answers in the struck kind's own GROK-1B class ---
  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row55StruckScentClass("husk") === "S-EMBER" && P.row55StruckScentClass("husk") === W.scentClassFor("husk") &&
      P.row55StruckScentClass("bouncer") === "S-METAL" && P.row55StruckScentClass("guardian") === "S-METAL" &&
      P.row55StruckScentClass("wisp") === "S-COLD" && P.row55StruckScentClass("smallone") === "S-GLIMMER" &&
      P.row55StruckHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row55StruckHex("bouncer") === 0xffa726 &&
      P.row55StruckHex("husk") === W.SCENT_CLASSES["S-EMBER"].hex && P.row55StruckHex("husk") === 0xff5a00 &&
      !W.SCENT_CLASSES["S-METAL"].state && !W.SCENT_CLASSES["S-EMBER"].state &&
      P.row55StruckScentClass("dragon") === null && P.row55StruckHex("dragon") === null &&
      P.row55StruckScentClass(null) === null && P.row55StruckScentClass(42) === null;
    smNote = `husk ${P.row55StruckScentClass("husk")} bouncer ${P.row55StruckScentClass("bouncer")}`;
  }
  pin("PIN-R55-1: the Sm frame's colour comes from GROK-1B's own kind table for the struck kind itself (the row's own M4 entry names its material 'kind'): row55StruckScentClass(kind) = scentClassFor(kind) (husk S-EMBER, bouncer/guardian S-METAL, wisp S-COLD, smallone S-GLIMMER), row55StruckHex() = SCENT_CLASSES[cls].hex (anchors #ffa726 / #ff5a00), never a hand-written hex, never a state-marked class, and an unclassed kind answers null", sm1, smNote);

  // --- Ta: the frame is the struck kind's own M6 silhouette, filled by the streak ---
  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row55StrikeShapeFrame({ kind: "husk", streak: 1 });
    const f6 = P.row55StrikeShapeFrame({ kind: "husk", streak: 6 });
    const f12 = P.row55StrikeShapeFrame({ kind: "husk", streak: 12 });
    const f30 = P.row55StrikeShapeFrame({ kind: "husk", streak: 30 });
    const rec = H.shapeRecipe("monster:husk");
    ta1 = !!f1 && !!f6 && !!f12 && !!f30 && !!rec &&
      rec.family === "BEAST" && rec.primitive === "monster-husk" &&
      f6.verb === "FILL" && f6.family === "BEAST" && f6.family === rec.family &&
      f6.primitive === "monster-husk" && f6.primitive === rec.primitive &&
      f6.silhouetteKey === rec.silhouetteKey &&
      f1.filledSegments === 1 && f6.filledSegments === 6 && f12.filledSegments === 12 && f30.filledSegments === 12 &&
      f1.fill === 1 / 12 && f6.fill === 0.5 && f12.fill === 1 && f30.fill === 1 &&
      f6.segments === 12 && f6.streak === 6 && f30.streak === 30 && f6.kind === "husk" &&
      f6.scentClass === "S-EMBER" && f6.hex === 0xff5a00 &&
      P.row55StrikeShapeFrame(null) === null && P.row55StrikeShapeFrame({}) === null &&
      P.row55StrikeShapeFrame({ kind: "husk" }) === null &&
      P.row55StrikeShapeFrame({ kind: "husk", streak: 0 }) === null &&
      P.row55StrikeShapeFrame({ kind: "husk", streak: -3 }) === null &&
      P.row55StrikeShapeFrame({ kind: "husk", streak: "x" }) === null &&
      P.row55StrikeShapeFrame({ kind: "dragon", streak: 3 }) === null &&
      P.row55StrikeShapeFrame(42) === null;
    taNote = f6 ? `streak6 fill ${f6.fill} filled ${f6.filledSegments} prim ${f6.primitive}` : "no frame";
  }
  pin("PIN-R55-2: the Ta frame resolves through the M6 resolver itself: row55StrikeShapeFrame({kind, streak}) keys shapeRecipe('monster:'+kind) to the landed strike's own quantity — the consecutive-hit streak the shipped Q2 A3 line already counts at this event, capped at the frame's 12 segments — verb FILL, family BEAST, primitive monster-<kind>, the kind's own silhouette key, fill = twelfths of the streak, the frame carries the row's Sm class and hex for the same kind, and garbage (no kind, unclassed kind, no/zero/negative/non-numeric streak) answers null", ta1, taNote);

  // --- Sm rendered: the struck body flashes in its own class colour ---
  const msr = funcBody("m5LandedStrikeRows");
  pin("PIN-R55-3: the Sm leg is rendered, not data-only. m5LandedStrikeRows (the recorder both landed-strike sites call inside their landed branch) fires row55StruckStrike on the line beside the Row 84 line, typeof-guarded in the harness idiom; the runtime step draws one additive halo sprite per struck mesh, tinted with the frame's own SCENT_CLASSES hex, its opacity the M3 distance-law flash (row55FlashK over ROW55_FLASH_MS), hidden when the flash is spent",
    msr.includes('if (typeof row55StruckStrike === "function") row55StruckStrike(m,') &&
      g.includes("function row55StepHalo(m, mesh, now)") &&
      g.includes("row55StepHalo(m, mesh, now);") &&
      g.includes("color: frame.hex") &&
      g.includes("u.row55Halo.material.opacity = k;") &&
      g.includes("function row55FlashK(ageMs, distBlocks)"));

  // --- Ta rendered: the halo stands at the frame's fill, the frame recorded on the mesh ---
  pin("PIN-R55-4: the Ta leg is rendered, not data-only. The runtime step scales the struck body's halo by the frame's own FILL measure (row55HaloScale(frame): the halo stands fuller as the streak fills its twelfths), records the frame on the mesh (userData.strikeShape55 while the flash lives, null at rest), beside Row 124's strikeNotch record which stands intact, and the play hook exposes the recorded frame per monster id",
    g.includes("sp.scale.setScalar(row55HaloScale(frame));") &&
      g.includes("u.strikeShape55 = frame;") &&
      g.includes("u.strikeShape55 = null;") &&
      g.includes("mesh.userData.strikeNotch = notch124 && notch124.active ? notch124 : null;") &&
      g.includes("strikeShape55: (id) => row55StrikeFrameFor(id)"));

  // --- GUARD: the row's shipped legs stand as shipped ---
  pin("PIN-R55-G (GUARD): row 55's shipped legs stand as shipped — m4StrikeContact still fires m4Touch(55) at the landed blow (the row's To), both strike sites still sound the A1 impact in the struck kind's material (the row's So, beside m5LandedStrikeRows' own record), syncMonsterMeshes still poses the struck mesh from strikeFlinchPose (the row's Si), and monsterHitAt is still written at the landed strike (the flinch/heat clock, the row's Ti carrier)",
    funcBody("m4StrikeContact").includes("m4Touch(55, c);") &&
      g.includes('sfx.impactSound(materialForKind(m.kind), "A1", swingLanded);') &&
      g.includes('sfx.impactSound(materialForKind(best.kind), "A1", swingLanded);') &&
      msr.includes('m5Seam(55, "own")') &&
      g.includes("const sfPose = strikeFlinchPose(m.strikeFlinchTicks || 0, m.kind);") &&
      g.includes("monsterHitAt.set(m.id, performance.now());") &&
      g.includes("monsterHitAt.set(best.id, performance.now());"));

  return { pins };
}
