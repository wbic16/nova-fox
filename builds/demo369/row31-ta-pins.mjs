// row31-ta-pins.mjs — ROW-31-TA (EE 4024 sequential) pins PIN-R31-1..6.
// Row 31, Hardcore suite (F-GAME-54..58): the missing taste->shape
// leg. At a Hardcore death (identityOnDeath, off applyDeath's plan),
// the golden viewport's frame performs GROK-1C's SPLIT verb when
// the death burned the chosen home, keyed through the M6 resolver:
// shapeRecipe("ward", {wardCharge}) supplies family ANGULAR, the
// box primitive, the flat-top / split-notch appendages and the
// split state; the frame (m6HardcoreShapeFrame) drives the split
// top bars + notch diamond built in syncViewports, is recorded on
// the pane / group state surface, and is named on the Q6 death
// record beside the golden pane.
//
// Behavioural where the code allows it: the tree's OWN Q4/M6 block
// (Q4_MUFFIN_STAGES through // Q4-END, which contains shapeRecipe,
// the M6 resolver and the ROW31 frame function — definitions only)
// is lifted and run directly. Wiring pins are source pins, stated
// as such (the row95/row124 pattern).
//
// row31TaPins(treeUrl) -> { pins: [{ id, ok, note }], failed: [ids] }

import { readFileSync } from "node:fs";

export async function row31TaPins(treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  let ident = "";
  try { ident = readFileSync(new URL("./identity.js", treeUrl), "utf8"); } catch { ident = ""; }
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };

  let H = null;
  safe(() => {
    const i = game.indexOf("const Q4_MUFFIN_STAGES");
    const j = game.indexOf("// Q4-END");
    if (i < 0 || j < i) return false;
    H = new Function(game.slice(i, j) +
      "; return { shapeRecipe, m6HardcoreShapeFrame, m6WardTopProfile, M6_WARD_NOTCH_DEPTH, M6_HARDCORE_SILHOUETTE_KEY, M6_HARDCORE_SPLIT_GAP };")();
    return true;
  });

  pin("PIN-R31-1", safe(() => {
    if (!H) return false;
    const f = H.m6HardcoreShapeFrame({ hardcore: true, burned: true, rescue: true });
    return f && f.verb === "SPLIT" && f.family === "ANGULAR" &&
      f.silhouetteKey === H.M6_HARDCORE_SILHOUETTE_KEY && f.primitive === "box" &&
      f.appendages.includes("split-notch") && f.split === "split" &&
      f.splitGap === H.M6_HARDCORE_SPLIT_GAP && f.notchDepth === H.M6_WARD_NOTCH_DEPTH &&
      f.burned === true && f.rescue === true &&
      JSON.stringify(f.topProfile) === JSON.stringify([0.25, 0.25 - H.M6_WARD_NOTCH_DEPTH, 0.25]);
  }), "pure SPLIT frame (burned Hardcore death): verb/family/key/primitive from the M6 resolver (ward, charge 0); top profile is the shipped ward profile with the centre dipped by the notch depth; gap and depth at their DERIVED values");

  pin("PIN-R31-2", safe(() => {
    if (!H) return false;
    const f = H.m6HardcoreShapeFrame({ hardcore: true, burned: false, rescue: true });
    return f && f.verb === null && f.family === "ANGULAR" && f.split === "intact" &&
      f.appendages.includes("flat-top") && f.splitGap === 0 && f.notchDepth === 0 &&
      JSON.stringify(f.topProfile) === JSON.stringify([0.25, 0.25, 0.25]);
  }), "rescue without a burn: the frame stands whole — flat top intact, no verb, no gap (the two-state ward read, not a forced deformation)");

  pin("PIN-R31-3", safe(() => {
    if (!H) return false;
    const w0 = H.shapeRecipe("ward", { wardCharge: 0 });
    const w1 = H.shapeRecipe("ward", { wardCharge: 1 });
    return H.m6HardcoreShapeFrame({ hardcore: false, burned: true, rescue: true }) === null &&
      H.m6HardcoreShapeFrame({ hardcore: true, burned: true, rescue: false }) === null &&
      H.m6HardcoreShapeFrame(null) === null && H.m6HardcoreShapeFrame("hardcore") === null &&
      w0 && w0.split === "split" && w0.family === "ANGULAR" &&
      w1 && w1.split === "intact" && w1.family === "ANGULAR";
  }), "gating + resolver parity: no frame for a non-Hardcore death, a Hardcore death with no rescue, or garbage input; the frame's split state is the resolver's own ward read (charge 0 = split)");

  pin("PIN-R31-4", safe(() => {
    const d = game.slice(game.indexOf("function identityOnDeath"), game.indexOf("function identityRespawnReset"));
    return d.includes("lastHardcoreDeathShape = m6HardcoreShapeFrame({ hardcore: !!identity.hardcore, burned: plan.burned, rescue: plan.rescue })") &&
      d.includes("if (plan.burned) { m4Touch(31, { force: 0.6 }); queueIdentityLine(); }");
  }), "wiring (source pin): identityOnDeath reads the shape frame off applyDeath's own plan (burned/rescue) at the death itself; the shipped M4 burn line beside it is byte-identical");

  pin("PIN-R31-5", safe(() => {
    const sv = game.slice(game.indexOf("function syncViewports"), game.indexOf("function viewportAimed"));
    const vs = game.slice(game.indexOf("viewportState: () =>"), game.indexOf("viewportState: () =>") + 700);
    return sv.includes("const hs31 = vp.golden ? lastHardcoreDeathShape : null") &&
      sv.includes('hs31.verb === "SPLIT"') &&
      sv.includes("grp.userData.hardcoreShape = hs31") &&
      sv.includes("grp.userData.hardcoreShapeMesh = notch31") &&
      sv.includes("const pane = { vp, x: p.x, z: p.z, view: null, rt: null, held: false };") &&
      vs.includes("hardcoreShape: pane.vp.golden ? lastHardcoreDeathShape : null") &&
      game.includes("The golden frame stands split across its top") &&
      game.includes("hardcoreShape: lastHardcoreDeathShape");
  }), "rendered wiring (source pin): syncViewports splits the golden frame's top and drops the notch diamond in only on the SPLIT frame, records the frame on the group + pane, viewportState exposes it, and the Q6 death record (fed by q6DeathFacts' hardcoreShape) names the split / the whole frame");

  pin("PIN-R31-6", safe(() => {
    const r = game.slice(game.indexOf("function rescueArrive"), game.indexOf("let lastIncomingHit"));
    return ident.includes("if (coordsEqual(st.home, st.coord)) return false;") &&
      ident.includes("return { burned, rescue: true };") &&
      r.includes('openRift({ type: "realm", realmId: deathRealm }, { silent: true });') &&
      game.includes('if (identity.hardcore) m5Seam(31, "ui", "refuse");');
  }), "GUARD Hardcore rulings intact: the default coordinate never burns (burnChosenHome's coordsEqual exception), the rescue fires on Hardcore death generally, Joy's rescue rift is planted silently (to 168's room, unnamed), and the Hardcore entry's M5 refuse seam stands (holds on the baseline tree too)");

  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id) };
}
