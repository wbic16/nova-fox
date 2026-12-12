// ROW-D2-SMTA (EE 4144): PIN-RD2-* — CX5-3 amendment,
// off-screen orange flash (row D-2): the missing
// smell->colour (Sm) and taste->shape (Ta) legs,
// pre-registered. runRowD2SmTa(gameUrl) reads one tree's
// game3.js (+ its world.js beside it) and returns
// { pins: [{ id, ok, note }] }. test3.mjs runs it on this
// tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRowD2SmTa(gameUrl) {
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
  const pure = block("// ROWD2SMTA-BEGIN", "// ROWD2SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROWD2_SMTA, ROWD2_FLASH_MS, rowD2FlashScentClass, rowD2FlashHex, rowD2FlashShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROWD2SMTA-BEGIN");
  pin("PIN-RD2-0: game3.js carries the ROWD2SMTA block inside the Q4/M6 region (after ROW127SMTA-END, before Q4-END); its record names row D-2, legs Sm+Ta, and the off-screen flash site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW127SMTA-END") &&
      P.ROWD2_SMTA.row === "D-2" && P.ROWD2_SMTA.legs === "Sm+Ta" &&
      /flashOffscreenHit|off-screen|offscreen/i.test(P.ROWD2_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.rowD2FlashScentClass("bouncer") === "S-METAL" && P.rowD2FlashScentClass("bouncer") === W.scentClassFor("bouncer") &&
      P.rowD2FlashHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.rowD2FlashHex("bouncer") === 0xffa726 &&
      P.rowD2FlashScentClass("mesa") === "S-STONE" && P.rowD2FlashScentClass("smallone") === "S-GLIMMER" &&
      P.rowD2FlashScentClass("husk") === "S-EMBER" &&
      P.rowD2FlashScentClass("NOPE") === null && P.rowD2FlashScentClass("") === null && P.rowD2FlashScentClass(null) === null &&
      !W.SCENT_CLASSES["S-METAL"].state;
    smNote = `bouncer class ${P.rowD2FlashScentClass("bouncer")} hex ${P.rowD2FlashHex("bouncer")}`;
  }
  pin("PIN-RD2-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the off-screen hit author's OWN kind — rowD2FlashScentClass(kind) = scentClassFor(kind) through the kind table, rowD2FlashHex(kind) = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class, no new kind-table row; explicitly NOT the flash's orange information hue, which is no scent class at all", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.rowD2FlashShapeFrame({ kind: "bouncer", amount: 1 });
    const fPart = P.rowD2FlashShapeFrame({ kind: "bouncer", amount: 5 });
    const fFull = P.rowD2FlashShapeFrame({ kind: "bouncer", amount: 12 });
    const fOver = P.rowD2FlashShapeFrame({ kind: "bouncer", amount: 25 });
    const fZero = P.rowD2FlashShapeFrame({ kind: "bouncer", amount: 0 });
    const rec = H.shapeRecipe("monster:bouncer");
    ta1 = !!f1 && !!fPart && !!fFull && !!fOver && !!fZero && !!rec &&
      f1.verb === "FILL" && f1.family === "BEAST" && f1.family === rec.family &&
      f1.primitive === "monster-bouncer" && f1.primitive === rec.primitive &&
      f1.silhouetteKey === rec.silhouetteKey &&
      f1.filledSegments === 1 && Math.abs(f1.fill - 1 / 12) < 1e-12 && f1.segments === 12 &&
      f1.amount === 1 && f1.kind === "bouncer" &&
      fPart.filledSegments === 5 && Math.abs(fPart.fill - 5 / 12) < 1e-12 &&
      fFull.fill === 1 && fFull.filledSegments === 12 &&
      fOver.fill === 1 && fOver.filledSegments === 12 && fOver.amount === 25 &&
      fZero.filledSegments === 1 && fZero.amount === 0 &&
      f1.scentClass === "S-METAL" && f1.hex === 0xffa726;
    taNote = f1 ? `fill ${f1.fill} fam ${f1.family} prim ${f1.primitive} key ${f1.silhouetteKey}` : "no frame";
  }
  pin("PIN-RD2-2: the Ta frame resolves through the M6 resolver itself: rowD2FlashShapeFrame keys shapeRecipe('monster:'+kind) for the off-screen hit author's own BEAST family, monster-<kind> primitive and silhouette key, with verb FILL whose twelfths measure is keyed to the feature's own quantity: the hit amount, the force the row's own touch leg sounds for this very hit (m4Touch('D-2', {kind, force: amount}) and the hit taken at force = amount) — one twelfth per unit of amount, capped at twelve, the amount itself riding the frame uncapped, and never below one twelfth because an off-screen hit that flashed carried force; the frame carries the Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.rowD2FlashShapeFrame(null) === null && P.rowD2FlashShapeFrame(42) === null &&
      P.rowD2FlashShapeFrame("flash") === null && P.rowD2FlashShapeFrame({}) === null &&
      P.rowD2FlashShapeFrame({ kind: "bouncer" }) === null &&
      P.rowD2FlashShapeFrame({ amount: 4 }) === null &&
      P.rowD2FlashShapeFrame({ kind: "", amount: 4 }) === null &&
      P.rowD2FlashShapeFrame({ kind: "NOPE", amount: 4 }) === null &&
      P.rowD2FlashShapeFrame({ kind: 7, amount: 4 }) === null &&
      P.rowD2FlashShapeFrame({ kind: "bouncer", amount: -1 }) === null &&
      P.rowD2FlashShapeFrame({ kind: "bouncer", amount: "4" }) === null &&
      P.rowD2FlashShapeFrame({ kind: "bouncer", amount: NaN }) === null &&
      P.rowD2FlashShapeFrame({ kind: "bouncer", amount: Infinity }) === null;
  }
  pin("PIN-RD2-3: garbage answers null — no facts object, a missing or unknown off-screen hit-author kind, or a negative, non-numeric or non-finite hit amount, resolves no frame", ta2);

  pin("PIN-RD2-4: the Sm+Ta legs are rendered at the row's own event, not data-only. The off-screen/occluded authored hit itself fires rowD2FlashFire inside q2HurtSound, gated on the row's own classification (lastIncomingHit offscreen/occluded — the exact condition that chooses flashOffscreenHit over flashDamage in hurtPlayer, and the condition m4Touch('D-2') fires under), on the line after the shipped ROW127 fire line — the seam the row's own legs pass (the flash event, the D-2 thud, the D-2 touch) past every ward/invuln gate, the shipped lines byte-identical — and rowD2StepFlash, called beside row127StepHit in the frame loop, fades the flash glyph over the canvas over the flash window: a glyph at a non-overlapping top slot wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in rowD2FlashLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    g.includes('if (typeof rowD2FlashFire === "function" && lastIncomingHit && (lastIncomingHit.offscreen || lastIncomingHit.occluded)) rowD2FlashFire(author ? author.kind : null, amount, performance.now()); // ROWD2') &&
      g.includes("row127StepHit(now);") && g.includes("rowD2StepFlash(now);") &&
      g.includes("function rowD2StepFlash(now)") &&
      g.includes('g.className = "ba2-d2-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("rowD2FlashLast = frame;") &&
      g.includes("hitD2: () => rowD2FlashLast || null"));

  pin("PIN-RD2-G (GUARD): row D-2's shipped legs stand as shipped — the off-screen/occluded authored hit still flashes ORANGE instead of red (the row's Si, flashOffscreenHit chosen in hurtPlayer over flashDamage), the flash event still plays its low thud (the row's So, m5Seam('D-2','ui','refuse') inside flashOffscreenHit), the off/occluded hit still lands its own touch (the row's To, m4Touch('D-2', c) under offOrOcc in m4HurtContact), and the flash still fades 0.9 -> 0 opacity over 0.7 s (the row's Ti, the #offhit body inside flashOffscreenHit)",
    g.includes("function flashOffscreenHit() {") &&
      g.includes('m5Seam("D-2", "ui", "refuse");') &&
      g.includes('if (offOrOcc) m4Touch("D-2", c);') &&
      g.includes("if (author && fromPos && (hitOff || hitOcc)) flashOffscreenHit(); else flashDamage();") &&
      g.includes('const el = $("offhit");'));

  return { pins };
}
