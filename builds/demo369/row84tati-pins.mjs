// ROW84 (audit follow-up): PIN-R84T-* — a landed strike on the
// Bouncer has its own touch, its own silhouette, and the flash
// age as its clock. Smell is already PIN-R84-*.
import { readFileSync } from "node:fs";

export async function runRow84TaTi(gameUrl) {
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
  const pure = block("// ROW84-SM-BEGIN", "// ROW84-SM-END");
  if (pure && H) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "scentHaloK", "shapeRecipe",
        pure + "\nreturn { ROW84_TATI, ROW84_FLASH_MS, ROW84_HALO_SIZE, row84FlashK, row84StrikeShapeFrame, row84StrikeHaloScale };")(
        W.scentClassFor, W.SCENT_CLASSES, W.scentHaloK, H.shapeRecipe);
    } catch (err) { P = null; }
  }
  const stepAt = g.indexOf("function row84StepHalo(");
  const step = stepAt >= 0 ? g.slice(stepAt, g.indexOf("\n}\n", stepAt)) : "";
  const scentAt = g.indexOf("function row84StruckScent(");
  const scent = scentAt >= 0 ? g.slice(scentAt, g.indexOf("\n}\n", scentAt)) : "";

  pin("PIN-R84T-0: game3.js carries ROW84_TATI and M4_ROWS[84] names the landed strike, action A5, the bouncer's own kind",
    !!P && P.ROW84_TATI.row === 84 && P.ROW84_TATI.legs === "To+Ta+Ti" &&
      /84:\s*\{[^}]*action:\s*"A5"[^}]*mat:\s*"kind"[\s\S]{0,180}landed strike/.test(g));

  pin("PIN-R84T-1: the To leg is m4Touch(84) inside row84StruckScent, the landed-strike event, and it does not replace the spring or the hang",
    /m4Touch\(84,\s*\{\s*kind:\s*"bouncer"/.test(scent) &&
      g.includes('if (m && m.kind === "bouncer") m5Seam(84, "own");') &&
      !/m4Touch\(83/.test(scent) && !/bouncerSpring/.test(scent));

  const fresh = P ? P.row84StrikeShapeFrame(0) : null;
  const mid = P ? P.row84StrikeShapeFrame(P.ROW84_FLASH_MS / 2) : null;
  const rec = H ? H.shapeRecipe("monster:bouncer") : null;
  pin("PIN-R84T-2: the Ta leg resolves through the M6 resolver — shapeRecipe('monster:bouncer'), verb SHRINK, 12 twelfths at the strike and 6 at half the flash, and the halo scale falls with that fill",
    !!fresh && !!mid && !!rec && fresh.verb === "SHRINK" && fresh.family === rec.family &&
      fresh.primitive === "monster-bouncer" && fresh.silhouetteKey === rec.silhouetteKey &&
      fresh.scentClass === "S-METAL" && fresh.hex === W.SCENT_CLASSES["S-METAL"].hex &&
      fresh.filledSegments === 12 && fresh.fill === 1 && fresh.phase === 0 &&
      mid.filledSegments === 6 && mid.fill === 0.5 &&
      P.row84StrikeHaloScale(fresh) === P.ROW84_HALO_SIZE &&
      P.row84StrikeHaloScale(mid) < P.row84StrikeHaloScale(fresh) &&
      P.row84StrikeShapeFrame(P.ROW84_FLASH_MS) === null);

  const k0 = P ? P.row84FlashK(0, 10) : null;
  const kMid = P ? P.row84FlashK(P.ROW84_FLASH_MS / 2, 10) : null;
  const kEnd = P ? P.row84FlashK(P.ROW84_FLASH_MS, 10) : null;
  pin("PIN-R84T-3: the Ti leg is the flash age on the halo. row84FlashK is 0.75 at the strike, strictly less at half life, and 0 at ROW84_FLASH_MS; row84StepHalo sets opacity to that k and the scale from the shape frame of the same age",
    k0 === 0.75 && kMid > 0 && kMid < k0 && kEnd === 0 &&
      /const k = row84FlashK\(age,/.test(step) &&
      /u\.row84Halo\.material\.opacity = k;/.test(step) &&
      /row84StrikeShapeFrame\(age\)/.test(step) &&
      /row84StrikeHaloScale\(frame\) : ROW84_HALO_SIZE/.test(step));

  // RE-PINNED EE 4251 (pinfix2): the original G read the row84StepHalo
  // body (step.includes("row84FlashHex(m.kind)")) — but row84StepHalo
  // and row84FlashHex were introduced by the Row 84 ship, AFTER the
  // pristine demo368 baseline, so the step slice is empty on demo368
  // and G could never pass there (PIN-R84T-BG could never pass).
  // Rewritten to baseline-true shipped surfaces only: the shared
  // S-DANGER hit-heat clauses the sibling PIN-R84-G guards (those
  // clauses pass on demo368 — PIN-R84-BG is green) and the row's So
  // record in m5LandedStrikeRows, each verified on demo368 and on
  // the current tree. The step-slice clause is dropped with this
  // reason recorded; PIN-R84T-3 still grades row84StepHalo in-tree.
  pin("PIN-R84T-G: the shipped smell and the So record stand — the shared S-DANGER hit-heat is as shipped (RED_HOT = STRUCK_AIR_SCENT #ff2418, the 0.55/0.85 lerps on the 700 ms heat), and m5LandedStrikeRows still records m5Seam(84, \"own\") for a Bouncer (RE-PINNED EE 4251: baseline-true clauses, see above)",
    g.includes("const RED_HOT = new THREE.Color(STRUCK_AIR_SCENT);") && W.STRUCK_AIR_SCENT === 0xff2418 &&
      g.includes("mt.color.copy(mt.userData.baseColor).lerp(RED_HOT, heat * 0.55 * dangerBreath);") &&
      g.includes("mt.emissive.copy(mt.userData.baseEmissive).lerp(RED_HOT, heat * 0.85 * dangerBreath);") &&
      g.includes("const heat = Math.max(hitAge < 700 ? 1 - hitAge / 700 : 0, m.aggro ? 0.38 : 0);") &&
      g.includes('if (m && m.kind === "bouncer") m5Seam(84, "own");'));

  return { pins };
}
