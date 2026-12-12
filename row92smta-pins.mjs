// ROW-92-SMTA (EE 4091): PIN-R92-* — auto-attack
// preference (row 92): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow92SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow92SmTa(gameUrl) {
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
  const pure = block("// ROW92SMTA-BEGIN", "// ROW92SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW92_SMTA, ROW92_FLASH_MS, row92SwingScentClass, row92SwingHex, row92SwingShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW92SMTA-BEGIN");
  pin("PIN-R92-0: game3.js carries the ROW92SMTA block inside the Q4/M6 region (after ROW88SMTA-END, before Q4-END); its record names row 92, legs Sm+Ta, and the m4StrikeContact auto site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW88SMTA-END") &&
      P.ROW92_SMTA.row === 92 && P.ROW92_SMTA.legs === "Sm+Ta" &&
      /m4StrikeContact/.test(P.ROW92_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row92SwingScentClass("bouncer") === "S-METAL" && P.row92SwingScentClass("bouncer") === W.scentClassFor("bouncer") &&
      P.row92SwingHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row92SwingHex("bouncer") === 0xffa726 &&
      P.row92SwingScentClass("mesa") === "S-STONE" && P.row92SwingHex("mesa") === 0xd9a441 &&
      P.row92SwingScentClass("wisp") === "S-COLD" && P.row92SwingHex("wisp") === 0xc8d4e0 &&
      P.row92SwingScentClass("husk") === "S-EMBER" && P.row92SwingHex("husk") === 0xff5a00 &&
      !W.SCENT_CLASSES["S-METAL"].state && !W.SCENT_CLASSES["S-STONE"].state && !W.SCENT_CLASSES["S-COLD"].state && !W.SCENT_CLASSES["S-EMBER"].state &&
      P.row92SwingScentClass("nosuchkind") === null && P.row92SwingHex("nosuchkind") === null &&
      P.row92SwingScentClass(42) === null && P.row92SwingScentClass(null) === null;
    smNote = `bouncer ${P.row92SwingScentClass("bouncer")} mesa ${P.row92SwingScentClass("mesa")} wisp ${P.row92SwingScentClass("wisp")}`;
  }
  pin("PIN-R92-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the kind the preference-gated swing strikes (the very kind Row 92's own touch carries at its seam, c.kind in m4StrikeContact) resolves through the kind resolver — row92SwingScentClass(kind) = scentClassFor(kind) (bouncer S-METAL, mesa S-STONE, wisp S-COLD, husk S-EMBER), row92SwingHex() = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class, no new kind-table row, and a kind the table does not name resolves null", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row92SwingShapeFrame({ kind: "bouncer", swings: 1 });
    const f12 = P.row92SwingShapeFrame({ kind: "bouncer", swings: 12 });
    const f37 = P.row92SwingShapeFrame({ kind: "mesa", swings: 37 });
    const rec = H.shapeRecipe("monster:bouncer");
    ta1 = !!f1 && !!f12 && !!f37 && !!rec &&
      f1.verb === "FILL" && f1.family === rec.family && f1.primitive === rec.primitive &&
      f1.silhouetteKey === rec.silhouetteKey &&
      Math.abs(f1.fill - 1 / 12) < 1e-12 &&
      f1.filledSegments === 1 && f1.segments === 12 &&
      f1.swings === 1 && f1.kind === "bouncer" &&
      f12.fill === 1 && f12.filledSegments === 12 &&
      f37.fill === 1 && f37.filledSegments === 12 && f37.swings === 37 && f37.kind === "mesa" && f37.scentClass === "S-STONE" &&
      f1.scentClass === "S-METAL" && f1.hex === 0xffa726 && P.ROW92_FLASH_MS === 500;
    taNote = f1 ? `fill ${f1.fill} fam ${f1.family} prim ${f1.primitive}` : "no frame";
  }
  pin("PIN-R92-2: the Ta frame resolves through the M6 resolver itself: row92SwingShapeFrame keys shapeRecipe('monster:'+kind) for the struck kind's own family, primitive and silhouette key, with verb FILL whose twelfths measure is keyed to the feature's own quantity: this session's own preference-gated auto-swing count (one twelfth per auto swing, capped at twelve; the count itself rides the frame uncapped); the frame carries the Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row92SwingShapeFrame(null) === null && P.row92SwingShapeFrame(42) === null &&
      P.row92SwingShapeFrame("bouncer") === null && P.row92SwingShapeFrame({}) === null &&
      P.row92SwingShapeFrame({ kind: "nosuchkind", swings: 1 }) === null &&
      P.row92SwingShapeFrame({ kind: "bouncer", swings: "3" }) === null &&
      P.row92SwingShapeFrame({ kind: "bouncer", swings: -1 }) === null &&
      P.row92SwingShapeFrame({ kind: "bouncer", swings: 0 }) === null &&
      P.row92SwingShapeFrame({ kind: "bouncer", swings: 1.5 }) === null &&
      P.row92SwingShapeFrame({ kind: "bouncer" }) === null &&
      P.row92SwingShapeFrame({ swings: 1 }) === null;
  }
  pin("PIN-R92-3: garbage answers null — no facts object, a kind the scent kind table or the M6 monster table does not name, or a non-integer/non-positive swing count, resolves no frame", ta2);

  pin("PIN-R92-4: the Sm+Ta legs are rendered at the row's own event, not data-only. m4StrikeContact's auto branch fires row92SwingFire beside the shipped m4Touch(92, c); row92StepSwing, called beside row88StepGlyph in the frame loop, draws the swing glyph over the canvas: a glyph wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row92SwingLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    funcBody("m4StrikeContact").includes("m4Touch(92, c)") &&
      funcBody("m4StrikeContact").includes("row92SwingFire(m, performance.now())") &&
      g.includes("row88StepGlyph(now);") && g.includes("row92StepSwing(now);") &&
      g.includes("function row92StepSwing(now)") &&
      g.includes('g.className = "ba2-92-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row92SwingLast = frame;") &&
      g.includes("swing92: () => row92SwingLast || null"));

  pin("PIN-R92-G (GUARD): row 92's shipped legs stand as shipped — the preference toggle still flips SETTINGS.autoAttack and ticks its seam answer (the row's So), stepProximityAuto still gates on the preference and the lastProxAt cadence and marks its swing (the row's Ti), and m4StrikeContact still sounds the row's touch only when the proximity tick swung (the row's To)",
    g.includes("SETTINGS.autoAttack = !SETTINGS.autoAttack;") &&
      g.includes('m5Seam(92, "ui", "press");') &&
      funcBody("stepProximityAuto").includes("if (!SETTINGS.autoAttack) return;") &&
      funcBody("stepProximityAuto").includes("now - lastProxAt < PROX_AUTO_MS") &&
      funcBody("stepProximityAuto").includes("m4AutoSwing = true;") &&
      funcBody("m4StrikeContact").includes("if (auto)") &&
      funcBody("m4StrikeContact").includes("m4Touch(92, c)"));

  return { pins };
}
