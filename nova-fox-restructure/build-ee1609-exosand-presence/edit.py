#!/usr/bin/env python3
import pathlib, sys
root = pathlib.Path(sys.argv[1])
def rep(path, old, new, n=1):
    p = root/path; t = p.read_text()
    assert t.count(old) == n, (path, t.count(old), old[:80])
    p.write_text(t.replace(old, new)); print("ok", path, old[:50].replace("\n"," "))

# ---- world.js: warmth heat blend ----
rep("world.js", """// The vertex-colour multiplier a warmth value applies over a cell's
// standing shade: 1 (no change) at ambient, rising toward the warm
// tint's hue with a small luminance lift \\u2014 heat you can see. The
// view multiplies its standing vertex colours by this in place; it
// never remeshes for warmth.
export function thermalWarmMultiplier(realmId, warmth) {
  const w = Math.max(0, Math.min(1, warmth));
  const tint = warmTintFor(realmId);
  const n = [((tint >> 16) & 255) / 255, ((tint >> 8) & 255) / 255,
    (tint & 255) / 255];
  return n.map((v) => 1 + w * (v - 1) * 0.85 + w * 0.2 * v);
}""",
"""// The vertex-colour multiplier a warmth value applies over a cell's
// standing shade: 1 (no change) at ambient, rising toward the warm
// tint's hue with a small luminance lift — heat you can see. The
// view multiplies its standing vertex colours by this in place; it
// never remeshes for warmth.
//
// EE 1609 (F-GAME-77 played-path fix): the accent lean alone is a
// null effect in any realm whose wg7 accent is achromatic — Nova's
// accent is rgb(17,17,17), which hue-normalises to white, so the
// old formula gave a uniform brightness lift and no hue shift at
// all in the starting realm. The effective tint now ALSO blends
// toward a universal heat tint (the amber register, the same in
// every realm) by THERMAL_HEAT_LEAN, and the lift rides the blended
// tint at THERMAL_HEAT_LIFT: as warmth rises the warmed colour
// differs from base in HUE as well as brightness in EVERY realm,
// while the realm's own accent still leans the result — two realms
// keep two different warm multipliers, derived, never tabled.
export const THERMAL_ACCENT_LEAN = 0.85; // lean toward the effective tint (XS-1 term)
export const THERMAL_LIFT = 0.2;         // luminance lift over the effective tint (XS-1 term)
export const THERMAL_HEAT_TINT = [1, 0.6, 0.26]; // the universal heat tint (amber register)
export const THERMAL_HEAT_LEAN = 0.6;    // share of the effective tint taken by the heat tint
export const THERMAL_HEAT_LIFT = 0.15;   // extra lift in the heat tint's own channels
export function thermalWarmMultiplier(realmId, warmth) {
  const w = Math.max(0, Math.min(1, warmth));
  const tint = warmTintFor(realmId);
  const n = [((tint >> 16) & 255) / 255, ((tint >> 8) & 255) / 255,
    (tint & 255) / 255];
  const eff = n.map((v, i) => v * (1 - THERMAL_HEAT_LEAN)
    + THERMAL_HEAT_TINT[i] * THERMAL_HEAT_LEAN);
  return eff.map((v, i) => 1 + w * (v - 1) * THERMAL_ACCENT_LEAN
    + w * THERMAL_LIFT * v + w * THERMAL_HEAT_LIFT * THERMAL_HEAT_TINT[i]);
}""")

# ---- world.js: meltWouldFlow (pure, in applyMelt's own terms) ----
rep("world.js", """// One melt event at (foxX, foxZ): the thermal field near the fox is""",
"""// EE 1609: would an activation here change at least one cell?
// applyMelt's own terms, read purely — the same candidate radius,
// the same meltRefusal gate, the same slump-toward-lowest-neighbour
// rule on the same standing heights, the same bedrock/deepstone
// yield check — WITHOUT mutating anything: no field boost, no
// override, no layer cell. game3.js asks this BEFORE spending flux,
// so a press on ground that cannot flow costs nothing.
export function meltWouldFlow(layer, field, sub, realmId, foxX, foxZ) {
  const cx = Math.floor(foxX), cz = Math.floor(foxZ);
  const heightOf = (x, z) => sub.groundHeightAt(realmId, x, z);
  for (let x = cx - MELT_RADIUS - 1; x <= cx + MELT_RADIUS + 1; x++) {
    for (let z = cz - MELT_RADIUS - 1; z <= cz + MELT_RADIUS + 1; z++) {
      if (Math.hypot(x + 0.5 - foxX, z + 0.5 - foxZ) > MELT_RADIUS) continue;
      if (meltRefusal(sub, realmId, x, z)) continue;
      const cur = heightOf(x, z);
      let lowest = cur;
      for (const [dx, dz] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        lowest = Math.min(lowest, heightOf(x + dx, z + dz));
      }
      if (cur <= lowest) continue; // the hollow: flow pools here, it does not yield
      let delta = Math.min(cur - lowest, MELT_MAX_DELTA);
      while (delta > 0) {
        const y = cur - delta + 1;
        const bb = baseBlockAt(sub, realmId, x, y, z, heightAt(realmId, x, z));
        if (bb === BLOCK.BEDROCK || bb === BLOCK.DEEPSTONE) delta--;
        else break;
      }
      if (delta > 0) return true;
    }
  }
  return false;
}
// One melt event at (foxX, foxZ): the thermal field near the fox is""")

# ---- game3.js: TILE.SAND ----
rep("game3.js", """  MOSS: 18, SHALE: 19, // v5 (feedback #10)
};""",
"""  MOSS: 18, SHALE: 19, // v5 (feedback #10)
  SAND: 20, // EE 1609: warm sand wears its own face — not ash's
};""")
rep("game3.js", """  atlasCanvas = cv; // kept: per-realm variants are drawn from it""",
"""  // Sand (EE 1609): warm sand in the game's register — a pale gold
  // base with darker and lighter gold speckles, drawn like every
  // other tile, so sandstone ground reads as SAND at play distance.
  tile(TILE.SAND, "#e6c87c", ["#d9b25f", "#f2dc9a", "#c9a44a"], 46, 3);
  atlasCanvas = cv; // kept: per-realm variants are drawn from it""")
rep("game3.js", """  [BLOCK.SANDSTONE]: [TILE.ASH_SIDE, TILE.ASH_SIDE, TILE.ASH_SIDE],""",
"""  [BLOCK.SANDSTONE]: [TILE.SAND, TILE.SAND, TILE.SAND],""")

# ---- game3.js: teaching toast names the key ----
rep("game3.js", """function onMonsterDefeated(m) {""",
"""// EE 1609: the shaping teaching names the verb's key — the shipped
// BEAT-sandskill line PLUS the melt verb's current binding label,
// composed at fire time from the BIND store through keyName, the
// way updateSkillsLine and the field guide read live bindings —
// so a remapped verb is named truly here too.
function sandSkillToastText() {
  return BEAT_LINES["BEAT-sandskill"] + " [" + keyName(BIND.sandMelt) + "]";
}
function onMonsterDefeated(m) {""")
rep("game3.js", """    toast(BEAT_LINES["BEAT-sandskill"], 8000);""",
"""    toast(sandSkillToastText(), 8000);""")

# ---- game3.js: no spend without flow ----
rep("game3.js", """  const spend = trySpendFlux(eco, MELT_FLUX_COST);""",
"""  // EE 1609: meltability BEFORE spend — a press on ground that
  // cannot flow costs no flux and says why (it takes sand).
  if (!meltWouldFlow(xsMeltLayer, xsThermalField, sub, state.realm,
      state.pos.x, state.pos.z)) {
    damagePopup("the sand warms \\u2014 but this ground will not flow \\u2014 it takes sand under your paws to melt", "#8d99b0");
    return;
  }
  const spend = trySpendFlux(eco, MELT_FLUX_COST);""")
rep("game3.js", """    damagePopup("the sand warms \\u2014 but this ground will not flow", "#8d99b0");""",
"""    damagePopup("the sand warms \\u2014 but this ground will not flow \\u2014 it takes sand under your paws to melt", "#8d99b0");""")

# ---- test3.mjs: imports ----
rep("test3.mjs", "warmTintFor, thermalWarmMultiplier, newThermalField,",
    "warmTintFor, thermalWarmMultiplier, THERMAL_ACCENT_LEAN, THERMAL_LIFT, THERMAL_HEAT_TINT, THERMAL_HEAT_LEAN, THERMAL_HEAT_LIFT, newThermalField,")
rep("test3.mjs", "foxInMelt, applyMelt,", "foxInMelt, meltWouldFlow, applyMelt,")

# ---- test3.mjs: XS-1 re-pin (named) ----
rep("test3.mjs", """  check("XS-1 pin: the warm multiplier is identity at ambient and leans toward the accent hue when warm",""",
"""  check("XS-1 pin (EE 1609 RE-PIN — multiplier formula: accent lean + universal heat blend; assertions re-derived, same spirit): the warm multiplier is identity at ambient and leans toward the accent hue when warm",""")

# ---- test3.mjs: XS-2 order re-pin (named) ----
rep("test3.mjs", """  check("XS-2 pin (source): the verb's order is gate -> spend -> melt (a refusal melts zero cells)",
    meltVerbSrc.indexOf("!xsSandSkill.held") < meltVerbSrc.indexOf("trySpendFlux") &&
    meltVerbSrc.indexOf("trySpendFlux") < meltVerbSrc.indexOf("applyMelt"));""",
"""  check("XS-2 pin (source, EE 1609 RE-PIN — verb order: gate -> meltability -> spend -> melt; the pin's intent, no melt without spend, survives; spend-without-melt was the defect)",
    meltVerbSrc.indexOf("!xsSandSkill.held") < meltVerbSrc.indexOf("meltWouldFlow") &&
    meltVerbSrc.indexOf("meltWouldFlow") < meltVerbSrc.indexOf("trySpendFlux") &&
    meltVerbSrc.indexOf("trySpendFlux") < meltVerbSrc.indexOf("applyMelt"));""")

# ---- test3.mjs: new EE 1609 section before the final tally ----
rep("test3.mjs", """console.log(`\\n${pass} passed, ${fail} failed`);""",
"""// ---------- ExoSand PRESENCE FIX (EE 1609, F-GAME-77/78): sand looks like sand, warmth reads as heat, no spend without flow, the teaching names the key ----------
{
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const approx = (a, b) => a.length === b.length && a.every((v, i) => Math.abs(v - b[i]) < 1e-9);
  // #1 — sand looks like sand (source inspection, stated as such: the atlas is canvas-drawn at runtime)
  check("EE1609 pin (source inspection): SANDSTONE wears TILE.SAND on all faces, TILE.SAND is drawn in the atlas builder, and its slot fits the 6x4 atlas",
    gameSrc.includes("[BLOCK.SANDSTONE]: [TILE.SAND, TILE.SAND, TILE.SAND]") &&
    gameSrc.includes("SAND: 20") && gameSrc.includes('tile(TILE.SAND, "#e6c87c"') && 20 < 6 * 4);
  // #2 — warmth reads as heat in every realm: exact values, derived above from the named constants
  check("EE1609 pin: thermalWarmMultiplier exact values for nova / logos / halycon at warmth 0, 0.5, 1 (heat-blend formula)",
    approx(thermalWarmMultiplier("nova", 0), [1, 1, 1]) &&
    approx(thermalWarmMultiplier("nova", 0.5), [1.175, 1.019, 0.8864]) &&
    approx(thermalWarmMultiplier("nova", 1), [1.35, 1.038, 0.7728]) &&
    approx(thermalWarmMultiplier("logos", 0.5), [1.175, 1.019, 0.7398117647]) &&
    approx(thermalWarmMultiplier("logos", 1), [1.35, 1.038, 0.4796235294]) &&
    approx(thermalWarmMultiplier("halycon", 0.5), [1.007, 1.019, 0.6978117647]) &&
    approx(thermalWarmMultiplier("halycon", 1), [1.014, 1.038, 0.3956235294]) &&
    THERMAL_HEAT_TINT.length === 3 && THERMAL_ACCENT_LEAN === 0.85 && THERMAL_LIFT === 0.2);
  check("EE1609 pin: Nova at warmth 1 is NOT a uniform scalar — a channel pair differs by >= 0.15 (hue shift, not just brightness)",
    (() => { const m = thermalWarmMultiplier("nova", 1); return Math.max(...m) - Math.min(...m) >= 0.15; })());
  check("EE1609 pin: the derivation's spirit holds — two realms, two different warm multipliers, both recomputed from the realm coordinate",
    !approx(thermalWarmMultiplier("nova", 1), thermalWarmMultiplier("logos", 1)) &&
    !approx(thermalWarmMultiplier("logos", 1), thermalWarmMultiplier("halycon", 1)));
  // #3 — meltWouldFlow: pure, in applyMelt's own terms
  const sub = new Subspace();
  let slope = null;
  for (let x = -40; x < 60 && !slope; x++) for (let z = -40; z < 60; z++) {
    if (!isSandBearingAt(sub, "logos", x, z) || meltRefusal(sub, "logos", x, z)) continue;
    const h = sub.groundHeightAt("logos", x, z);
    const ns = [[1, 0], [-1, 0], [0, 1], [0, -1]].map(([dx, dz]) => sub.groundHeightAt("logos", x + dx, z + dz));
    if (Math.min(...ns) <= h - 2) slope = { x, z };
  }
  let grassCell = null;
  const surfB = (realm, x, z) => { const h = heightAt(realm, x, z); return baseBlockAt(sub, realm, x, h, z, h); };
  for (let x = -40; x < 60 && !grassCell; x++) for (let z = -40; z < 60; z++) {
    if (surfB("nova", x, z) !== BLOCK.GRASS) continue;
    let iso = true;
    for (let dx = -5; dx <= 5 && iso; dx++) for (let dz = -5; dz <= 5; dz++) {
      if (surfB("nova", x + dx, z + dz) === BLOCK.SANDSTONE) { iso = false; break; }
    }
    if (iso) grassCell = { x, z };
  }
  const fP = newThermalField(); const lP = newMeltLayer();
  const gridBefore = [];
  for (let x = -8; x < 8; x++) for (let z = -8; z < 8; z++) gridBefore.push(sub.groundHeightAt("logos", slope.x + x, slope.z + z));
  check("EE1609 pin: meltWouldFlow answers true on a meltable sand slope and false on non-sand ground",
    meltWouldFlow(lP, fP, sub, "logos", slope.x + 0.5, slope.z + 0.5) === true &&
    !!grassCell && meltWouldFlow(lP, fP, sub, "nova", grassCell.x + 0.5, grassCell.z + 0.5) === false);
  check("EE1609 pin: meltWouldFlow is pure — ground, layer, and field are unchanged by asking",
    JSON.stringify(gridBefore) === JSON.stringify((() => { const g = []; for (let x = -8; x < 8; x++) for (let z = -8; z < 8; z++) g.push(sub.groundHeightAt("logos", slope.x + x, slope.z + z)); return g; })()) &&
    lP.cells.size === 0 && lP.events === 0 && fP.cells.size === 0);
  const meltVerbSrc2 = gameSrc.slice(gameSrc.indexOf("function trySandMelt"), gameSrc.indexOf("function tryShapeStrike"));
  check("EE1609 pin (source): the no-flow press is free and says why — meltability precedes spend in trySandMelt and the popup names sand as the requirement",
    meltVerbSrc2.indexOf("meltWouldFlow") < meltVerbSrc2.indexOf("trySpendFlux") &&
    meltVerbSrc2.includes("it takes sand under your paws to melt"));
  // #4 — the teaching names the key (source inspection, stated as such: the toast is a view surface)
  check("EE1609 pin (source inspection): the sandskill teaching toast is composed at fire time from the live BIND store (shipped line + binding label)",
    gameSrc.includes("function sandSkillToastText()") &&
    gameSrc.includes('BEAT_LINES["BEAT-sandskill"] + " [" + keyName(BIND.sandMelt) + "]"') &&
    gameSrc.includes("toast(sandSkillToastText(), 8000)"));
}

console.log(`\\n${pass} passed, ${fail} failed`);""")
print("ALL EDITS OK")
