// ROW-88-SMTA (EE 4085): PIN-R88-* — character audio set
// (F-GAME-34..39) (row 88): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow88SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow88SmTa(gameUrl) {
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
  const pure = block("// ROW88SMTA-BEGIN", "// ROW88SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW88_SMTA, ROW88_FLASH_MS, ROW88_SILHOUETTE_KEY, row88StepScentClass, row88StepHex, row88StepShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW88SMTA-BEGIN");
  pin("PIN-R88-0: game3.js carries the ROW88SMTA block inside the Q4/M6 region (after ROW85SMTA-END, before Q4-END); its record names row 88, legs Sm+Ta, and the updatePlayer stride site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW85SMTA-END") &&
      P.ROW88_SMTA.row === 88 && P.ROW88_SMTA.legs === "Sm+Ta" &&
      /updatePlayer/.test(P.ROW88_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row88StepScentClass("GRASS") === "S-GROWTH" && P.row88StepScentClass("GRASS") === W.scentClassForBlock("GRASS") &&
      P.row88StepHex("GRASS") === W.SCENT_CLASSES["S-GROWTH"].hex && P.row88StepHex("GRASS") === 0x7fae5a &&
      P.row88StepScentClass("STONE") === "S-STONE" && P.row88StepHex("STONE") === 0xd9a441 &&
      P.row88StepScentClass("WATER") === "S-WATER" && P.row88StepHex("WATER") === 0x6888e8 &&
      P.row88StepScentClass("WOOD") === "S-GROWTH" &&
      !W.SCENT_CLASSES["S-GROWTH"].state && !W.SCENT_CLASSES["S-STONE"].state && !W.SCENT_CLASSES["S-WATER"].state &&
      P.row88StepScentClass("AIR") === null && P.row88StepScentClass("SAND") === null && P.row88StepHex("AIR") === null &&
      P.row88StepScentClass(42) === null && P.row88StepScentClass(null) === null;
    smNote = `GRASS ${P.row88StepScentClass("GRASS")} STONE ${P.row88StepScentClass("STONE")} WATER ${P.row88StepScentClass("WATER")}`;
  }
  pin("PIN-R88-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the ground block under the fox's stride (the footfall contact's own stuff, read at the stride by row88GroundBlockName on the landingSurfaceMaterial column, WATER when wet) resolves through the block resolver — row88StepScentClass(block) = scentClassForBlock(block) (GRASS/WOOD S-GROWTH, STONE S-STONE, WATER S-WATER), row88StepHex() = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class, no new block-table row, and a block the table does not name resolves null", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row88StepShapeFrame({ block: "GRASS", steps: 1 });
    const f12 = P.row88StepShapeFrame({ block: "GRASS", steps: 12 });
    const f37 = P.row88StepShapeFrame({ block: "STONE", steps: 37 });
    const rec = H.shapeRecipe("credit", { twelfths: 1 });
    const recP = H.shapeRecipe("player-form");
    ta1 = !!f1 && !!f12 && !!f37 && !!rec && !!recP &&
      f1.verb === "FILL" && f1.family === "ANGULAR" && f1.family === rec.family &&
      f1.primitive === "shield-hex" && f1.primitive === rec.primitive &&
      f1.playerPrimitive === "sprite-frames" && f1.playerPrimitive === recP.primitive &&
      Math.abs(f1.fill - 1 / 12) < 1e-12 &&
      f1.filledSegments === 1 && f1.segments === 12 &&
      f1.steps === 1 && f1.block === "GRASS" &&
      f12.fill === 1 && f12.filledSegments === 12 &&
      f37.fill === 1 && f37.filledSegments === 12 && f37.steps === 37 && f37.block === "STONE" && f37.scentClass === "S-STONE" &&
      f1.scentClass === "S-GROWTH" && f1.hex === 0x7fae5a && P.ROW88_FLASH_MS === 600 &&
      typeof f1.silhouetteKey === "string" && f1.silhouetteKey === P.ROW88_SILHOUETTE_KEY;
    taNote = f1 ? `fill ${f1.fill} prim ${f1.primitive} player ${f1.playerPrimitive}` : "no frame";
  }
  pin("PIN-R88-2: the Ta frame resolves through the M6 resolver itself: row88StepShapeFrame keys shapeRecipe('credit', {twelfths}) for the FILL verb — family ANGULAR, primitive shield-hex, the twelfths measure — with the twelfths keyed to the feature's own quantity: this session's own stride count (one twelfth per stride-edge step, capped at twelve; the count itself rides the frame uncapped); the frame also carries the player-form recipe's own primitive (sprite-frames, the census's player-form record) as playerPrimitive, the row's own silhouette key, and the frame's Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row88StepShapeFrame(null) === null && P.row88StepShapeFrame(42) === null &&
      P.row88StepShapeFrame("GRASS") === null && P.row88StepShapeFrame({}) === null &&
      P.row88StepShapeFrame({ block: "AIR", steps: 1 }) === null &&
      P.row88StepShapeFrame({ block: "SAND", steps: 1 }) === null &&
      P.row88StepShapeFrame({ block: "GRASS", steps: "3" }) === null &&
      P.row88StepShapeFrame({ block: "GRASS", steps: -1 }) === null &&
      P.row88StepShapeFrame({ block: "GRASS", steps: 0 }) === null &&
      P.row88StepShapeFrame({ block: "GRASS", steps: 1.5 }) === null &&
      P.row88StepShapeFrame({ block: "GRASS" }) === null &&
      P.row88StepShapeFrame({ steps: 1 }) === null;
  }
  pin("PIN-R88-3: garbage answers null — no facts object, a block the scent block table does not name, or a non-integer/non-positive step count, resolves no frame", ta2);

  pin("PIN-R88-4: the Sm+Ta legs are rendered at the row's own event, not data-only. updatePlayer's stride edge fires row88StepFire beside the shipped sfx.step; row88StepGlyph, called beside autoCaptureStep in the frame loop, draws the stride glyph low over the canvas (the fox's feet on the screen): a shield-hex glyph wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row88StepLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    funcBody("updatePlayer").includes("row88StepFire(performance.now())") &&
      funcBody("updatePlayer").includes("sfx.step();") &&
      g.includes("autoCaptureStep(now);") && g.includes("row88StepGlyph(now);") &&
      g.includes("function row88StepGlyph(now)") &&
      g.includes("function row88GroundBlockName()") &&
      g.includes('g.className = "ba2-88-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row88StepLast = frame;") &&
      g.includes("stride88: () => row88StepLast || null"));

  pin("PIN-R88-G (GUARD): row 88's shipped legs stand as shipped — the sfx kit still defines step/jump/land/hurt with their shipped bodies (the row's So), updatePlayer still sounds sfx.step at the bobPhase stride crossing and sfx.land on a hard landing, doJump still sounds sfx.jump and hurtPlayer still sounds sfx.hurt (the row's So at its other kit events), the stride cadence still rides state.bobPhase (the row's Ti), and the wet footfall still touches WATER through the shipped impact seam (the row's To)",
    g.includes("this.noise({ peak: 0.10, decay: 0.07, freq: this.stepAlt ? 500 : 380 });") &&
      g.includes('jump() { this.tone(300, { type: "sine", peak: 0.15, decay: 0.18, slide: 160 }); }') &&
      g.includes('land() { this.noise({ peak: 0.16, decay: 0.1, freq: 220, type: "lowpass" }); }') &&
      funcBody("updatePlayer").includes("sfx.step();") &&
      funcBody("updatePlayer").includes("state.bobPhase += dt * moving * 1.9;") &&
      funcBody("updatePlayer").includes("if (!wasGround && Math.abs(prevVy) > 9) sfx.land();") &&
      funcBody("updatePlayer").includes('sfx.impactSound(materialForBlockName("WATER"), "A8", 0.22)') &&
      funcBody("doJump").includes("sfx.jump();") &&
      funcBody("hurtPlayer").includes("sfx.hurt();"));

  return { pins };
}
