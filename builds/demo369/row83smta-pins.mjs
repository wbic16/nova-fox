// ROW-83-SMTA (EE 4074): PIN-R83-* — Bouncer chirp retune
// (row 83): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow83SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow83SmTa(gameUrl) {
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
  const pure = block("// ROW83SMTA-BEGIN", "// ROW83SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW83_SMTA, ROW83_CHIRP_KIND, ROW83_FLASH_MS, row83ChirpScentClass, row83ChirpHex, row83ChirpShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW83SMTA-BEGIN");
  pin("PIN-R83-0: game3.js carries the ROW83SMTA block inside the Q4/M6 region (after ROW82SMTA-END, before Q4-END); its record names row 83, legs Sm+Ta, kind bouncer, and the syncBouncer site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW82SMTA-END") &&
      P.ROW83_SMTA.row === 83 && P.ROW83_SMTA.legs === "Sm+Ta" && P.ROW83_SMTA.kind === "bouncer" &&
      /syncBouncer/.test(P.ROW83_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.ROW83_CHIRP_KIND === "bouncer" &&
      P.row83ChirpScentClass("bouncer") === "S-METAL" && P.row83ChirpScentClass("bouncer") === W.scentClassFor("bouncer") &&
      P.row83ChirpHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row83ChirpHex("bouncer") === 0xffa726 &&
      !W.SCENT_CLASSES["S-METAL"].state &&
      P.row83ChirpScentClass("guardian") === null && P.row83ChirpScentClass("wisp") === null && P.row83ChirpHex("guardian") === null &&
      g.includes('83: { fam: "M4-F4"') && g.includes("F-GAME-121 Bouncer chirp retune") && g.includes('mat: "kind"');
    smNote = `class ${P.row83ChirpScentClass("bouncer")} hex ${P.row83ChirpHex("bouncer")}`;
  }
  pin("PIN-R83-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the row's own M4 entry names F-GAME-121 Bouncer chirp retune with material 'kind' (the Bouncer itself), and GROK-1B's kind table names bouncer S-METAL; so row83ChirpScentClass('bouncer') = scentClassFor('bouncer') = S-METAL, row83ChirpHex() = SCENT_CLASSES[cls].hex (anchor #ffa726), never a hand-written hex, never a state-marked class, kind-gated to the bouncer only, and no new kind-table row added", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row83ChirpShapeFrame({ kind: "bouncer", chirps: 1 });
    const f12 = P.row83ChirpShapeFrame({ kind: "bouncer", chirps: 12 });
    const f37 = P.row83ChirpShapeFrame({ kind: "bouncer", chirps: 37 });
    const rec = H.shapeRecipe("monster:bouncer");
    ta1 = !!f1 && !!f12 && !!f37 && !!rec &&
      f1.verb === "FILL" && f1.family === "BEAST" && f1.family === rec.family &&
      f1.primitive === "monster-bouncer" && f1.primitive === rec.primitive &&
      f1.silhouetteKey === rec.silhouetteKey && f1.silhouetteKey === "long, striped, spring hindquarters" &&
      Math.abs(f1.fill - 1 / 12) < 1e-12 &&
      f1.filledSegments === 1 && f1.segments === 12 &&
      f1.chirps === 1 && f1.kind === "bouncer" &&
      f12.fill === 1 && f12.filledSegments === 12 &&
      f37.fill === 1 && f37.filledSegments === 12 && f37.chirps === 37 &&
      f1.scentClass === "S-METAL" && f1.hex === 0xffa726 && P.ROW83_FLASH_MS === 220;
    taNote = f1 ? `fill ${f1.fill} prim ${f1.primitive}` : "no frame";
  }
  pin("PIN-R83-2: the Ta frame resolves through the M6 resolver itself: row83ChirpShapeFrame keys shapeRecipe('monster:bouncer') — family BEAST, primitive monster-bouncer, the kind's own GROK-1C silhouette key — verb FILL, with the twelfths keyed to the feature's own quantity: this Bouncer's own chirp count (one twelfth per spring-due chirp, capped at twelve; the count itself rides the frame uncapped), and the frame carries the row's Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row83ChirpShapeFrame(null) === null && P.row83ChirpShapeFrame(42) === null &&
      P.row83ChirpShapeFrame("bouncer") === null && P.row83ChirpShapeFrame({}) === null &&
      P.row83ChirpShapeFrame({ kind: "guardian", chirps: 1 }) === null &&
      P.row83ChirpShapeFrame({ kind: "bouncer", chirps: "3" }) === null &&
      P.row83ChirpShapeFrame({ kind: "bouncer", chirps: -1 }) === null &&
      P.row83ChirpShapeFrame({ kind: "bouncer", chirps: 0 }) === null &&
      P.row83ChirpShapeFrame({ kind: "bouncer", chirps: 1.5 }) === null &&
      P.row83ChirpShapeFrame({ kind: "bouncer" }) === null &&
      P.row83ChirpShapeFrame({ chirps: 1 }) === null;
  }
  pin("PIN-R83-3: garbage answers null — no facts object, a kind that is not this row's bouncer, or a non-integer/non-positive chirp count, resolves no frame", ta2);

  pin("PIN-R83-4: the Sm+Ta legs are rendered at the row's own event, not data-only. syncBouncer's spring-due gate fires row83ChirpFire beside the shipped spring sound, touch and visible chirp; row83StepChirp, called from syncBouncer, draws one additive halo sprite on the Bouncer's own mesh tinted with the frame's class hex, scaled by row83HaloScale (the frame's FILL measure), records the frame on the mesh (userData.chirpShape83) and in row83ChirpLast, and the play hook exposes the recorded frame",
    funcBody("syncBouncer").includes("row83ChirpFire(m, now)") &&
      funcBody("syncBouncer").includes("row83StepChirp(m, mesh, now)") &&
      g.includes("function row83StepChirp(m, mesh, now)") &&
      g.includes("color: frame.hex") &&
      g.includes("sp.scale.setScalar(row83HaloScale(frame));") &&
      g.includes("u.row83Halo = sp;") &&
      g.includes("u.chirpShape83 = frame;") &&
      g.includes("row83ChirpLast = frame;") &&
      g.includes("chirp83: () => row83ChirpLast || null"));

  pin("PIN-R83-G (GUARD): row 83's shipped legs stand as shipped — syncBouncer still sounds the spring at its due gate (sfx.bouncerSpring, the row's So), still fires m4Touch(83, { kind: \"bouncer\" }) (the row's To), and still sets the visible chirp at the same gate (q5ChirpAt, the row's Si)",
    funcBody("syncBouncer").includes("bouncerSpringAt.set(m.id, due);") &&
      funcBody("syncBouncer").includes("sfx.bouncerSpring();") &&
      funcBody("syncBouncer").includes('m4Touch(83, { kind: "bouncer" });') &&
      funcBody("syncBouncer").includes("q5ChirpAt.set(m.id, now);"));

  return { pins };
}
