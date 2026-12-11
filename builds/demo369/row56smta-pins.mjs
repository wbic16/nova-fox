// ROW-56-SMTA (EE 4000): PIN-R56-* — F-GAME-93 F1 aggro truth
// (row 56): the missing smell->colour (Sm) and taste->shape (Ta)
// legs, pre-registered. runRow56SmTa(gameUrl) reads one tree's
// game3.js (+ its world.js beside it) and returns
// { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree
// (every pin must pass) and on pristine demo368 (the base). On
// demo368 every leg pin (0-4) must FAIL by name and the GUARD
// must PASS.
import { readFileSync } from "node:fs";

export async function runRow56SmTa(gameUrl) {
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
  const pure = block("// ROW56SMTA-BEGIN", "// ROW56SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW56_SMTA, row56AggroScentClass, row56AggroHex, row56AggroShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW56SMTA-BEGIN");
  pin("PIN-R56-0: game3.js carries the ROW56SMTA block inside the Q4/M6 region (after ROW55SMTA-END, before Q4-END); its record names row 56, legs Sm+Ta, kind aggro-flip, and the syncMonsterMeshes aggro-flip site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW55SMTA-END") &&
      P.ROW56_SMTA.row === 56 && P.ROW56_SMTA.legs === "Sm+Ta" && P.ROW56_SMTA.kind === "aggro-flip" &&
      /syncMonsterMeshes/.test(P.ROW56_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row56AggroScentClass("husk") === "S-EMBER" && P.row56AggroScentClass("husk") === W.scentClassFor("husk") &&
      P.row56AggroScentClass("bouncer") === "S-METAL" && P.row56AggroScentClass("guardian") === "S-METAL" &&
      P.row56AggroScentClass("wisp") === "S-COLD" && P.row56AggroScentClass("smallone") === "S-GLIMMER" &&
      P.row56AggroHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row56AggroHex("bouncer") === 0xffa726 &&
      P.row56AggroHex("husk") === W.SCENT_CLASSES["S-EMBER"].hex && P.row56AggroHex("husk") === 0xff5a00 &&
      !W.SCENT_CLASSES["S-METAL"].state && !W.SCENT_CLASSES["S-EMBER"].state &&
      P.row56AggroScentClass("dragon") === null && P.row56AggroHex("dragon") === null &&
      P.row56AggroScentClass(null) === null && P.row56AggroScentClass(42) === null;
    smNote = `husk ${P.row56AggroScentClass("husk")} bouncer ${P.row56AggroScentClass("bouncer")}`;
  }
  pin("PIN-R56-1: the Sm frame's colour comes from GROK-1B's own kind table for the aggroed kind itself (the row's own M4 entry names its material 'kind'): row56AggroScentClass(kind) = scentClassFor(kind) (husk S-EMBER, bouncer/guardian S-METAL, wisp S-COLD, smallone S-GLIMMER), row56AggroHex() = SCENT_CLASSES[cls].hex (anchors #ffa726 / #ff5a00), never a hand-written hex, never a state-marked class (the shared S-DANGER aggro heat is refused), and an unclassed kind answers null", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row56AggroShapeFrame({ kind: "husk", aggroCount: 1 });
    const f6 = P.row56AggroShapeFrame({ kind: "husk", aggroCount: 6 });
    const f12 = P.row56AggroShapeFrame({ kind: "husk", aggroCount: 12 });
    const f30 = P.row56AggroShapeFrame({ kind: "husk", aggroCount: 30 });
    const rec = H.shapeRecipe("monster:husk");
    ta1 = !!f1 && !!f6 && !!f12 && !!f30 && !!rec &&
      rec.family === "BEAST" && rec.primitive === "monster-husk" &&
      f6.verb === "FILL" && f6.family === "BEAST" && f6.family === rec.family &&
      f6.primitive === "monster-husk" && f6.primitive === rec.primitive &&
      f6.silhouetteKey === rec.silhouetteKey &&
      f1.filledSegments === 1 && f6.filledSegments === 6 && f12.filledSegments === 12 && f30.filledSegments === 12 &&
      f1.fill === 1 / 12 && f6.fill === 0.5 && f12.fill === 1 && f30.fill === 1 &&
      f6.segments === 12 && f6.aggroCount === 6 && f30.aggroCount === 30 && f6.kind === "husk" &&
      f6.scentClass === "S-EMBER" && f6.hex === 0xff5a00 &&
      P.row56AggroShapeFrame(null) === null && P.row56AggroShapeFrame({}) === null &&
      P.row56AggroShapeFrame({ kind: "husk" }) === null &&
      P.row56AggroShapeFrame({ kind: "husk", aggroCount: 0 }) === null &&
      P.row56AggroShapeFrame({ kind: "husk", aggroCount: -3 }) === null &&
      P.row56AggroShapeFrame({ kind: "husk", aggroCount: "x" }) === null &&
      P.row56AggroShapeFrame({ kind: "dragon", aggroCount: 3 }) === null &&
      P.row56AggroShapeFrame(42) === null;
    taNote = f6 ? `count6 fill ${f6.fill} filled ${f6.filledSegments} prim ${f6.primitive}` : "no frame";
  }
  pin("PIN-R56-2: the Ta frame resolves through the M6 resolver itself: row56AggroShapeFrame({kind, aggroCount}) keys shapeRecipe('monster:'+kind) to the aggro truth's own quantity — the live count of aggro monsters in the realm at the flip, capped at the frame's 12 segments — verb FILL, family BEAST, primitive monster-<kind>, the kind's own silhouette key, fill = twelfths of the count, the frame carries the row's Sm class and hex for the same kind, and garbage (no kind, unclassed kind, no/zero/negative/non-numeric count) answers null", ta1, taNote);

  pin("PIN-R56-3: the Sm leg is rendered, not data-only. The aggro flip in syncMonsterMeshes fires row56AggroFlip on the line beside the row's own m5Seam(56) press line, typeof-guarded in the harness idiom; the runtime step draws one additive halo sprite per aggroed mesh, tinted with the frame's own SCENT_CLASSES hex, its opacity the M3 distance law (row56AggroK) while aggro holds, hidden when aggro drops",
    g.includes('if (typeof row56AggroFlip === "function") row56AggroFlip(m,') &&
      g.includes("function row56StepHalo(m, mesh, now)") &&
      g.includes("row56StepHalo(m, mesh, now);") &&
      g.includes("color: frame.hex") &&
      g.includes("u.row56Halo.material.opacity = k;") &&
      g.includes("function row56AggroK(distBlocks)"));

  pin("PIN-R56-4: the Ta leg is rendered, not data-only. The runtime step scales the aggroed body's halo by the frame's own FILL measure (row56HaloScale(frame): the halo stands fuller as the aggro count fills its twelfths), records the frame on the mesh (userData.aggroShape56 while aggro holds, null at rest), beside Row 124's strikeNotch record which stands intact, and the play hook exposes the recorded frame per monster id",
    g.includes("sp.scale.setScalar(row56HaloScale(frame));") &&
      g.includes("u.aggroShape56 = frame;") &&
      g.includes("u.aggroShape56 = null;") &&
      g.includes("mesh.userData.strikeNotch = notch124 && notch124.active ? notch124 : null;") &&
      g.includes("aggroShape56: (id) => row56AggroFrameFor(id)"));

  pin("PIN-R56-G (GUARD): row 56's shipped legs stand as shipped — syncMonsterMeshes still sounds m5Seam(56, \"ui\", \"press\") once per aggro flip (the row's So), m4HurtContact still fires m4Touch(56) at the authored hit (the row's To), the F1 diagnostic still stands (aggroDiagRowsFor + renderAggroDiag, the row's Si), and aggroDiagRowsFor still reports live per-frame distances via monsterDistFor's quantity (the row's Ti)",
    g.includes('m5Seam(56, "ui", "press")') &&
      funcBody("m4HurtContact").includes("m4Touch(56, c);") &&
      g.includes("function aggroDiagRowsFor(") &&
      g.includes("function renderAggroDiag()") &&
      g.includes("distance: Math.hypot(p.x - foxPos.x, p.z - foxPos.z)"));

  return { pins };
}
