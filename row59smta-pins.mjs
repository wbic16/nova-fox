// ROW-59-SMTA (EE 4021): PIN-R59-* — F-GAME-97 threat presentation
// (first form) (row 59): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow59SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368 (the
// base). On demo368 every leg pin (0-4) must FAIL by name and
// the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow59SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// ROW59SMTA-BEGIN", "// ROW59SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW59_SMTA, row59ThreatScentClass, row59ThreatHex, row59ThreatShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW59SMTA-BEGIN");
  pin("PIN-R59-0: game3.js carries the ROW59SMTA block inside the Q4/M6 region (after ROW58SMTA-END, before Q4-END); its record names row 59, legs Sm+Ta, kind threat-stance, and the syncMonsterMeshes stance site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW58SMTA-END") &&
      P.ROW59_SMTA.row === 59 && P.ROW59_SMTA.legs === "Sm+Ta" && P.ROW59_SMTA.kind === "threat-stance" &&
      /syncMonsterMeshes/.test(P.ROW59_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row59ThreatScentClass("husk") === "S-EMBER" && P.row59ThreatScentClass("husk") === W.scentClassFor("husk") &&
      P.row59ThreatScentClass("bouncer") === "S-METAL" && P.row59ThreatScentClass("guardian") === "S-METAL" &&
      P.row59ThreatScentClass("wisp") === "S-COLD" && P.row59ThreatScentClass("smallone") === "S-GLIMMER" &&
      P.row59ThreatHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row59ThreatHex("bouncer") === 0xffa726 &&
      P.row59ThreatHex("husk") === W.SCENT_CLASSES["S-EMBER"].hex && P.row59ThreatHex("husk") === 0xff5a00 &&
      !W.SCENT_CLASSES["S-METAL"].state && !W.SCENT_CLASSES["S-EMBER"].state &&
      P.row59ThreatScentClass("dragon") === null && P.row59ThreatHex("dragon") === null &&
      P.row59ThreatScentClass(null) === null && P.row59ThreatScentClass(42) === null;
    smNote = `husk ${P.row59ThreatScentClass("husk")} bouncer ${P.row59ThreatScentClass("bouncer")}`;
  }
  pin("PIN-R59-1: the Sm frame's colour comes from GROK-1B's own kind table for the threatening kind itself (the row's own M4 entry names its material 'kind'): row59ThreatScentClass(kind) = scentClassFor(kind) (husk S-EMBER, bouncer/guardian S-METAL, wisp S-COLD, smallone S-GLIMMER), row59ThreatHex() = SCENT_CLASSES[cls].hex (anchors #ffa726 / #ff5a00), never a hand-written hex, never a state-marked class (the shared S-DANGER hit-heat is refused), and an unclassed kind answers null", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const full = { active: true, leanRad: 0.18, crouchFrac: 0.12, shift: 0.14 };
    const half = { active: true, leanRad: 0.09, crouchFrac: 0.06, shift: 0.07 };
    const quarter = { active: true, leanRad: 0.045, crouchFrac: 0.03, shift: 0.035 };
    const threeq = { active: true, leanRad: 0.135, crouchFrac: 0.09, shift: 0.105 };
    const f1 = P.row59ThreatShapeFrame({ kind: "husk", stance: full });
    const f2 = P.row59ThreatShapeFrame({ kind: "husk", stance: half });
    const f3 = P.row59ThreatShapeFrame({ kind: "husk", stance: quarter });
    const f4 = P.row59ThreatShapeFrame({ kind: "husk", stance: threeq });
    const rec = H.shapeRecipe("monster:husk");
    ta1 = !!f1 && !!f2 && !!f3 && !!f4 && !!rec &&
      rec.family === "BEAST" && rec.primitive === "monster-husk" &&
      f1.verb === "FILL" && f1.family === "BEAST" && f1.family === rec.family &&
      f1.primitive === "monster-husk" && f1.primitive === rec.primitive &&
      f1.silhouetteKey === rec.silhouetteKey &&
      Math.abs(f1.commitment - 1) < 1e-9 && Math.abs(f2.commitment - 0.5) < 1e-9 && Math.abs(f3.commitment - 0.25) < 1e-9 && Math.abs(f4.commitment - 0.75) < 1e-9 &&
      f1.filledSegments === 12 && f2.filledSegments === 6 && f3.filledSegments === 3 && f4.filledSegments === 9 &&
      f1.fill === 1 && f2.fill === 0.5 && f3.fill === 0.25 && f4.fill === 0.75 &&
      f1.segments === 12 && f1.kind === "husk" &&
      f1.scentClass === "S-EMBER" && f1.hex === 0xff5a00 &&
      P.row59ThreatShapeFrame(null) === null && P.row59ThreatShapeFrame({}) === null &&
      P.row59ThreatShapeFrame({ kind: "husk" }) === null &&
      P.row59ThreatShapeFrame({ kind: "husk", stance: { active: false, leanRad: 0.18, crouchFrac: 0.12, shift: 0.14 } }) === null &&
      P.row59ThreatShapeFrame({ kind: "husk", stance: { active: true, leanRad: 0, crouchFrac: 0, shift: 0 } }) === null &&
      P.row59ThreatShapeFrame({ kind: "husk", stance: { active: true, leanRad: "x", crouchFrac: 0.12, shift: 0.14 } }) === null &&
      P.row59ThreatShapeFrame({ kind: "dragon", stance: full }) === null &&
      P.row59ThreatShapeFrame(42) === null;
    taNote = f1 ? `full commitment ${f1.commitment} filled ${f1.filledSegments} prim ${f1.primitive}` : "no frame";
  }
  pin("PIN-R59-2: the Ta frame resolves through the M6 resolver itself: row59ThreatShapeFrame({kind, stance}) keys shapeRecipe('monster:'+kind) to the stance's own measure — the threat commitment, leanRad / THREAT_LEAN_RAD (0.18, world.js's own stance constant: a full stance commits 1, the guardian's rooted half stance 0.5) — verb FILL, family BEAST, primitive monster-<kind>, the kind's own silhouette key, twelfths = round(commitment x 12) clamped 1..12, fill = twelfths/12, the frame carries the row's Sm class and hex for the same kind, and garbage (no kind, unclassed kind, no/inactive/zero-motion/non-numeric stance) answers null", ta1, taNote);

  pin("PIN-R59-3: the Sm leg is rendered on the threat stance itself, not data-only. row59StepThreatHalo runs per frame from syncMonsterMeshes beside the Row 55/56/58 halo steps, resolves its frame only while the monster's threat stance holds (monsterThreatStance active — the stance's own lifetime), and draws one additive halo sprite per presenting mesh, tinted with the frame's own SCENT_CLASSES hex, its opacity the M3 distance law (row59ThreatK) while the stance lasts, hidden when the stance ends",
    g.includes("function row59StepThreatHalo(m, mesh, now)") &&
      g.includes("row59StepThreatHalo(m, mesh, now);") &&
      g.includes("const stance = monsterThreatStance(m);") &&
      g.includes("const frame = stance.active ? row59ThreatShapeFrame({ kind: m.kind, stance }) : null;") &&
      g.includes("color: frame.hex") &&
      g.includes("u.row59Halo.material.opacity = k;") &&
      g.includes("function row59ThreatK(distBlocks)"));

  pin("PIN-R59-4: the Ta leg is rendered and recorded, not data-only. The runtime step scales the presenting body's halo by the frame's own FILL measure (row59HaloScale(frame): the halo stands fuller as the stance commitment fills its twelfths), records the frame on the mesh (userData.threatShape59 while the stance lasts, null at rest) and in the row's frame map, beside Row 124's strikeNotch record which stands intact, and the play hook exposes the recorded frame per monster id",
    g.includes("u.row59Halo.scale.setScalar(row59HaloScale(frame));") &&
      g.includes("u.threatShape59 = frame;") &&
      g.includes("u.threatShape59 = null;") &&
      g.includes("mesh.userData.strikeNotch = notch124 && notch124.active ? notch124 : null;") &&
      g.includes("threatShape59: (id) => row59ThreatFrameFor(id)"));

  pin("PIN-R59-G (GUARD): row 59's shipped legs stand as shipped — syncMonsterMeshes still poses the stance from monsterThreatStance (the lean -= stance97.leanRad, the crouch scale.y x (1 - stance97.crouchFrac) and the heading shift, the row's Si), the stance's rising edge still fires signatureVoice(kind, bearing) once per presentation via threatPresented (the row's So), m4HurtContact still fires m4Touch(59) at the first authored hit per monster id (the row's To), and world.js still carries the stance constants (THREAT_LEAN_RAD 0.18, THREAT_CROUCH_FRAC 0.12, THREAT_LEAN_SHIFT 0.14) and the approach dynamics (COMMIT_TICKS 8, STALK_PAUSE_TICKS 3, the row's Ti)",
    g.includes("const stance97 = monsterThreatStance(m);") &&
      g.includes("mesh.rotation.z -= stance97.leanRad;") &&
      g.includes("mesh.scale.y *= (1 - stance97.crouchFrac);") &&
      g.includes("if (stance97.active && !threatPresented.get(m.id)) {") &&
      g.includes("sfx.signatureVoice(m.kind, Math.atan2(state.pos.z - p.z, state.pos.x - p.x) * 180 / Math.PI);") &&
      funcBody("m4HurtContact").includes("m4Touch(59, c)") &&
      W.THREAT_LEAN_RAD === 0.18 && W.THREAT_CROUCH_FRAC === 0.12 && W.THREAT_LEAN_SHIFT === 0.14 &&
      W.COMMIT_TICKS === 8 && W.STALK_PAUSE_TICKS === 3);

  return { pins };
}
