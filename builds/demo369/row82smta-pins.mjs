// ROW-82-SMTA (EE 4069): PIN-R82-* — Snapshot / persistence
// engine (row 82): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow82SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow82SmTa(gameUrl) {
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
  const pure = block("// ROW82SMTA-BEGIN", "// ROW82SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW82_SMTA, ROW82_SNAP_BLOCK, ROW82_TRIGGERS, row82SnapshotScentClass, row82SnapshotHex, row82SnapshotShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW82SMTA-BEGIN");
  pin("PIN-R82-0: game3.js carries the ROW82SMTA block inside the Q4/M6 region (after ROW79SMTA-END, before Q4-END); its record names row 82, legs Sm+Ta, kind snapshot, and the recordSnapshot site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW79SMTA-END") &&
      P.ROW82_SMTA.row === 82 && P.ROW82_SMTA.legs === "Sm+Ta" && P.ROW82_SMTA.kind === "snapshot" &&
      /recordSnapshot/.test(P.ROW82_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.ROW82_SNAP_BLOCK === "GLASS" &&
      P.row82SnapshotScentClass() === "S-COLD" && P.row82SnapshotScentClass() === W.scentClassForBlock("GLASS") &&
      P.row82SnapshotHex() === W.SCENT_CLASSES["S-COLD"].hex && P.row82SnapshotHex() === 0xc8d4e0 &&
      !W.SCENT_CLASSES["S-COLD"].state &&
      g.includes('82: { fam: "M4-F6"') && g.includes("Snapshot/persistence engine") && g.includes('mat: "blockname:GLASS"');
    smNote = `class ${P.row82SnapshotScentClass()} hex ${P.row82SnapshotHex()}`;
  }
  pin("PIN-R82-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the row's own M4 entry names the Snapshot/persistence engine with material 'blockname:GLASS' (the glass shutter), and GROK-1B's block table names GLASS S-COLD; so row82SnapshotScentClass() = scentClassForBlock('GLASS') = S-COLD, row82SnapshotHex() = SCENT_CLASSES[cls].hex (anchor #c8d4e0), never a hand-written hex, never a state-marked class, and no new block-table row added", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row82SnapshotShapeFrame({ count: 1, trigger: "death" });
    const f12 = P.row82SnapshotShapeFrame({ count: 12, trigger: "cross" });
    const f37 = P.row82SnapshotShapeFrame({ count: 37, trigger: "bench" });
    const rec = H.shapeRecipe("credit", { twelfths: 1 });
    ta1 = !!f1 && !!f12 && !!f37 && !!rec &&
      f1.verb === "FILL" && f1.family === "ANGULAR" && f1.family === rec.family &&
      f1.primitive === "shield-hex" && f1.primitive === rec.primitive &&
      f1.fill === rec.fill && Math.abs(f1.fill - 1 / 12) < 1e-12 &&
      f1.filledSegments === 1 && f1.segments === 12 &&
      f1.count === 1 && f1.trigger === "death" &&
      f12.fill === 1 && f12.filledSegments === 12 && f12.trigger === "cross" &&
      f37.fill === 1 && f37.filledSegments === 12 && f37.count === 37 &&
      f1.scentClass === "S-COLD" && f1.hex === 0xc8d4e0;
    taNote = f1 ? `fill ${f1.fill} prim ${f1.primitive}` : "no frame";
  }
  pin("PIN-R82-2: the Ta frame resolves through the M6 resolver itself: row82SnapshotShapeFrame keys shapeRecipe('credit', {twelfths}) — family ANGULAR, primitive shield-hex — verb FILL, with the twelfths keyed to the feature's own quantity: the snapshot index's own growth (one twelfth per snapshot taken, capped at twelve; the count itself rides the frame uncapped), and the frame carries the row's Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row82SnapshotShapeFrame(null) === null && P.row82SnapshotShapeFrame(42) === null &&
      P.row82SnapshotShapeFrame("death") === null && P.row82SnapshotShapeFrame({}) === null &&
      P.row82SnapshotShapeFrame({ count: "3", trigger: "death" }) === null &&
      P.row82SnapshotShapeFrame({ count: -1, trigger: "death" }) === null &&
      P.row82SnapshotShapeFrame({ count: 0, trigger: "death" }) === null &&
      P.row82SnapshotShapeFrame({ count: 1.5, trigger: "death" }) === null &&
      P.row82SnapshotShapeFrame({ count: 1, trigger: "bogus" }) === null &&
      P.row82SnapshotShapeFrame({ count: 1 }) === null &&
      P.row82SnapshotShapeFrame({ trigger: "death" }) === null;
  }
  pin("PIN-R82-3: garbage answers null — no facts object, a non-integer/non-positive count, or a trigger the snapshot engine never records, resolves no frame", ta2);

  pin("PIN-R82-4: the Sm+Ta legs are rendered at the row's own event, not data-only. recordSnapshot resolves the frame from the index's own new length and calls row82DrawSnapshot, which draws a floater in the coinfloat layer whose glyph (m6FloaterGlyph) is clipped to the frame's ANGULAR shield-hex form and filled from the bottom by the frame's FILL measure in the frame's class hex from SCENT_CLASSES, stamps the element's dataset shapeFamily/shapeVerb/primitive/scentClass, records the frame in row82SnapshotLast, and the play hook exposes the recorded frame",
    funcBody("recordSnapshot").includes("row82SnapshotShapeFrame({ count: snapshotIndex.length, trigger })") &&
      funcBody("recordSnapshot").includes("row82DrawSnapshot(frame82);") &&
      g.includes("function row82DrawSnapshot(frame)") &&
      g.includes('const layer = typeof $ === "function" ? $("coinfloat") : null;') &&
      g.includes("m6FloaterGlyph(frame)") &&
      g.includes("el.dataset.shapeFamily = frame.family;") &&
      g.includes("el.dataset.shapeVerb = frame.verb;") &&
      g.includes("el.dataset.primitive = frame.primitive;") &&
      g.includes("el.dataset.scentClass = frame.scentClass;") &&
      g.includes("row82SnapshotLast = frame;") &&
      g.includes("snapshot82: () => row82SnapshotLast || null"));

  pin("PIN-R82-G (GUARD): row 82's shipped legs stand as shipped — recordSnapshot still appends through pushSnapshot, still fires m4Touch(82, {}) (the row's To, glass A4), still persists through persistSnapshots(), still sounds the M5 save seam (the row's So), and still queues the snapshot line to the snapshot scroll",
    funcBody("recordSnapshot").includes("snapshotIndex = pushSnapshot(snapshotIndex, entry);") &&
      funcBody("recordSnapshot").includes("m4Touch(82, {});") &&
      funcBody("recordSnapshot").includes("persistSnapshots();") &&
      funcBody("recordSnapshot").includes('m5Seam(82, "ui", "save");') &&
      funcBody("recordSnapshot").includes("queueEcoLine(BACKEND.snapCoord, snapLine(entry));"));

  return { pins };
}
