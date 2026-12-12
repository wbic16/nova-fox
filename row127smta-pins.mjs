// ROW-127-SMTA (EE 4137): PIN-R127-* — The Hit You Take Is Readable
// (row 127): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow127SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow127SmTa(gameUrl) {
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
  const pure = block("// ROW127SMTA-BEGIN", "// ROW127SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW127_SMTA, ROW127_FLASH_MS, row127HitScentClass, row127HitHex, row127HitShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW127SMTA-BEGIN");
  pin("PIN-R127-0: game3.js carries the ROW127SMTA block inside the Q4/M6 region (after ROW125SMTA-END, before Q4-END); its record names row 127, legs Sm+Ta, and the hit-lit site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW125SMTA-END") &&
      P.ROW127_SMTA.row === 127 && P.ROW127_SMTA.legs === "Sm+Ta" &&
      /hitLit|hurtPlayer|hit/i.test(P.ROW127_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row127HitScentClass("bouncer") === "S-METAL" && P.row127HitScentClass("bouncer") === W.scentClassFor("bouncer") &&
      P.row127HitHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row127HitHex("bouncer") === 0xffa726 &&
      P.row127HitScentClass("mesa") === "S-STONE" && P.row127HitScentClass("smallone") === "S-GLIMMER" &&
      P.row127HitScentClass("husk") === "S-EMBER" &&
      P.row127HitScentClass("NOPE") === null && P.row127HitScentClass("") === null && P.row127HitScentClass(null) === null &&
      !W.SCENT_CLASSES["S-METAL"].state;
    smNote = `bouncer class ${P.row127HitScentClass("bouncer")} hex ${P.row127HitHex("bouncer")}`;
  }
  pin("PIN-R127-1: the Sm frame's colour comes from GROK-1B's own codified chain for the row's own subject: the hit author's OWN kind — row127HitScentClass(kind) = scentClassFor(kind) through the kind table, row127HitHex(kind) = SCENT_CLASSES[cls].hex, never a hand-written hex, never a state-marked class (the heat loop's danger colour is refused), no new kind-table row", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row127HitShapeFrame({ kind: "bouncer", amount: 1 });
    const fPart = P.row127HitShapeFrame({ kind: "bouncer", amount: 5 });
    const fFull = P.row127HitShapeFrame({ kind: "bouncer", amount: 12 });
    const fOver = P.row127HitShapeFrame({ kind: "bouncer", amount: 25 });
    const fZero = P.row127HitShapeFrame({ kind: "bouncer", amount: 0 });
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
  pin("PIN-R127-2: the Ta frame resolves through the M6 resolver itself: row127HitShapeFrame keys shapeRecipe('monster:'+kind) for the hit author's own BEAST family, monster-<kind> primitive and silhouette key, with verb FILL whose twelfths measure is keyed to the feature's own quantity: the hit amount, the force the row's own touch leg sounds (the hit taken at force = amount) — one twelfth per unit of amount, capped at twelve, the amount itself riding the frame uncapped, and never below one twelfth because a landed hit that lit its author carried force; the frame carries the Sm class and hex", ta1, taNote);

  let ta2 = false;
  if (P) {
    ta2 = P.row127HitShapeFrame(null) === null && P.row127HitShapeFrame(42) === null &&
      P.row127HitShapeFrame("hit") === null && P.row127HitShapeFrame({}) === null &&
      P.row127HitShapeFrame({ kind: "bouncer" }) === null &&
      P.row127HitShapeFrame({ amount: 4 }) === null &&
      P.row127HitShapeFrame({ kind: "", amount: 4 }) === null &&
      P.row127HitShapeFrame({ kind: "NOPE", amount: 4 }) === null &&
      P.row127HitShapeFrame({ kind: 7, amount: 4 }) === null &&
      P.row127HitShapeFrame({ kind: "bouncer", amount: -1 }) === null &&
      P.row127HitShapeFrame({ kind: "bouncer", amount: "4" }) === null &&
      P.row127HitShapeFrame({ kind: "bouncer", amount: NaN }) === null &&
      P.row127HitShapeFrame({ kind: "bouncer", amount: Infinity }) === null;
  }
  pin("PIN-R127-3: garbage answers null — no facts object, a missing or unknown hit-author kind, or a negative, non-numeric or non-finite hit amount, resolves no frame", ta2);

  pin("PIN-R127-4: the Sm+Ta legs are rendered at the row's own event, not data-only. The landed hit itself fires row127HitFire inside q2HurtSound, on the line after its shipped impact lines — the seam the row's own legs pass (the hurt sound, the hit taken's impact, the lastIncomingHit record q2HurtSound is called beside) past every ward/invuln gate, the shipped lines byte-identical — and row127StepHit, called beside row125StepThreat in the frame loop, fades the hit glyph over the canvas over the hit window: a glyph at a non-overlapping top slot wearing the frame's class hex as its fill (scentUiAccent), its fill height the frame's FILL measure, the frame recorded in row127HitLast and on the glyph's dataset, and the play hook exposes the recorded frame",
    g.includes('if (typeof row127HitFire === "function") row127HitFire(author ? author.kind : null, amount, performance.now()); // ROW127') &&
      g.includes("row125StepThreat(now);") && g.includes("row127StepHit(now);") &&
      g.includes("function row127StepHit(now)") &&
      g.includes('g.className = "ba2-127-glyph";') &&
      g.includes("g.dataset.scent = frame.scentClass;") &&
      g.includes("row127HitLast = frame;") &&
      g.includes("hit127: () => row127HitLast || null"));

  pin("PIN-R127-G (GUARD): row 127's shipped legs stand as shipped — the last landed hit's author still stands lit regardless of phase (the row's Si, hitLitForMonster with emissive x2.4), the hit taken still sounds its hurt sound (the row's So, q2HurtSound), the hit taken still lands its impact edged by the author's material at force = amount (the row's To), and the lit window still lasts from the hit until the author's next action can land (the row's Ti, the lastIncomingHit record)",
    g.includes("const hitLit = hitLitForMonster(lastIncomingHit, m.id, now);") &&
      g.includes("mt.emissiveIntensity = (mt.userData.baseEI ?? 1) * ((revealed || hitLit) ? 2.4 : 1);") &&
      g.includes("function q2HurtSound(amount, fromPos, author)") &&
      g.includes('sfx.impactSound("M1", "A2", amount, { sourceMaterial: author ? materialForKind(author.kind) : null });') &&
      g.includes("lastIncomingHit = { id: author.id, kind: author.kind || null, at: now, offscreen: hitOff, occluded: hitOcc };"));

  return { pins };
}
