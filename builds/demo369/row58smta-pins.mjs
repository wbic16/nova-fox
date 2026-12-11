// ROW-58-SMTA (EE 4015): PIN-R58-* — F-GAME-96 struck monster
// recoils (row 58): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow58SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368 (the
// base). On demo368 every leg pin (0-4) must FAIL by name and
// the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow58SmTa(gameUrl) {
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
  const pure = block("// ROW58SMTA-BEGIN", "// ROW58SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW58_SMTA, row58RecoilScentClass, row58RecoilHex, row58RecoilShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW58SMTA-BEGIN");
  pin("PIN-R58-0: game3.js carries the ROW58SMTA block inside the Q4/M6 region (after ROW57SMTA-END, before Q4-END); its record names row 58, legs Sm+Ta, kind recoil, and the syncMonsterMeshes recoil site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW57SMTA-END") &&
      P.ROW58_SMTA.row === 58 && P.ROW58_SMTA.legs === "Sm+Ta" && P.ROW58_SMTA.kind === "recoil" &&
      /syncMonsterMeshes/.test(P.ROW58_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row58RecoilScentClass("husk") === "S-EMBER" && P.row58RecoilScentClass("husk") === W.scentClassFor("husk") &&
      P.row58RecoilScentClass("bouncer") === "S-METAL" && P.row58RecoilScentClass("guardian") === "S-METAL" &&
      P.row58RecoilScentClass("wisp") === "S-COLD" && P.row58RecoilScentClass("smallone") === "S-GLIMMER" &&
      P.row58RecoilHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row58RecoilHex("bouncer") === 0xffa726 &&
      P.row58RecoilHex("husk") === W.SCENT_CLASSES["S-EMBER"].hex && P.row58RecoilHex("husk") === 0xff5a00 &&
      !W.SCENT_CLASSES["S-METAL"].state && !W.SCENT_CLASSES["S-EMBER"].state &&
      P.row58RecoilScentClass("dragon") === null && P.row58RecoilHex("dragon") === null &&
      P.row58RecoilScentClass(null) === null && P.row58RecoilScentClass(42) === null;
    smNote = `husk ${P.row58RecoilScentClass("husk")} bouncer ${P.row58RecoilScentClass("bouncer")}`;
  }
  pin("PIN-R58-1: the Sm frame's colour comes from GROK-1B's own kind table for the recoiling kind itself (the row's own M4 entry names its material 'kind'): row58RecoilScentClass(kind) = scentClassFor(kind) (husk S-EMBER, bouncer/guardian S-METAL, wisp S-COLD, smallone S-GLIMMER), row58RecoilHex() = SCENT_CLASSES[cls].hex (anchors #ffa726 / #ff5a00), never a hand-written hex, never a state-marked class (the shared S-DANGER hit-heat is refused), and an unclassed kind answers null", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row58RecoilShapeFrame({ kind: "husk", streak: 1 });
    const f2 = P.row58RecoilShapeFrame({ kind: "husk", streak: 2 });
    const f3 = P.row58RecoilShapeFrame({ kind: "husk", streak: 3 });
    const f9 = P.row58RecoilShapeFrame({ kind: "husk", streak: 9 });
    const rec = H.shapeRecipe("monster:husk");
    ta1 = !!f1 && !!f2 && !!f3 && !!f9 && !!rec &&
      rec.family === "BEAST" && rec.primitive === "monster-husk" &&
      f1.verb === "FILL" && f1.family === "BEAST" && f1.family === rec.family &&
      f1.primitive === "monster-husk" && f1.primitive === rec.primitive &&
      f1.silhouetteKey === rec.silhouetteKey &&
      Math.abs(f1.force - 0.5) < 1e-9 && Math.abs(f2.force - 0.7) < 1e-9 && Math.abs(f3.force - 0.9) < 1e-9 && f9.force === 1 &&
      f1.filledSegments === 6 && f2.filledSegments === 8 && f3.filledSegments === 11 && f9.filledSegments === 12 &&
      f1.fill === 0.5 && f2.fill === 8 / 12 && f3.fill === 11 / 12 && f9.fill === 1 &&
      f1.segments === 12 && f1.streak === 1 && f9.streak === 9 && f1.kind === "husk" &&
      f1.scentClass === "S-EMBER" && f1.hex === 0xff5a00 &&
      P.row58RecoilShapeFrame(null) === null && P.row58RecoilShapeFrame({}) === null &&
      P.row58RecoilShapeFrame({ kind: "husk" }) === null &&
      P.row58RecoilShapeFrame({ kind: "husk", streak: 0 }) === null &&
      P.row58RecoilShapeFrame({ kind: "husk", streak: -3 }) === null &&
      P.row58RecoilShapeFrame({ kind: "husk", streak: "x" }) === null &&
      P.row58RecoilShapeFrame({ kind: "dragon", streak: 3 }) === null &&
      P.row58RecoilShapeFrame(42) === null;
    taNote = f1 ? `streak1 force ${f1.force} filled ${f1.filledSegments} prim ${f1.primitive}` : "no frame";
  }
  pin("PIN-R58-2: the Ta frame resolves through the M6 resolver itself: row58RecoilShapeFrame({kind, streak}) keys shapeRecipe('monster:'+kind) to the recoil's own quantity — the streak force the row's own M4 contact already reports for this recoil, force = min(1, 0.3 + 0.2 x streak), the same force the Q2 A3 recoil sound is struck with — verb FILL, family BEAST, primitive monster-<kind>, the kind's own silhouette key, twelfths = round(force x 12) clamped 1..12, fill = twelfths/12, the frame carries the row's Sm class and hex for the same kind, and garbage (no kind, unclassed kind, no/zero/negative/non-numeric streak) answers null", ta1, taNote);

  pin("PIN-R58-3: the Sm leg is rendered on the recoil itself, not data-only. row58StepRecoilHalo runs per frame from syncMonsterMeshes beside the Row 55/56 halo steps, resolves its frame only while the monster's recoilTicks last (the recoil's own lifetime), and draws one additive halo sprite per recoiling mesh, tinted with the frame's own SCENT_CLASSES hex, its opacity the M3 distance law (row58RecoilK) while the recoil lasts, hidden when the recoil is spent",
    g.includes("function row58StepRecoilHalo(m, mesh, now)") &&
      g.includes("row58StepRecoilHalo(m, mesh, now);") &&
      g.includes("const frame = (m.recoilTicks || 0) > 0 ? row58RecoilShapeFrame({ kind: m.kind, streak: m._q2HitStreak || 1 }) : null;") &&
      g.includes("color: frame.hex") &&
      g.includes("u.row58Halo.material.opacity = k;") &&
      g.includes("function row58RecoilK(distBlocks)"));

  pin("PIN-R58-4: the Ta leg is rendered and recorded, not data-only. The runtime step scales the recoiling body's halo by the frame's own FILL measure (row58HaloScale(frame): the halo stands fuller as the recoil force fills its twelfths), records the frame on the mesh (userData.recoilShape58 while the recoil lasts, null at rest) and in the row's frame map, beside Row 124's strikeNotch record which stands intact, and the play hook exposes the recorded frame per monster id",
    g.includes("u.row58Halo.scale.setScalar(row58HaloScale(frame));") &&
      g.includes("u.recoilShape58 = frame;") &&
      g.includes("u.recoilShape58 = null;") &&
      g.includes("mesh.userData.strikeNotch = notch124 && notch124.active ? notch124 : null;") &&
      g.includes("recoilShape58: (id) => row58RecoilFrameFor(id)"));

  pin("PIN-R58-G (GUARD): row 58's shipped legs stand as shipped — syncMonsterMeshes still poses the recoil from recoilTicks (the offset k = recoilTicks/RECOIL_TICKS x 0.55 and the scale.y x 0.9 squash, the row's Si), m5LandedStrikeRows still sounds m5Seam(58, \"own\") and both strike sites still strike the A3 recoil sound at the streak force (the row's So), m4StrikeContact still fires m4Touch(58) at that same streak force (the row's To), and world.js still carries the recoil impulse (RECOIL_TICKS 2, STRIKE_RECOIL_IMPULSE 2.0, the row's Ti)",
    g.includes("const k = (m.recoilTicks / RECOIL_TICKS) * 0.55;") &&
      g.includes("if ((m.recoilTicks || 0) > 0) mesh.scale.y *= 0.9;") &&
      funcBody("m5LandedStrikeRows").includes('m5Seam(58, "own")') &&
      (g.split('sfx.impactSound(materialForKind(m.kind), "A3", Math.min(1, 0.3 + 0.2 * m._q2HitStreak), { hits: m._q2HitStreak });').length - 1) === 1 &&
      (g.split('sfx.impactSound(materialForKind(best.kind), "A3", Math.min(1, 0.3 + 0.2 * best._q2HitStreak), { hits: best._q2HitStreak });').length - 1) === 1 &&
      funcBody("m4StrikeContact").includes("m4Touch(58, { kind: m.kind, force: Math.min(1, 0.3 + 0.2 * m._q2HitStreak), hits: m._q2HitStreak });") &&
      W.RECOIL_TICKS === 2 && W.STRIKE_RECOIL_IMPULSE === 2.0);

  return { pins };
}
