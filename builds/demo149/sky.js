// ---------- sky.js: atmosphere, stars, galaxies (pure module) ----------
// Modularization Step 2 (EE 1648): extracted from world.js, the block
// that opened "the sky: atmosphere, stars, galaxies (A2-SKYSSO, build
// 42 attempt 2)", byte-for-byte apart from this header and the
// `export ` prefixes kept as written. One function stayed behind:
// mixHex, which world.js's own derivedPaletteFor consumes (it is a
// colour helper of the palette, and the block borrows it).
//
// Flat-scope contract: no top-level import. This module reads TWO
// symbols supplied by earlier assembly parts, exactly as the design's
// rule 3 allows: realmCoord (subspaceViewpoint) and mixHex
// (skyStopsFor, atmosphereFor), both from world.js. build3.py places
// this part directly after world. A standalone import (test3.mjs)
// must supply those two on globalThis before any call; the
// calls are all inside function bodies, so import time needs nothing.

// ---------- the sky: atmosphere, stars, galaxies (A2-SKYSSO, build 42 attempt 2) ----------
// Pure module — no DOM, no THREE, no storage — exactly like
// feedback.js / ideas.js: the game glue (game3.js) builds the real
// THREE objects from the data and decisions made here, and tests
// drive this module directly.
//
// Why this exists: the sky used to be a flat void colour plus fog
// ("the engine has no gradient skybox" — world.js palette note).
// Will, Play 1: "the sky should have atmosphere and stars/galaxies".
// So: a per-realm gradient dome derived from the realm's OWN palette
// (horizon = its fog colour, mid = fog lifted toward its sky light,
// zenith = its void deepened toward its accent), a deterministic
// starfield on that dome, and deterministic spiral galaxies — all
// in the world's palette idiom, per-realm where the realm colour
// scheme applies. Deterministic (seeded by a string hash, never
// Math.random) so every fox sees the same sky and tests can pin it.

export const SKY_DOME_RADIUS = 320; // inside the camera far plane (400, game3.js)
export const SKY_STAR_COUNT = 1400;
export const SKY_STAR_SEED = "nova-fox-sky";

// A small deterministic hash + PRNG (mulberry32), in the same
// spirit as world.js's hashStringJS: same seed, same sky, always.
export function skyHash(str) {
  let h = 2166136261 >>> 0;
  for (let i = 0; i < String(str).length; i++) {
    h ^= String(str).charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}
export function skyRandom(seedStr) {
  let a = skyHash(seedStr) || 1;
  return function () {
    a |= 0; a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export function hexRgb(hex) {
  return [((hex >> 16) & 255) / 255, ((hex >> 8) & 255) / 255, (hex & 255) / 255];
}

// The atmosphere gradient for a palette: four stops from horizon
// to zenith. Horizon is the realm's fog (the haze the world already
// fades into), the low sky lifts that fog toward the hemisphere sky
// light, the high sky falls toward the void, and the zenith is the
// void warmed a touch by the realm accent — depth, not a flat fill.
export function skyStopsFor(pal) {
  if (!pal) return [];
  const horizon = pal.fog;
  const low = mixHex(pal.fog, pal.hemiSky, 0.38);
  const high = mixHex(pal.void, pal.hemiSky, 0.16);
  const zenith = mixHex(pal.void, pal.accent, 0.07);
  return [
    { offset: 0.0, color: horizon },
    { offset: 0.28, color: low },
    { offset: 0.62, color: high },
    { offset: 1.0, color: zenith },
  ];
}
// Colour of the gradient at dome height t (0 = horizon, 1 = zenith),
// by linear interpolation between the stops above.
export function skyColorAt(pal, t) {
  const stops = skyStopsFor(pal);
  if (!stops.length) return 0;
  const x = Math.max(0, Math.min(1, t));
  for (let i = 1; i < stops.length; i++) {
    if (x <= stops[i].offset) {
      const a = stops[i - 1], b = stops[i];
      const f = (x - a.offset) / ((b.offset - a.offset) || 1);
      return mixHex(a.color, b.color, f);
    }
  }
  return stops[stops.length - 1].color;
}
// The atmosphere treatment as one record the glue applies whole:
// gradient stops plus the haze band (the fog the scene already
// carries, named here so the sky and the world fog agree) and the
// star/galaxy tint (the realm's sky light, so a realm's stars are
// dressed in its own colours).
export function atmosphereFor(pal) {
  if (!pal) return null;
  return {
    stops: skyStopsFor(pal),
    hazeColor: pal.fog,
    hazeNear: pal.fogNear,
    hazeFar: pal.fogFar,
    starTint: mixHex(0xffffff, pal.hemiSky, 0.35),
    galaxyTint: mixHex(pal.accent, pal.hemiSky, 0.4),
  };
}

// ---------- the view of subspace (Will, EE 1286) ----------------------
// "stars in Nova Fox render from a view of subspace." The sky is
// NOT a decorated dome: what a realm's sky shows is the view into
// subspace from that realm's position. The galaxies and the stars
// are structures IN subspace, at authored subspace positions; a
// realm sees them from where it sits, by projection. Realm colour
// already derives from the rift coordinate (EE 1244, numbers as
// crude RGB keys); the sky composes with that rule — the sky is
// the coordinate's VIEW of subspace, so realm-to-realm sky
// differences follow from position: the same subspace, viewed
// from a different coordinate, is a different sky. Nothing in the
// sky is pinned per realm.
//
// The coordinate -> viewpoint mapping: a realm's 9-component rift
// coordinate is grouped by stride three (the three phext triplets
// interleaved) and summed, then scaled:
//   viewpoint = SUBSPACE_VIEW_SCALE *
//     [ c0+c3+c6, c1+c4+c7, c2+c5+c8 ]
// Nova Prime [1,1,1, 1,1,1, 1,1,1] therefore views subspace from
// (6,6,6); Trust Fall [7,1,1, 1,1,1, 1,1,1] from (18,6,6);
// Ashfall Haven [10,10,1, 1,1,1, 1,10,10] from (24,42,24).
export const SUBSPACE_VIEW_SCALE = 2;
export function subspaceViewpoint(realmId) {
  const c = realmCoord(realmId);
  if (!c) return null;
  return [
    SUBSPACE_VIEW_SCALE * (c[0] + c[3] + c[6]),
    SUBSPACE_VIEW_SCALE * (c[1] + c[4] + c[7]),
    SUBSPACE_VIEW_SCALE * (c[2] + c[5] + c[8]),
  ];
}

// The starfield IN subspace: SKY_STAR_COUNT points in a ball of
// radius SUBSPACE_STAR_RADIUS about the subspace origin, from a
// fixed seed — the same stars for every realm, seen from
// different viewpoints. starField(realmId) projects them onto
// that realm's dome (direction from the viewpoint, at dome
// radius); starField() with no realm is Nova Prime's view.
export const SUBSPACE_STAR_RADIUS = 170;
let _subStars = null;
export function subspaceStars() {
  if (_subStars) return _subStars;
  const rnd = skyRandom(SKY_STAR_SEED);
  const out = [];
  for (let i = 0; i < SKY_STAR_COUNT; i++) {
    const u = rnd() * 2 - 1;
    const th = rnd() * Math.PI * 2;
    const s = Math.sqrt(Math.max(0, 1 - u * u));
    const r = SUBSPACE_STAR_RADIUS * Math.cbrt(rnd());
    out.push({
      pos: [r * s * Math.cos(th), r * u, r * s * Math.sin(th)],
      bright: 0.35 + rnd() * 0.65,
      size: rnd() < 0.08 ? 2 : 1,
    });
  }
  _subStars = out;
  return out;
}
function projectToDome(viewpoint, pos) {
  const dx = pos[0] - viewpoint[0], dy = pos[1] - viewpoint[1], dz = pos[2] - viewpoint[2];
  const d = Math.hypot(dx, dy, dz) || 1;
  return { x: SKY_DOME_RADIUS * dx / d, y: SKY_DOME_RADIUS * dy / d, z: SKY_DOME_RADIUS * dz / d, distance: d };
}
export function starField(realmId = "nova") {
  const vp = subspaceViewpoint(realmId) || subspaceViewpoint("nova");
  return subspaceStars().map((s) => {
    const p = projectToDome(vp, s.pos);
    return { x: p.x, y: p.y, z: p.z, bright: s.bright, size: s.size };
  });
}

// The galaxies: six named spiral structures IN subspace. Each
// carries an authored subspace position (pos, in the frame above),
// a physical size (size, subspace units — its disc radius), a disc
// normal, and its palette-independent identity (colour, arms,
// spin) — the glue tints them per-realm via
// atmosphereFor().galaxyTint. The geography is authored ONCE, as a
// map is: from Nova Prime's viewpoint (6,6,6) the Pale Wheel
// (pos 8,26,4; distance ~20.2) lies ~8.1 degrees from the zenith
// with an angular diameter of ~27.8 degrees, and the Ember Spiral
// (pos 1,24,11; distance ~19.3) lies ~21.5 degrees from the zenith
// with an angular diameter of ~31.8 degrees — F-GROK-13's zenith
// legibility holds BY THE GEOGRAPHY, not by pinning. From Trust
// Fall's viewpoint (18,6,6) the same two sit ~26.8 and ~44.4
// degrees from the zenith (27.0 and 44.6): a different sky, derived, never
// re-pinned.
export const SKY_GALAXIES = [
  { name: "the Pale Wheel", pos: [8, 26, 4], size: 5, normal: [-0.07, -0.99, 0.07], color: 0xbfd8ff, arms: 2, spin: 0.9 },
  { name: "the Ember Spiral", pos: [1, 24, 11], size: 5.5, normal: [0.25, -0.91, -0.25], color: 0xffc9a3, arms: 2, spin: 1.2 },
  { name: "the Violet Reach", pos: [-14, 8, 22], size: 6, normal: [0.77, -0.08, -0.62], color: 0xd6b3ff, arms: 3, spin: 0.7 },
  { name: "the Green Veil", pos: [18, 20, 18], size: 4.5, normal: [-0.55, -0.64, -0.55], color: 0xa8ffd0, arms: 2, spin: 1.4 },
  { name: "the Far Choir", pos: [24, 2, -10], size: 5, normal: [-0.73, 0.16, 0.65], color: 0xfff0b3, arms: 3, spin: 1.0 },
  { name: "the Low Halo", pos: [4, -14, 9], size: 4, normal: [0.10, 0.98, -0.15], color: 0xa3e6ff, arms: 2, spin: 1.1 },
];
// One galaxy as seen from one realm: the full derivation —
// direction from the realm's viewpoint, subspace distance,
// zenith offset, azimuth/elevation, and apparent (angular) size
// from its physical size and distance.
export function galaxyView(g, realmId = "nova") {
  const vp = subspaceViewpoint(realmId) || subspaceViewpoint("nova");
  const dx = g.pos[0] - vp[0], dy = g.pos[1] - vp[1], dz = g.pos[2] - vp[2];
  const distance = Math.hypot(dx, dy, dz) || 1;
  const dir = [dx / distance, dy / distance, dz / distance];
  const angularRadiusRad = Math.atan(g.size / distance);
  return {
    name: g.name, realm: realmId, viewpoint: vp,
    direction: dir, distance,
    azimuth: Math.atan2(dir[2], dir[0]),
    elevation: Math.asin(Math.max(-1, Math.min(1, dir[1]))),
    zenithOffsetRad: Math.acos(Math.max(-1, Math.min(1, dir[1]))),
    zenithOffsetDeg: Math.acos(Math.max(-1, Math.min(1, dir[1]))) * 180 / Math.PI,
    angularRadiusRad,
    angularRadiusDeg: angularRadiusRad * 180 / Math.PI,
    angularDiameterDeg: 2 * angularRadiusRad * 180 / Math.PI,
    center: { x: SKY_DOME_RADIUS * dir[0], y: SKY_DOME_RADIUS * dir[1], z: SKY_DOME_RADIUS * dir[2] },
  };
}
export function skyGalaxiesForRealm(realmId = "nova") {
  return SKY_GALAXIES.map((g) => galaxyView(g, realmId));
}
export function galaxyCenter(g, realmId = "nova") {
  return galaxyView(g, realmId).center;
}
// Points of one galaxy IN subspace: a flat spiral disc of radius
// g.size around its subspace position, in the plane perpendicular
// to its authored normal. Deterministic per galaxy name.
export function galaxySubspacePoints(g, perGalaxy = 140) {
  const rnd = skyRandom(SKY_STAR_SEED + ":" + g.name);
  const n = [...g.normal];
  const nl = Math.hypot(...n) || 1;
  const nn = n.map((v) => v / nl);
  const up = Math.abs(nn[1]) > 0.9 ? [1, 0, 0] : [0, 1, 0];
  let t1 = [nn[1] * up[2] - nn[2] * up[1], nn[2] * up[0] - nn[0] * up[2], nn[0] * up[1] - nn[1] * up[0]];
  const l1 = Math.hypot(...t1) || 1; t1 = t1.map((v) => v / l1);
  const t2 = [nn[1] * t1[2] - nn[2] * t1[1], nn[2] * t1[0] - nn[0] * t1[2], nn[0] * t1[1] - nn[1] * t1[0]];
  const out = [];
  for (let i = 0; i < perGalaxy; i++) {
    const arm = i % g.arms;
    const f = Math.pow(rnd(), 0.6);
    const ang = (arm / g.arms) * Math.PI * 2 + f * g.spin * 3.2 + (rnd() - 0.5) * 0.35;
    const r = f * g.size;
    out.push({
      pos: [
        g.pos[0] + t1[0] * Math.cos(ang) * r + t2[0] * Math.sin(ang) * r,
        g.pos[1] + t1[1] * Math.cos(ang) * r + t2[1] * Math.sin(ang) * r,
        g.pos[2] + t1[2] * Math.cos(ang) * r + t2[2] * Math.sin(ang) * r,
      ],
      bright: 0.25 + (1 - f) * 0.6 + rnd() * 0.15,
    });
  }
  return out;
}
// Points of one galaxy as one realm sees them: its subspace disc
// projected onto that realm's dome.
export function galaxyPoints(g, perGalaxy = 140, realmId = "nova") {
  const vp = subspaceViewpoint(realmId) || subspaceViewpoint("nova");
  return galaxySubspacePoints(g, perGalaxy).map((p) => {
    const pr = projectToDome(vp, p.pos);
    return { x: pr.x, y: pr.y, z: pr.z, bright: p.bright };
  });
}
export function allGalaxyPoints(perGalaxy = 140, realmId = "nova") {
  const out = [];
  for (const g of SKY_GALAXIES) for (const p of galaxyPoints(g, perGalaxy, realmId)) out.push({ ...p, galaxy: g.name, color: g.color });
  return out;
}
