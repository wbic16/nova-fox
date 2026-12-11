// row102-ta-pins.mjs — ROW-102-TA (EE 4033 sequential) pins PIN-R102-1..6.
// Row 102, Graphics #2 — atmosphere stack +1 (EE 2125 weather layer):
// the missing taste->shape leg. In stepAtmosphere, the realm's HAZE —
// the fog the +1 pass set breathing, priced by weatherFor's own
// fogDrift — performs GROK-1C's FILL verb keyed to that drift:
// shapeRecipe("credit", {twelfths}) supplies family ANGULAR, the
// twelfths measure and the fill fraction; the frame
// (m6HazeShapeFrame) drives scene.fog.near/far in stepAtmosphere,
// is recorded module-side, and is exposed beside the weather in
// atmoState. Distinct from ROW-66-TA: that frame fills the MOTE
// COUNT off windFor strength (the base stack); this frame fills the
// HAZE'S REACH off weatherFor fogDrift (the +1 layer's own field).
//
// Behavioural where the code allows it: the tree's OWN Q4/M6
// block (Q4_MUFFIN_STAGES through // Q4-END, which contains
// shapeRecipe, the M6 resolver and the ROW102 frame function —
// definitions only) is lifted and run directly. Wiring pins are
// source pins, stated as such (the row66/row31 pattern).
//
// row102TaPins(treeUrl) -> { pins: [{ id, ok, note }], failed: [ids] }

import { readFileSync } from "node:fs";

export async function row102TaPins(treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };

  let H = null;
  safe(() => {
    const i = game.indexOf("const Q4_MUFFIN_STAGES");
    const j = game.indexOf("// Q4-END");
    if (i < 0 || j < i) return false;
    H = new Function(game.slice(i, j) +
      "; return { shapeRecipe, m6HazeShapeFrame, M6_HAZE_SILHOUETTE_KEY, M6_HAZE_DRIFT_MAX };")();
    return true;
  });

  pin("PIN-R102-1", safe(() => {
    if (!H) return false;
    const f = H.m6HazeShapeFrame({ fogDrift: 5, airKind: "spore" }, 0.5);
    return f && f.verb === "FILL" && f.family === "ANGULAR" &&
      f.silhouetteKey === H.M6_HAZE_SILHOUETTE_KEY &&
      f.filledSegments === 12 && f.segments === 12 && f.fill === 1 &&
      f.drift === 5 && f.driftNear === 2.5 && f.driftFar === 5 &&
      f.fogDrift === 5 && f.breath === 0.5 && H.M6_HAZE_DRIFT_MAX === 5;
  }), "pure FILL frame (orchid spore mist, fogDrift 5): verb/family/fill from the M6 resolver (credit, 12 twelfths); the haze breathes at its full 5-unit reach, near +2.5 / far +5 at breath 0.5");

  pin("PIN-R102-2", safe(() => {
    if (!H) return false;
    const ash = H.m6HazeShapeFrame({ fogDrift: 3, airKind: "cinder" }, -1);
    const log = H.m6HazeShapeFrame({ fogDrift: 1, airKind: "dust" }, 1);
    return ash && ash.filledSegments === 7 && ash.drift === 2.9167 && ash.driftNear === -2.9167 && ash.driftFar === -5.8334 &&
      log && log.filledSegments === 2 && log.drift === 0.8333 && log.driftNear === 0.8333 && log.driftFar === 1.6666;
  }), "mid drift fills in twelfths (ashfall/delta fogDrift 3 -> 7 twelfths, reach 2.9167; logos fogDrift 1 -> 2 twelfths, reach 0.8333); a negative breath pulls the haze in by the same filled reach");

  pin("PIN-R102-3", safe(() => {
    if (!H) return false;
    let mono = true, prev = -1;
    for (let d = 0; d <= 5.0001; d += 0.5) {
      const f = H.m6HazeShapeFrame({ fogDrift: Math.min(5, d) }, 0);
      if (!f || f.drift < prev) { mono = false; break; }
      prev = f.drift;
    }
    const still = H.m6HazeShapeFrame({ fogDrift: 0, airKind: "dust" }, 0.25);
    const c7 = H.shapeRecipe("credit", { twelfths: 7 });
    return mono &&
      still && still.filledSegments === 0 && still.fill === 0 && still.drift === 0 && still.driftNear === 0 &&
      H.m6HazeShapeFrame(null) === null && H.m6HazeShapeFrame("haze") === null &&
      H.m6HazeShapeFrame({}) === null && H.m6HazeShapeFrame({ airKind: "dust" }) === null &&
      H.m6HazeShapeFrame({ fogDrift: 3 }) === null &&
      c7 && c7.fill === 7 / 12 && c7.family === "ANGULAR";
  }), "gating + resolver parity + monotonicity: still air fills zero twelfths (Graphics #1 fog stands); no frame for garbage input or a missing breath; the reach is the resolver's own credit read (twelfths -> fill) and never falls as fogDrift rises");

  pin("PIN-R102-4", safe(() => {
    const sa = game.slice(game.indexOf("function stepAtmosphere"), game.indexOf("function stepAtmosphere") + 3400);
    return sa.includes("const hf102 = m6HazeShapeFrame(wx, br);") &&
      sa.includes("scene.fog.near = fogBaseNear + hf102.driftNear") &&
      sa.includes("scene.fog.far = fogBaseFar + hf102.driftFar") &&
      sa.includes("hazeShape102 = hf102");
  }), "rendered wiring (source pin): stepAtmosphere reads the FILL frame off its own weatherFor record and sets the scene fog's near/far from it, recording the frame module-side — the haze's filled reach is drawn, not data-only");

  pin("PIN-R102-5", safe(() => {
    const as = game.slice(game.indexOf("atmoState: () =>"), game.indexOf("atmoState: () =>") + 800);
    return as.includes("hazeShape: hazeShape102") &&
      game.includes('const M6_HAZE_SILHOUETTE_KEY = "the realm\'s haze, breathing in twelfths of its drift"');
  }), "exposure (source pin): atmoState exposes the haze's hazeShape beside the weather, and the frame's silhouette key stands in the tree");

  pin("PIN-R102-6", safe(() => {
    return game.includes("m4Touch(66, {}); m4Touch(102, {});") &&
      game.includes('scentSrEncounterForClass("S-WATER")') &&
      game.includes("if (sfx.windGain && sfx.ctx) sfx.windGain.gain.setTargetAtTime(0.02 + 0.06 * w.strength, sfx.ctx.currentTime, 0.4);") &&
      game.includes("if (scene.fog && fogBaseNear !== null && wx.fogDrift > 0) {");
  }), "GUARD the stack's other legs stand untouched: the river-entry m4Touch(102) latch (To), the S-WATER spaced class pad in stepWaterLife (Sm), the wind-gain audio bed read in stepAtmosphere (So), and the fog-breath gate itself (fogDrift > 0 — still realms keep Graphics #1 fog) are byte-identical (holds on the baseline tree too)");

  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id) };
}
