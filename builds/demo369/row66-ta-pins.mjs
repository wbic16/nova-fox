// row66-ta-pins.mjs — ROW-66-TA (EE 4027 sequential) pins PIN-R66-1..6.
// Row 66, Atmosphere stack (F-GAME-110/111/112): the missing
// taste->shape leg. In stepAtmosphere, the mote field — the
// realm's air made visible, 240 motes around the camera —
// performs GROK-1C's FILL verb keyed to windFor's own strength:
// shapeRecipe("credit", {twelfths}) supplies family ANGULAR,
// the twelfths measure and the fill fraction; the frame
// (m6AtmosphereShapeFrame) drives the field's draw range in
// stepAtmosphere, is recorded on the points object's userData,
// and is exposed beside the wind in atmoState.
//
// Behavioural where the code allows it: the tree's OWN Q4/M6
// block (Q4_MUFFIN_STAGES through // Q4-END, which contains
// shapeRecipe, the M6 resolver and the ROW66 frame function —
// definitions only) is lifted and run directly. Wiring pins are
// source pins, stated as such (the row31/row124 pattern).
//
// row66TaPins(treeUrl) -> { pins: [{ id, ok, note }], failed: [ids] }

import { readFileSync } from "node:fs";

export async function row66TaPins(treeUrl) {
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
      "; return { shapeRecipe, m6AtmosphereShapeFrame, M6_ATMOSPHERE_SILHOUETTE_KEY, M6_ATMOSPHERE_FIELD_COUNT };")();
    return true;
  });

  pin("PIN-R66-1", safe(() => {
    if (!H) return false;
    const f = H.m6AtmosphereShapeFrame({ strength: 0.25, gust: false });
    return f && f.verb === "FILL" && f.family === "ANGULAR" &&
      f.silhouetteKey === H.M6_ATMOSPHERE_SILHOUETTE_KEY &&
      f.filledSegments === 3 && f.segments === 12 && f.fill === 0.25 &&
      f.moteCount === 60 && f.strength === 0.25 && f.gust === false &&
      H.M6_ATMOSPHERE_FIELD_COUNT === 240;
  }), "pure FILL frame (calm wind, strength 0.25): verb/family/fill from the M6 resolver (credit, 3 twelfths); the field shows 60 of its 240 motes");

  pin("PIN-R66-2", safe(() => {
    if (!H) return false;
    const strong = H.m6AtmosphereShapeFrame({ strength: 0.75, gust: false });
    const gust = H.m6AtmosphereShapeFrame({ strength: 0.9, gust: true });
    return strong && strong.filledSegments === 9 && strong.fill === 0.75 && strong.moteCount === 180 &&
      gust && gust.filledSegments === 12 && gust.fill === 1 && gust.moteCount === 240 && gust.gust === true;
  }), "strong wind fills 9 twelfths (180 motes); a gust fills the field whole (12 twelfths, all 240 motes)");

  pin("PIN-R66-3", safe(() => {
    if (!H) return false;
    let mono = true, prev = -1;
    for (let s = 0.1; s <= 1.0001; s += 0.1) {
      const f = H.m6AtmosphereShapeFrame({ strength: Math.min(1, s), gust: false });
      if (!f || f.moteCount < prev) { mono = false; break; }
      prev = f.moteCount;
    }
    const c3 = H.shapeRecipe("credit", { twelfths: 3 });
    const c9 = H.shapeRecipe("credit", { twelfths: 9 });
    return mono &&
      H.m6AtmosphereShapeFrame(null) === null && H.m6AtmosphereShapeFrame("wind") === null &&
      H.m6AtmosphereShapeFrame({}) === null && H.m6AtmosphereShapeFrame({ gust: true }) === null &&
      c3 && c3.fill === 0.25 && c3.family === "ANGULAR" && c9 && c9.fill === 0.75;
  }), "gating + resolver parity + monotonicity: no frame for garbage input; the fill is the resolver's own credit read (twelfths -> fill), and the field count never falls as strength rises");

  pin("PIN-R66-4", safe(() => {
    const sa = game.slice(game.indexOf("function stepAtmosphere"), game.indexOf("function stepAtmosphere") + 2600);
    return sa.includes("const af66 = m6AtmosphereShapeFrame(w);") &&
      sa.includes("motePts.geometry.setDrawRange(0, af66.moteCount)") &&
      sa.includes("motePts.userData.atmosphereShape = af66");
  }), "rendered wiring (source pin): stepAtmosphere reads the FILL frame off its own windFor record and sets the mote field's draw range from it, recording the frame on the points object — the fill is drawn, not data-only");

  pin("PIN-R66-5", safe(() => {
    const as = game.slice(game.indexOf("atmoState: () =>"), game.indexOf("atmoState: () =>") + 700);
    return as.includes("atmosphereShape: motePts ? (motePts.userData.atmosphereShape || null) : null") &&
      game.includes("const MOTE_COUNT = 240, MOTE_BOX = 14;");
  }), "exposure (source pin): atmoState exposes the field's atmosphereShape beside the wind, and the shipped field the fill measures is the 240-mote field (MOTE_COUNT stands)");

  pin("PIN-R66-6", safe(() => {
    return game.includes("m4Touch(66, {}); m4Touch(102, {});") &&
      game.includes('scentSrEncounterForClass("S-WATER")') &&
      game.includes("if (sfx.windGain && sfx.ctx) sfx.windGain.gain.setTargetAtTime(0.02 + 0.06 * w.strength, sfx.ctx.currentTime, 0.4);");
  }), "GUARD the stack's other legs stand untouched: the river-entry m4Touch(66) latch (To), the S-WATER spaced class pad in stepWaterLife (Sm), and the wind-gain audio bed read in stepAtmosphere (So) are byte-identical (holds on the baseline tree too)");

  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id) };
}
