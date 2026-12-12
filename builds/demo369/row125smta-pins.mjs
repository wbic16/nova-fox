// ROW-125-SMTA (EE 4130): PIN-R125-* — The Threat Presents
// (row 125): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow125SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow125SmTa(gameUrl) {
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
  const pure = block("// ROW125SMTA-BEGIN", "// ROW125SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW125_SMTA, ROW125_FLASH_MS, row125ThreatScentClass, row125ThreatHex, row125ThreatShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW125SMTA-BEGIN");
  pin("PIN-R125-0: game3.js carries the ROW125SMTA block inside the Q4/M6 region (after ROW119SMTA-END, before Q4-END); its record names row 125, legs Sm+Ta, and the threat-presentation site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW119SMTA-END") &&
      P.ROW125_SMTA.row === 125 && P.ROW125_SMTA.legs === "Sm+Ta" &&
      /threat|stance|syncMonsterMeshes/.test(P.ROW125_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row125ThreatScentClass("bouncer") === "S-METAL" && P.row125ThreatScentClass("bouncer") === W.scentClassFor("bouncer") &&
      P.row125ThreatHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row125ThreatHex("bouncer") === 0xffa726 &&
      P.row125ThreatScentClass("mesa") === "S-STONE" && P.row125ThreatScentClass("smallone") === "S-GLIMMER" &&
      P.row125ThreatScentClass("husk") === "S-EMBER" &&
      P.row125ThreatScentClass("NOPE") === null && P.row125ThreatScentClass("") === null && P.row125ThreatScentClass(null) === null &&
      !W.SCENT_CLASSES["S-METAL"].state;
    smNote = `bouncer class ${P.row125ThreatScentClass("bouncer")} hex ${P.row125ThreatHex("bouncer")}`;
  }
  pin("PIN-R125-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the presenting monster's OWN kind — row125ThreatScentClass(kind) = scentClassFor(kind) through the kind table, row125ThreatHex(kind) = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class (the aggro danger lerp's S-DANGER is refused), no new kind-table row", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row125ThreatShapeFrame({ kind: "bouncer", presenting: 1 });
    const fPart = P.row125ThreatShapeFrame({ kind: "bouncer", presenting: 5 });
    const fFull = P.row125ThreatShapeFrame({ kind: "bouncer", presenting: 12 });
    const fOver = P.row125ThreatShapeFrame({ kind: "bouncer", presenting: 25 });
    const fZero = P.row125ThreatShapeFrame({ kind: "bouncer", presenting: 0 });
    const rec = H.shapeRecipe("monster:bouncer");
    ta1 = !!f1 && !!fPart && !!fFull && !!fOver && !!fZero && !!rec &&
      f1.verb === "FILL" && f1.family === "BEAST" && f1.family === rec.family &&
      f1.primitive === "monster-bouncer" && f1.primitive === rec.primitive &&
      f1.silhouetteKey === rec.silhouetteKey &&
      f1.filledSegments === 1 && Math.abs(f1.fill - 1 / 12) < 1e-12 && f1.segments === 12 &&
      f1.presenting === 1 && f1.kind === "bouncer" &&
      fPart.filledSegments === 5 && Math.abs(fPart.fill - 5 / 12) < 1e-12 &&
      fFull.fill === 1 && fFull.filledSegments === 12 &&
      fOver.fill === 1 && fOver.filledSegments === 12 && fOver.presenting === 25 &&
      fZero.filledSegments === 1 && fZero.presenting === 0 &&
      f1.scentClass === "S-METAL" && f1.hex === 0xffa726;
    taNote = f1 ? `fill ${f1.fill} fam ${f1.family} prim ${f1.primitive} key ${f1.silhouetteKey}` : "no frame";
  }
  pin("PIN-R125-2: the Ta frame resolves through the M6 resolver itself: row125ThreatShapeFrame keys shapeRecipe('monster:'+kind) for the presenting kind's own BEAST family, monster-<kind> primitive and silhouette key (the Row 56/59 precedent — the M6_SILHOUETTE_KEYS strings alone were data-only), with verb FILL whose twelfths measure is keyed to the feature's own quantity: the number of monsters currently presenting threat, the count the threat record (threatPresented) itself keeps — one twelfth per presenting monster, capped at twelve, the count itself riding the frame uncapped, and never below one twelfth because the presenting monster being framed is itself presenting; the frame carries the Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row125ThreatShapeFrame(null) === null && P.row125ThreatShapeFrame(42) === null &&
      P.row125ThreatShapeFrame("threat") === null && P.row125ThreatShapeFrame({}) === null &&
      P.row125ThreatShapeFrame({ kind: "bouncer" }) === null &&
      P.row125ThreatShapeFrame({ presenting: 4 }) === null &&
      P.row125ThreatShapeFrame({ kind: "", presenting: 4 }) === null &&
      P.row125ThreatShapeFrame({ kind: "NOPE", presenting: 4 }) === null &&
      P.row125ThreatShapeFrame({ kind: 7, presenting: 4 }) === null &&
      P.row125ThreatShapeFrame({ kind: "bouncer", presenting: -1 }) === null &&
      P.row125ThreatShapeFrame({ kind: "bouncer", presenting: "4" }) === null &&
      P.row125ThreatShapeFrame({ kind: "bouncer", presenting: NaN }) === null &&
      P.row125ThreatShapeFrame({ kind: "bouncer", presenting: Infinity }) === null;
  }
  pin("PIN-R125-3: garbage answers null — no facts object, a missing or unknown presenting kind, or a negative, non-numeric or non-finite presenting count, resolves no frame", ta2);

  pin("PIN-R125-4: the Sm+Ta legs are rendered at the row's own event, not data-only. The threat-presentation first edge itself fires row125ThreatFire on the single line after its shipped sfx.signatureVoice line inside syncMonsterMeshes — the seam the row's own legs pass (the stance pose, the signature voice, the threat record), the shipped line byte-identical — and row125StepThreat, called beside row119StepTravel in the frame loop, fades the threat glyph over the canvas over the threat window: a glyph at a non-overlapping top slot wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row125ThreatLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    g.includes('if (typeof row125ThreatFire === "function") row125ThreatFire(m.kind, performance.now()); // ROW125') &&
      g.includes("row119StepTravel(now);") && g.includes("row125StepThreat(now);") &&
      g.includes("function row125StepThreat(now)") &&
      g.includes('g.className = "ba2-125-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row125ThreatLast = frame;") &&
      g.includes("threat125: () => row125ThreatLast || null"));

  pin("PIN-R125-G (GUARD): row 125's shipped legs stand as shipped — the threat stance still poses the engaged monster per frame (the row's Si), the presentation still sounds its signatureVoice at the stance's first edge (the row's So), the first authored hit per monster id still lands its m4Touch(125) contact (the row's To), and the stance still follows engaged/aggro and reengageTicks (the row's Ti)",
    g.includes("const stance97 = monsterThreatStance(m);") &&
      g.includes("sfx.signatureVoice(m.kind, Math.atan2(state.pos.z - p.z, state.pos.x - p.x) * 180 / Math.PI);") &&
      g.includes("threatPresented.set(m.id, true);") &&
      g.includes("m4Touch(125, c);") &&
      g.includes("mesh.rotation.z -= stance97.leanRad;"));

  return { pins };
}
