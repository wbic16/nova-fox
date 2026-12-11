// ROW-57-SMTA (EE 4010): PIN-R57-* — F-GAME-94 monsters wear
// their hits (row 57): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow57SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368 (the
// base). On demo368 every leg pin (0-4) must FAIL by name and
// the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow57SmTa(gameUrl) {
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
  const pure = block("// ROW57SMTA-BEGIN", "// ROW57SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW57_SMTA, row57HpScentClass, row57HpHex, row57HpTintCss, row57HpShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW57SMTA-BEGIN");
  pin("PIN-R57-0: game3.js carries the ROW57SMTA block inside the Q4/M6 region (after ROW56SMTA-END, before Q4-END); its record names row 57, legs Sm+Ta, kind hp-bar, and the syncHpBarSprite site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW56SMTA-END") &&
      P.ROW57_SMTA.row === 57 && P.ROW57_SMTA.legs === "Sm+Ta" && P.ROW57_SMTA.kind === "hp-bar" &&
      /syncHpBarSprite/.test(P.ROW57_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.row57HpScentClass("husk") === "S-EMBER" && P.row57HpScentClass("husk") === W.scentClassFor("husk") &&
      P.row57HpScentClass("bouncer") === "S-METAL" && P.row57HpScentClass("guardian") === "S-METAL" &&
      P.row57HpScentClass("wisp") === "S-COLD" && P.row57HpScentClass("smallone") === "S-GLIMMER" &&
      P.row57HpHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row57HpHex("bouncer") === 0xffa726 &&
      P.row57HpHex("husk") === W.SCENT_CLASSES["S-EMBER"].hex && P.row57HpHex("husk") === 0xff5a00 &&
      !W.SCENT_CLASSES["S-METAL"].state && !W.SCENT_CLASSES["S-EMBER"].state &&
      P.row57HpScentClass("dragon") === null && P.row57HpHex("dragon") === null &&
      P.row57HpScentClass(null) === null && P.row57HpScentClass(42) === null;
    smNote = `husk ${P.row57HpScentClass("husk")} bouncer ${P.row57HpScentClass("bouncer")}`;
  }
  pin("PIN-R57-1: the Sm frame's colour comes from GROK-1B's own kind table for the fighting kind itself (the row's own M4 entry names its material 'kind'): row57HpScentClass(kind) = scentClassFor(kind) (husk S-EMBER, bouncer/guardian S-METAL, wisp S-COLD, smallone S-GLIMMER), row57HpHex() = SCENT_CLASSES[cls].hex (anchors #ffa726 / #ff5a00), never a hand-written hex, never a state-marked class (the shared S-DANGER hit-heat is refused), and an unclassed kind answers null", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const fFull = P.row57HpShapeFrame({ kind: "husk", hp: 4, maxHp: 4 });
    const fHalf = P.row57HpShapeFrame({ kind: "husk", hp: 2, maxHp: 4 });
    const fQ = P.row57HpShapeFrame({ kind: "husk", hp: 1, maxHp: 4 });
    const fBoss = P.row57HpShapeFrame({ kind: "guardian", hp: 1, maxHp: 30 });
    const rec = H.shapeRecipe("monster:husk");
    ta1 = !!fFull && !!fHalf && !!fQ && !!fBoss && !!rec &&
      rec.family === "BEAST" && rec.primitive === "monster-husk" &&
      fHalf.verb === "FILL" && fHalf.family === "BEAST" && fHalf.family === rec.family &&
      fHalf.primitive === "monster-husk" && fHalf.primitive === rec.primitive &&
      fHalf.silhouetteKey === rec.silhouetteKey &&
      fFull.filledSegments === 12 && fHalf.filledSegments === 6 && fQ.filledSegments === 3 && fBoss.filledSegments === 1 &&
      fFull.fill === 1 && fHalf.fill === 0.5 && fQ.fill === 0.25 && fBoss.fill === 1 / 12 &&
      fHalf.frac === 0.5 && fBoss.frac === 1 / 30 && fHalf.hp === 2 && fHalf.maxHp === 4 &&
      fHalf.segments === 12 && fHalf.kind === "husk" &&
      fHalf.scentClass === "S-EMBER" && fHalf.hex === 0xff5a00 &&
      P.row57HpTintCss(fHalf) === "#ff5a00" && P.row57HpTintCss(fBoss) === "#ffa726" && P.row57HpTintCss(null) === null &&
      P.row57HpShapeFrame(null) === null && P.row57HpShapeFrame({}) === null &&
      P.row57HpShapeFrame({ kind: "husk" }) === null &&
      P.row57HpShapeFrame({ kind: "husk", hp: 0, maxHp: 4 }) === null &&
      P.row57HpShapeFrame({ kind: "husk", hp: -1, maxHp: 4 }) === null &&
      P.row57HpShapeFrame({ kind: "husk", hp: 2, maxHp: 0 }) === null &&
      P.row57HpShapeFrame({ kind: "husk", hp: "x", maxHp: 4 }) === null &&
      P.row57HpShapeFrame({ kind: "dragon", hp: 2, maxHp: 4 }) === null &&
      P.row57HpShapeFrame(42) === null;
    taNote = fHalf ? `hp2/4 fill ${fHalf.fill} filled ${fHalf.filledSegments} prim ${fHalf.primitive}` : "no frame";
  }
  pin("PIN-R57-2: the Ta frame resolves through the M6 resolver itself: row57HpShapeFrame({kind, hp, maxHp}) keys shapeRecipe('monster:'+kind) to the row's own quantity — the monster's HP fraction (hp/maxHp, the HP bar's own measure) — verb FILL, family BEAST, primitive monster-<kind>, the kind's own silhouette key, twelfths = round(frac*12) clamped 1..12, fill = twelfths/12, the frame carries the row's Sm class and hex for the same kind, and garbage (no kind, unclassed kind, dead/zero/negative/non-numeric hp, no maxHp) answers null", ta1, taNote);

  pin("PIN-R57-3: the Sm leg is rendered, not data-only. syncHpBarSprite resolves the frame from the bar's own hp/maxHp and passes its class tint into drawHpBarSprite, whose fill takes the tint in BOTH draw paths (the plain bar and the recovery two-row bar), falling back to the shipped MONSTER_HP_BAR.fillColor only when no frame resolves",
    g.includes("const frame57 = row57HpShapeFrame({ kind: m.kind, hp: bar.hp, maxHp: bar.maxHp });") &&
      g.includes("function drawHpBarSprite(rec, bar, recTicks = 0, recTotal = 0, tintCss57 = null)") &&
      g.includes("const fillCss57 = tintCss57 || MONSTER_HP_BAR.fillColor;") &&
      (g.split("ctx.fillStyle = fillCss57;").length - 1) === 2 &&
      g.includes("drawHpBarSprite(rec, bar, recTicks, recTotal, frame57 ? row57HpTintCss(frame57) : null)"));

  pin("PIN-R57-4: the Ta leg is rendered and recorded, not data-only. The bar's redraw key carries the frame's FILL measure (filledSegments), so the bar redraws through the M6 fill grammar as hp falls; the frame is recorded on the bar record and on the bar sprite's own userData, and the play hook exposes the recorded frame per monster id",
    g.includes("${frame57 ? frame57.filledSegments : 0}") &&
      g.includes("rec.hpShape57 = frame57;") &&
      g.includes("rec.sprite.userData.hpShape57 = frame57;") &&
      g.includes("hpShape57: (id) => row57HpFrameFor(id)"));

  pin("PIN-R57-G (GUARD): row 57's shipped legs stand as shipped — syncHpBarSprite still renders the bar from monsterHpBar (the row's Si), m5LandedStrikeRows still sounds m5Seam(57, \"own\") at the landed strike (the row's So), m4StrikeContact still fires m4Touch(57) (the row's To), and the bar still follows the fight and clears with it (barSeen + hpBarSprites.delete, the row's Ti)",
    g.includes("function syncHpBarSprite(m)") &&
      g.includes("monsterHpBar(m, foxWeaponDamage())") &&
      funcBody("m5LandedStrikeRows").includes('m5Seam(57, "own")') &&
      funcBody("m4StrikeContact").includes("m4Touch(57, c);") &&
      g.includes("barSeen") && g.includes("hpBarSprites.delete(id);"));

  return { pins };
}
