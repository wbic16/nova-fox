// ROW-93-SMTA (EE 4096): PIN-R93-* — true proximity
// auto-attack (row 93): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow93SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow93SmTa(gameUrl) {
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
  const pure = block("// ROW93SMTA-BEGIN", "// ROW93SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW93_SMTA, ROW93_FLASH_MS, row93StrikeScentClass, row93StrikeHex, row93StrikeShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW93SMTA-BEGIN");
  pin("PIN-R93-0: game3.js carries the ROW93SMTA block inside the Q4/M6 region (after ROW92SMTA-END, before Q4-END); its record names row 93, legs Sm+Ta, and the stepProximityAuto strike site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW92SMTA-END") &&
      P.ROW93_SMTA.row === 93 && P.ROW93_SMTA.legs === "Sm+Ta" &&
      /stepProximityAuto/.test(P.ROW93_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row93StrikeScentClass("bouncer") === "S-METAL" && P.row93StrikeScentClass("bouncer") === W.scentClassFor("bouncer") &&
      P.row93StrikeHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row93StrikeHex("bouncer") === 0xffa726 &&
      P.row93StrikeScentClass("mesa") === "S-STONE" && P.row93StrikeHex("mesa") === 0xd9a441 &&
      P.row93StrikeScentClass("wisp") === "S-COLD" && P.row93StrikeHex("wisp") === 0xc8d4e0 &&
      P.row93StrikeScentClass("husk") === "S-EMBER" && P.row93StrikeHex("husk") === 0xff5a00 &&
      !W.SCENT_CLASSES["S-METAL"].state && !W.SCENT_CLASSES["S-STONE"].state && !W.SCENT_CLASSES["S-COLD"].state && !W.SCENT_CLASSES["S-EMBER"].state &&
      P.row93StrikeScentClass("nosuchkind") === null && P.row93StrikeHex("nosuchkind") === null &&
      P.row93StrikeScentClass(42) === null && P.row93StrikeScentClass(null) === null;
    smNote = `bouncer ${P.row93StrikeScentClass("bouncer")} mesa ${P.row93StrikeScentClass("mesa")} wisp ${P.row93StrikeScentClass("wisp")}`;
  }
  pin("PIN-R93-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the kind the proximity tick strikes at (the target stepProximityAuto hands to tryStrike) resolves through the kind resolver — row93StrikeScentClass(kind) = scentClassFor(kind) (bouncer S-METAL, mesa S-STONE, wisp S-COLD, husk S-EMBER), row93StrikeHex() = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class, no new kind-table row, and a kind the table does not name resolves null", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f0 = P.row93StrikeShapeFrame({ kind: "bouncer", dist: 0, range: 4.4 });
    const fHalf = P.row93StrikeShapeFrame({ kind: "bouncer", dist: 2.2, range: 4.4 });
    const fEdge = P.row93StrikeShapeFrame({ kind: "mesa", dist: 4.4, range: 4.4 });
    const rec = H.shapeRecipe("monster:bouncer");
    ta1 = !!f0 && !!fHalf && !!fEdge && !!rec &&
      f0.verb === "FILL" && f0.family === rec.family && f0.primitive === rec.primitive &&
      f0.silhouetteKey === rec.silhouetteKey &&
      f0.fill === 1 && f0.filledSegments === 12 && f0.segments === 12 &&
      f0.kind === "bouncer" && f0.dist === 0 && f0.range === 4.4 &&
      Math.abs(fHalf.fill - 0.5) < 1e-12 && fHalf.filledSegments === 6 &&
      Math.abs(fEdge.fill - 1 / 12) < 1e-12 && fEdge.filledSegments === 1 && fEdge.kind === "mesa" && fEdge.scentClass === "S-STONE" &&
      f0.scentClass === "S-METAL" && f0.hex === 0xffa726 && P.ROW93_FLASH_MS === 500;
    taNote = f0 ? `fill ${f0.fill} fam ${f0.family} prim ${f0.primitive}` : "no frame";
  }
  pin("PIN-R93-2: the Ta frame resolves through the M6 resolver itself: row93StrikeShapeFrame keys shapeRecipe('monster:'+kind) for the struck-at kind's own family, primitive and silhouette key, with verb FILL whose twelfths measure is keyed to the feature's own quantity: the proximity the tick closed — the target's distance inside proximityTarget's own radius (one twelfth per twelfth of the radius closed, a point-blank target fills the frame, a target at the radius edge fills one twelfth; the distance and radius ride the frame); the frame carries the Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row93StrikeShapeFrame(null) === null && P.row93StrikeShapeFrame(42) === null &&
      P.row93StrikeShapeFrame("bouncer") === null && P.row93StrikeShapeFrame({}) === null &&
      P.row93StrikeShapeFrame({ kind: "nosuchkind", dist: 1, range: 4.4 }) === null &&
      P.row93StrikeShapeFrame({ kind: "bouncer", dist: "1", range: 4.4 }) === null &&
      P.row93StrikeShapeFrame({ kind: "bouncer", dist: -1, range: 4.4 }) === null &&
      P.row93StrikeShapeFrame({ kind: "bouncer", dist: 4.5, range: 4.4 }) === null &&
      P.row93StrikeShapeFrame({ kind: "bouncer", dist: 1, range: 0 }) === null &&
      P.row93StrikeShapeFrame({ kind: "bouncer", dist: 1, range: -4.4 }) === null &&
      P.row93StrikeShapeFrame({ kind: "bouncer", dist: NaN, range: 4.4 }) === null &&
      P.row93StrikeShapeFrame({ kind: "bouncer", range: 4.4 }) === null &&
      P.row93StrikeShapeFrame({ dist: 1, range: 4.4 }) === null;
  }
  pin("PIN-R93-3: garbage answers null — no facts object, a kind the scent kind table or the M6 monster table does not name, a negative or beyond-radius distance, or a non-positive radius, resolves no frame", ta2);

  pin("PIN-R93-4: the Sm+Ta legs are rendered at the row's own event, not data-only. stepProximityAuto fires row93StrikeFire at its own strike, on the line handing its target to tryStrike; row93StepStrike, called beside row92StepSwing in the frame loop, draws the strike glyph over the canvas: a glyph wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row93StrikeLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    funcBody("stepProximityAuto").includes("tryStrike({ target })") &&
      funcBody("stepProximityAuto").includes("row93StrikeFire(target, now)") &&
      g.includes("row92StepSwing(now);") && g.includes("row93StepStrike(now);") &&
      g.includes("function row93StepStrike(now)") &&
      g.includes('g.className = "ba2-93-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row93StrikeLast = frame;") &&
      g.includes("strike93: () => row93StrikeLast || null"));

  pin("PIN-R93-G (GUARD): row 93's shipped legs stand as shipped — stepProximityAuto still gates on the preference and the lastProxAt cadence, yields to the faced engagement, marks its swing and hands its target to tryStrike (the row's Ti and Si), tryStrike still sounds the swing itself and the landed strike's own sounds (the row's So), and m4StrikeContact still sounds at the landed blow the tick swung (the row's To)",
    funcBody("stepProximityAuto").includes("if (!SETTINGS.autoAttack) return;") &&
      funcBody("stepProximityAuto").includes("now - lastProxAt < PROX_AUTO_MS") &&
      funcBody("stepProximityAuto").includes("if (strikeTarget() === target)") &&
      funcBody("stepProximityAuto").includes("m4AutoSwing = true;") &&
      funcBody("stepProximityAuto").includes("tryStrike({ target })") &&
      funcBody("tryStrike").includes("showSwing();") &&
      funcBody("tryStrike").includes("m4StrikeContact(best, swingLanded, m4AutoSwing)"));

  return { pins };
}
