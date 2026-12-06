// ---------- L2 "Glass Catches the Sun" (EE 2820): the pure readers ----------
// Glass casts no light (it stays out of GLOW_BLOCKS - the standing
// ruling); it ANSWERS light. Two pure readers, pinned PIN-L2-* in
// test3.mjs; game3.js carries only the thin wiring (the glass bucket,
// stepGlassGlint). This is its own module, not part of world.js,
// because world.js's sha256 is pinned by two standing guards
// (F-GAME-143 P10, EE 2448 P9) that L2 has no reason to move.
//   * the capture tint: the realm's own light record (hemiSky, the
//     sky/fog family) in place of the old fixed cool lift;
//   * the glint: how far the view direction is aligned with the realm
//     sun - a factor of exactly 1 outside the cone, rising inside it,
//     capped at GLINT_MAX; its emissive level is capped at the scent
//     halo's 0.85 lerp cap.

export const GLASS_LIFT_BASE = 0.9;
export const GLASS_LIFT_SPAN = 0.7;
// light: a realm light record ({ hemiSky: 0xRRGGBB, ... } - world.js
// lightFor / game3.js viewLight). Returns per-channel multipliers.
export function glassLiftFromLight(light) {
  const h = [(light.hemiSky >> 16) & 255, (light.hemiSky >> 8) & 255, light.hemiSky & 255].map((c) => c / 255);
  const m = Math.max(h[0], h[1], h[2]) || 1;
  return h.map((c) => GLASS_LIFT_BASE + GLASS_LIFT_SPAN * (c / m));
}

export const GLINT_CONE_DEG = 35; // half-angle of the glint cone around the sun
export const GLINT_MAX = 1.6; // the factor's ceiling, on the sun's own line
export const GLINT_CAP = 0.85; // the scent halo's lerp cap (syncMonsterMeshes)
export function glassGlintFactor(view, sunPos) {
  const lv = Math.hypot(view[0], view[1], view[2]);
  const ls = Math.hypot(sunPos[0], sunPos[1], sunPos[2]);
  if (!(lv > 0) || !(ls > 0)) return 1;
  const cosA = (view[0] * sunPos[0] + view[1] * sunPos[1] + view[2] * sunPos[2]) / (lv * ls);
  const cosCone = Math.cos(GLINT_CONE_DEG * Math.PI / 180);
  if (!(cosA > cosCone)) return 1;
  const u = Math.min(1, (cosA - cosCone) / (1 - cosCone));
  return 1 + (GLINT_MAX - 1) * (u * u * (3 - 2 * u));
}
export function glassGlintLevel(factor) {
  return Math.min(GLINT_CAP, Math.max(0, (factor - 1) / (GLINT_MAX - 1)));
}
