// Nova Fox demo2 — the world module: subspace physics + generation.
//
// Two halves, one rule (Will's clarification, REVIEW-1 #4):
//
//   * PHYSICS lives entirely in subspace. Per-scroll Life grids step
//     here; monsters step here; gravity is a per-scroll fact stored
//     here; nearby scrolls act on yours non-locally — the Life step
//     reads across scroll borders, and monsters cross them.
//   * The 3D world is GENERATED from that state: genChunk() is a pure
//     function of (realm seed, the scroll states it touches, chunk
//     coordinates). Same state in -> same blocks out. The view layer
//     (game2.js) holds no world truth of its own; it meshes what this
//     module generates and reports events back for inscription.
//
// The deterministic kernels (seed hash, foam, Life step) run in the
// WASM core (core.rs, carried over from demo v1) when it instantiates,
// with bit-identical JS fallbacks — same algorithms either way.
//
// v3 physics note (Will's feedback #6): the world below does not
// switch, it ACCELERATES. Life density and neighbor pressure feed a
// per-cell GROWTH level that ramps toward its target a few percent
// per tick; generation reads the growth level, so crystal and bloom
// creep in over many ticks and ebb the same way. Nothing derived
// pops in or out of existence. Inscriptions (overrides, scars,
// chisel work, the log itself) are the opposite: instant, permanent,
// exactly as written — Law 8.
//
// The inscription log is the demo's stand-in for runtime WAL segments:
// every consequential event appends a segment, in order, and nothing
// inscribed is ever removed. (On-disk WAL + snapshot/replay and the
// phext-lattice resident world are MVP steps 2-3, as in v1's plan.)

// ---------- constants -------------------------------------------------

// TUNING-LOAD-BEGIN (EXTRACT-3, EE 4877): the game's tuning constants are
// DATA in tuning.json — ONE parameter file, read through this one seam
// (the EXTRACT-1 sense-vocab idiom). Node loads the file as a JSON module;
// build3.py bakes the same file in place of the import line. Every entry
// carries its status (RECORD / KEPT / DERIVED) and a DERIVED value stays
// marked DERIVED in the file — nothing silently hardens. Behaviour-
// preserving: every consumer reads exactly the number its literal held.
import NF_TUNING_DATA from "./tuning.json" with { type: "json" };
// The loader fails closed: every parameter is a finite number with a
// status of record; a DERIVED one names why (its note). NF_TUNING is the
// plain name -> value map the consumers read; NF_TUNING_STATUS says which
// are DERIVED.
export function tuningLoad(data) {
  const params = data && typeof data === "object" && data.params && typeof data.params === "object" ? data.params : null;
  if (!params) throw new Error("tuning.json: no params");
  const values = {}, status = {};
  for (const name of Object.keys(params)) {
    const p = params[name];
    if (!p || typeof p.value !== "number" || !Number.isFinite(p.value)) throw new Error("tuning.json: " + name + " has no finite value");
    if (["RECORD", "KEPT", "DERIVED"].indexOf(p.status) < 0) throw new Error("tuning.json: " + name + " has no status of record");
    if (p.status === "DERIVED" && !(typeof p.note === "string" && p.note.trim())) throw new Error("tuning.json: DERIVED " + name + " names no why");
    values[name] = p.value;
    status[name] = p.status;
  }
  return { values, status };
}
const NF_TUNING_LOADED = tuningLoad(NF_TUNING_DATA);
export const NF_TUNING = NF_TUNING_LOADED.values;
export const NF_TUNING_STATUS = NF_TUNING_LOADED.status;
// TUNING-LOAD-END

export const WORLD_H = 64; // block columns are y in [0, WORLD_H)
export const CHUNK = 16; // chunk edge, in blocks
export const SCROLL = 64; // scroll edge, in blocks (4x4 chunks)
export const LIFE_N = 32; // Life grid edge, in cells (1 cell = 2 blocks)
export const CEIL_Y = 46; // riftstone vault underside when gravity flips

export const BLOCK = {
  AIR: 0, GRASS: 1, DIRT: 2, STONE: 3, WOOD: 4, LEAF: 5,
  ASH: 6, REDROCK: 7, BASALT: 8, EMBER: 9, BRICK: 10,
  DEEPSTONE: 11, SCAR: 12, CRYSTAL: 13, VAULT: 14, BEDROCK: 15,
  SANDSTONE: 16,
  // v5 (feedback #10): two more faces for the world to wear. MOSS
  // caps Nova Prime's lush patches; SHALE bands Ashfall's strata.
  MOSS: 17, SHALE: 18,
  // EE 2214 (XS-3, F-GAME-79): GLASS — sand that melted and set. The
  // next free id in the table (19); solid by the SOLID derivation.
  GLASS: 19,
};
const SOLID = new Set(Object.values(BLOCK).filter((v) => v !== 0));
export function isSolid(b) {
  return SOLID.has(b);
}

// ---------- realms ------------------------------------------------------
// Nova Prime is home. The other ten take the names of the first ten
// ranch nodes (wiring.phext record order) — REVIEW-1 #12. Only the
// first two are open in this demo slice; the rest are named and shut.

// ---------- realms ------------------------------------------------------
// Nova Prime is home. The other ten take the names of the first ten
// ranch nodes (wiring.phext record order) — REVIEW-1 #12. Only the
// first two are open in this demo slice; the rest are named and shut.
//
// Each realm also carries a subspace coordinate — WHERE it sits in
// the 9-component phext space (Will, 2026-11-24: "everything in
// this world is derived from subspace, not simply 'inspired' by
// it"). No written source places the realms, so the positions are
// derived from the SHAPE of CYOA (choose-your-own-adventure.phext,
// 829 content scrolls) itself, by one mechanical rule: the realms,
// in the order above, take the landmarks of CYOA's skeleton in
// corridor/reading order — the entry scroll (1.1.1/1.1.1/1.1.1),
// the Mytheon Arena corridor (Welcome, Basic Orientation, Choose
// Your First Scroll), the four exits the corridor names — and then,
// for the remaining realms, the anchors (lowest coordinate) of
// CYOA's largest remaining library clusters (library 90, 175
// scrolls; library 3, 97; library 7, 78 — library 1's anchor is the
// entry itself, already taken). One honesty flag: the corridor's
// four exit coordinates are written in the corridor scroll but no
// scroll was ever written AT them — the shape names those doors
// without filling them. Every other landmark is an occupied scroll.
// Distances are the lattice's own: the Euclidean length of the
// coordinate difference. The portal ring's geometry is a function
// of that difference (riftRingGeometry, below; game3.js renders it).

export const REALMS = [
  { id: "nova", name: "Nova Prime", seed: "nova-prime", open: true, coord: [1, 1, 1, 1, 1, 1, 1, 1, 1] },
  { id: "ashfall", name: "Ashfall Haven", seed: "ashfall-haven", open: true, coord: [10, 10, 1, 1, 1, 1, 1, 10, 10] },
  { id: "ni-knight", name: "Ni-Knight", seed: "ni-knight", open: true, coord: [10, 10, 2, 1, 1, 1, 1, 10, 10] },
  { id: "logos", name: "Logos Prime", seed: "logos-prime", open: true, coord: [10, 10, 3, 1, 1, 1, 1, 10, 10] },
  { id: "elven", name: "Elven Path", seed: "elven-path", open: true, coord: [10, 1, 1, 1, 2, 1, 1, 10, 1] },
  { id: "orchid", name: "Orchid Flow", seed: "orchid-flow", open: true, coord: [1, 10, 1, 1, 2, 1, 1, 10, 1] },
  { id: "halycon", name: "Halycon Vector", seed: "halycon-vector", open: true, coord: [2, 10, 1, 1, 2, 1, 1, 10, 1] },
  { id: "delta", name: "Delta Wood", seed: "delta-wood", open: true, coord: [3, 10, 1, 1, 2, 1, 1, 10, 1] },
  { id: "willow", name: "Best Willow", seed: "best-willow", open: true, coord: [90, 1, 1, 1, 1, 1, 1, 1, 1] },
  { id: "plain", name: "Plain View", seed: "plain-view", open: true, coord: [3, 1, 1, 1, 1, 1, 7, 7, 7] },
  { id: "trust", name: "Trust Fall", seed: "trust-fall", open: true, coord: [7, 1, 1, 1, 1, 1, 1, 1, 1] },
  // The Workshop (EE ~1395): a realm of its own, named only by the
  // 168 portal tune — it stands in REALMS so every enumeration that
  // iterates the realms (route checks, the realmgen record) meets a
  // defined realm, but it is NOT one of the eleven the realm map
  // offers (game3's PORTAL_ORDER never names it) and it carries
  // open: true like every realm here (the map's list, not this
  // flag, is the map's mechanism). Its coordinate repeats its code
  // (the Blade Guide precedent: a code's destination coordinate
  // repeats the code); its colors do NOT derive from it — see
  // workshopPalette, the ruled exception below.
  { id: "workshop", name: "The Workshop", seed: "the-workshop", open: true, coord: [168, 168, 168, 168, 168, 168, 168, 168, 168] },
  // The Blade Guide (F-GAME-52): a realm of its own, named only by
  // its tune (666) — it stands in REALMS so every enumeration that
  // iterates the realms meets a defined realm, but it is NOT one of
  // the eleven the realm map offers (game3's PORTAL_ORDER never
  // names it). Its coordinate repeats its code (the Workshop's own
  // precedent, above).
  { id: "blade-guide", name: "The Blade Guide", seed: "blade-guide", open: true, coord: [666, 666, 666, 666, 666, 666, 666, 666, 666] },
  // The Jenny Codex (F-GAME-52): a realm of its own, named only by
  // its tunes — the Call (867) and the Weave (539), the two tunes to
  // the same ground. NOT one of the eleven the realm map offers
  // (PORTAL_ORDER never names it). Its coordinate is the Codex
  // scroll's own, 8.6.7/5.3.9/7.3.6, read as the realm's
  // 9-component coordinate.
  { id: "jenny-codex", name: "The Jenny Codex", seed: "jenny-codex", open: true, coord: [8, 6, 7, 5, 3, 9, 7, 3, 6] },
];
export function realmById(id) {
  return REALMS.find((r) => r.id === id);
}
// Arrival truth (F-GAME-52 slice 1, EE 1617): the beat a realm
// crossing speaks on arrival is the destination's OWN — one beat
// per realm, named for it. Nova and Ashfall keep the beats they
// have always had (BEAT-cross-nova / BEAT-cross-ashfall fall out
// of the same rule); every other realm's beat is BEAT-cross-<id>,
// and its line (game3.js BEAT_LINES) names that realm first and
// promises nothing the realm doesn't keep.
export function arrivalBeatId(realmId) {
  return "BEAT-cross-" + realmId;
}
// The yaw that faces from one ground point toward another, in the
// game's own heading convention (forward = (-sin yaw, -cos yaw) —
// the convention riftEnd, viewportAimed, and the camera all read).
export function yawFacing(fromX, fromZ, toX, toZ) {
  return Math.atan2(-(toX - fromX), -(toZ - fromZ));
}
// The arrival announcement for a destination realm: the realm's
// own line, and — on a via-link arrival, where the return ring
// stands in the new realm at the far end of the link the fox just
// walked — the naming of that ring, which the crossing has just
// turned him to face (doCross, game3.js).
export function arrivalLineFor(line, viaLink) {
  return viaLink ? line + " The ring home stands before you." : line;
}
// A realm's subspace coordinate (a copy — callers may not rewrite
// the map), or null for an unknown id.
export function realmCoord(id) {
  const r = realmById(id);
  return r ? [...r.coord] : null;
}
// The coordinate difference B − A in the 9-component space: the
// jump a rift between the two realms actually spans.
export function subspaceDelta(idA, idB) {
  const a = realmCoord(idA), b = realmCoord(idB);
  return b.map((v, i) => v - a[i]);
}
// The subspace distance between two realms: the Euclidean length
// of their coordinate difference — the straight line through the
// lattice, the metric the space itself carries.
export function subspaceDistance(idA, idB) {
  return Math.hypot(...subspaceDelta(idA, idB));
}
// The geometry of a rift ring between two realms, as a pure
// function of their coordinate difference — no table: any pair's
// ring is computed from the pair's own coordinates. The ring's
// SIZE carries the distance (radius grows with the jump and
// saturates, so the farthest doors stay walkable: 1.00 for a
// within-realm hop, ~1.56 for Nova→Ashfall, ~2.03 for the widest
// jump the shape affords); its FACETS carry the difference's
// support (one step of smoothness per axis the jump crosses);
// tube and disc keep the proportions of the ring as built.
export function riftRingGeometry(idA, idB) {
  const delta = subspaceDelta(idA, idB);
  const distance = Math.hypot(...delta);
  const axes = delta.filter((v) => v !== 0).length;
  const radius = 1 + 1.3 * (distance / (distance + 24));
  return {
    delta, distance, axes, radius,
    tube: radius * (0.07 / 1.55),
    disc: radius * (1.46 / 1.55),
    segments: 24 + 3 * axes,
  };
}
// Where a crossing lands you in each open realm (block x, z).
export const ARRIVAL = {
  nova: { x: 8, z: 8 }, ashfall: { x: 8, z: 8 }, "ni-knight": { x: 8, z: 8 },
  logos: { x: 8, z: 8 }, elven: { x: 8, z: 8 }, orchid: { x: 8, z: 8 },
  halycon: { x: 8, z: 8 }, delta: { x: 8, z: 8 }, willow: { x: 8, z: 8 },
  plain: { x: 8, z: 8 }, trust: { x: 8, z: 8 }, workshop: { x: 8, z: 8 },
  "blade-guide": { x: 8, z: 8 }, "jenny-codex": { x: 8, z: 8 },
};

// The bridge tune: the one chord the guide teaches. In Nova Prime it
// crosses to Ashfall Haven; in Ashfall Haven it crosses home.
export const BRIDGE_CHORD = [1, 4, 9];

// Portal codes (EE 1338 — Will, verbatim: "portal codes infer from
// CYOA"; design note PORTAL-CODES-DESIGN.md, EE 1339). Keyed on the
// SORTED note set, the instrument's own grammar (chordTarget sorts,
// and playNote counts repeats — 6, 6, 6 registers like any tune):
//   666 {6,6,6} the Blade Guide — CYOA choose-your-own-adventure.phext
//       @ 666.666.666/666.666.666/666.666.666, "Aetheris: Blade Guide".
//   867 {6,7,8} the Call — the Jenny Codex @ 8.6.7/5.3.9/7.3.6: a
//       ritual call to awaken dormant systems; "Hello, World".
//   539 {3,5,9} the Weave — the same Jenny Codex scroll, its second
//       triplet: the spiral tapestry the call reveals (WEAK as a
//       distinct effect — a reading of the passage's second half).
//   314 {1,3,4} the Round Rift — @ 3.1.4/7.10.100/8.8.1 ("314: a
//       number with infinite echo trapped in finite digits. A sacred
//       loop with teeth"): a loop crossing, full circle.
// 168 {1,6,8} The Workshop — the two rulings of record: ABSENT per
// EE 1339 (UNGROUNDED: no CYOA passage grounds it, so it kept the
// ordinary hash pocket-hop); a DESTINATION per EE ~1395 — the tune
// teleports to The Workshop, a realm of its own (REALMS, above).
// Its routing differs from the pocket kinds below: chordTarget
// names the Workshop realm's Arrival, and the crossing runs
// through the rift machinery as a realm crossing.
export const PORTAL_CODES = [
  { code: 666, chord: [6, 6, 6], kind: "blade-guide" },
  { code: 867, chord: [6, 7, 8], kind: "call" },
  { code: 539, chord: [3, 5, 9], kind: "weave" },
  { code: 314, chord: [1, 3, 4], kind: "round" },
  { code: 168, chord: [1, 6, 8], kind: "workshop" },
];
export function portalCodeFor(chord) {
  const sorted = [...chord].sort((a, b) => a - b);
  return PORTAL_CODES.find((p) =>
    p.chord.length === sorted.length &&
    p.chord.every((n, i) => n === sorted[i])) || null;
}

// ---------- realm palettes (feedback #27) --------------------------------
// Will, 2026-11-22 23:09: "each level the user jumps to needs to
// feel different — a different color palette — only 10 of them."
// EE 995 feedback (Will, 2026-11-26): the ten are ROYGBIV-coded —
// each realm sits on its band of the rainbow (Trust Fall red through
// Orchid Flow violet; Plain View is white, all bands at once, its
// no-hue identity kept). The atlas hue rotation = band - 210 (the
// tiles' blue register); accents, fog and light sit on the band too.
// Exactly ten entries, one per ranch-named realm. Nova Prime is
// home — the starting realm — and keeps the palette-v4 identity
// (PALETTE-V4.md) as the built-in HOME_PALETTE below; paletteFor()
// resolves any realm id to its palette, home included. The view
// applies a palette whole on realm entry: void + fog (the sky a
// player sees — the engine has no gradient skybox), hemisphere and
// sun light, the atlas hue/sat re-skin of every block tile, a
// material tint, and two accents (the primary also colors a rift
// ring that leads there). Departures are hue changes, never mere
// brightness steps; every realm stays OLED-dark so the HUD keeps
// its contrast. Superseded by wg7 (F-GAME-7): colors now derive from the rift coordinate \— see derivedPaletteFor below and WORLDGEO-DESIGN-EE1311 \§2.
// wg7 (F-GAME-7, WORLDGEO-DESIGN-EE1311 \§2): NON-COLOR constants only.
// The color fields of the old chosen tables are DELETED \— every color
// is derived from the realm's rift coordinate by derivedPaletteFor()
// below. These records carry only the visibility/lighting magnitudes
// (fogNear, fogFar, hemiI, sunI), which are not color and stay
// per-realm constants from the demo71 palette records.
export const HOME_PALETTE = {
  fogNear: 34, fogFar: 110, hemiI: 0.95, sunI: 1.6,
};
export const REALM_PALETTES = {
  ashfall: { fogNear: 26, fogFar: 88, hemiI: 0.7, sunI: 1.25 },
  "ni-knight": { fogNear: 30, fogFar: 100, hemiI: 0.8, sunI: 1.35 },
  logos: { fogNear: 32, fogFar: 105, hemiI: 0.85, sunI: 1.55 },
  elven: { fogNear: 30, fogFar: 100, hemiI: 0.8, sunI: 1.3 },
  orchid: { fogNear: 30, fogFar: 98, hemiI: 0.8, sunI: 1.35 },
  halycon: { fogNear: 36, fogFar: 120, hemiI: 1.1, sunI: 1.7 },
  delta: { fogNear: 30, fogFar: 102, hemiI: 0.85, sunI: 1.4 },
  willow: { fogNear: 30, fogFar: 100, hemiI: 0.85, sunI: 1.45 },
  plain: { fogNear: 32, fogFar: 108, hemiI: 0.95, sunI: 1.7 },
  trust: { fogNear: 28, fogFar: 92, hemiI: 0.75, sunI: 1.3 },
};
// The coordinate -> color rule (design \§2.1, exact): read
// c = realmCoord(id) as triplets T1=(c0,c1,c2), T2=(c3,c4,c5),
// T3=(c6,c7,c8). k(v) = ((v-1) mod 15 + 1) x 17 for v >= 1, k(0) = 0;
// K(triplet) is the (R,G,B) byte triple of k() over the triplet.
// accent=K(T1) raw; accent2=K(T2) raw; hemiSky=mix(K(T3),white,0.45);
// sun=mix(K(T3),white,0.68); fog=dark(K(T1),0.16) (per-channel floor);
// hemiGround=dark(K(T2),0.14); tint=mix(K(T1),white,0.72); atlas hue =
// HSL hue of accent in degrees (0 if grey); atlas sat = 1.0 if accent
// is grey, else clamp(HSL sat of accent, 0.85, 1.10); void stays
// 0x000000. Nova derives neutral grey \— NO home exception; the rule
// is pure. Unknown realm -> derive from Nova's coordinate.
function coordKeyByte(v) {
  return v >= 1 ? (((v - 1) % 15) + 1) * 17 : 0;
}
function coordTripletHex(trip) {
  return ((coordKeyByte(trip[0]) << 16) | (coordKeyByte(trip[1]) << 8)
    | coordKeyByte(trip[2])) >>> 0;
}
function darkHex(hex, f) {
  return ((Math.floor(((hex >> 16) & 255) * f) << 16)
    | (Math.floor(((hex >> 8) & 255) * f) << 8)
    | Math.floor((hex & 255) * f)) >>> 0;
}
function hslHueSat(hex) {
  const r = ((hex >> 16) & 255) / 255, gg = ((hex >> 8) & 255) / 255, b = (hex & 255) / 255;
  const mx = Math.max(r, gg, b), mn = Math.min(r, gg, b), d = mx - mn;
  if (d === 0) return { hue: 0, sat: 0, grey: true };
  const l = (mx + mn) / 2;
  const sat = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn);
  let hue;
  if (mx === r) hue = ((gg - b) / d + (gg < b ? 6 : 0)) * 60;
  else if (mx === gg) hue = ((b - r) / d + 2) * 60;
  else hue = ((r - gg) / d + 4) * 60;
  return { hue, sat, grey: false };
}
export function derivedPaletteFor(realmId) {
  const c = realmCoord(realmId) || realmCoord("nova");
  const nc = REALM_PALETTES[realmId] || HOME_PALETTE;
  const k1 = coordTripletHex([c[0], c[1], c[2]]);
  const k2 = coordTripletHex([c[3], c[4], c[5]]);
  const k3 = coordTripletHex([c[6], c[7], c[8]]);
  const hs = hslHueSat(k1);
  return {
    void: 0x000000,
    fog: darkHex(k1, 0.16), fogNear: nc.fogNear, fogFar: nc.fogFar,
    hemiSky: mixHex(k3, 0xffffff, 0.45), hemiGround: darkHex(k2, 0.14),
    hemiI: nc.hemiI,
    sun: mixHex(k3, 0xffffff, 0.68), sunI: nc.sunI,
    accent: k1, accent2: k2,
    hue: hs.grey ? 0 : hs.hue,
    sat: hs.grey ? 1.0 : Math.max(0.85, Math.min(1.10, hs.sat)),
    tint: mixHex(k1, 0xffffff, 0.72),
  };
}
export function paletteFor(realmId) {
  return derivedPaletteFor(realmId);
}

// ---------- the scent-colour vocabulary (EE 2460, Q1) ----------
// Presence rectification Q1: a thing's scent is the colour it gives
// off before you are close enough to see it plainly. The table is
// the cast eye-colour table adopted wholesale (game3.js buildMonster
// eye-material table): a kind's scent-colour IS its eye-flare colour,
// surfaced as scent at approach range by the view. No new hex is
// invented here. S1 cold held breath = flicker 0xe8ffff; S2 dry
// spring-metal and torn paper = bouncer 0xffa726 over stripe amber
// 0xd9822b; S5 ember = husk 0xff5a00; S6 living green = moss
// 0x7fae5a. S3 struck air is the hit loop's heat orange, named by
// STRUCK_AIR_SCENT. S4 galaxies rides atmosphereFor().galaxyTint
// unchanged via scentGalaxyTintFor. A realm's ambient scent tint is
// its palette accent via scentTintFor. Pure module: no randomness,
// no clock, no view access — values only, derived from the tables
// above it. Unknown kind resolves null, never a throw.
// EE 2462 (10-present programme): surface (the Honeybear) and
// smallone (the Small One) resolve the eye table's default flare
// 0xff7a00 — the colour their builds' shared eye path gives them —
// so the whole cast now resolves a scent colour.
export const SCENT_COLORS = {
  husk: 0xff5a00, bracehold: 0xffd27a, undercut: 0xd8e2c8, stratum: 0xc8d4e0,
  thicket: 0xa8c686, withe: 0xcaf28d, bloom: 0xf0b8d8, pale: 0xd8d8c8,
  pillar: 0xc7b06f, mesa: 0xd9a441, bouncer: 0xffa726, moss: 0x7fae5a,
  reach: 0xe0d0a0, flicker: 0xe8ffff, guardian: 0xd07000,
  surface: 0xff5fa0, smallone: 0xb8a0ff,
  wisp: 0xbfe8ff, // EE 2869 (M3, GROK-1B): the wisp ADDED, its own eye hex, S-COLD
};
// EE 2869 (M3, GROK-1B rulings): five hexes REPLACED because they
// collided inside the old per-kind table — guardian #ff9500 -> #d07000
// (collided with the bouncer), pillar #f0c860 -> #c7b06f (bracehold /
// mesa), withe #b8c8a0 -> #caf28d (thicket / undercut), surface (the
// Honeybear) #ff7a00 -> #ff5fa0 and smallone #ff7a00 -> #b8a0ff (they
// shared one hex). In this code the Captain IS the guardian kind and the
// Prince IS the mesa kind: the kind table is followed (guardian
// replaced, mesa KEPT); no class is invented for either's body.
export const SCENT_SECONDARY = { bouncer: 0xd9822b };
export const STRUCK_AIR_SCENT = 0xff2418;
export function scentColorFor(kind) {
  return Object.prototype.hasOwnProperty.call(SCENT_COLORS, kind) ? SCENT_COLORS[kind] : null;
}
export function scentSecondaryFor(kind) {
  return Object.prototype.hasOwnProperty.call(SCENT_SECONDARY, kind) ? SCENT_SECONDARY[kind] : null;
}
export function scentTintFor(realmId) {
  return paletteFor(realmId).accent;
}
export function scentGalaxyTintFor(realmId) {
  return atmosphereFor(paletteFor(realmId)).galaxyTint;
}

// ---------- M3 (EE 2869): the scent -> colour atlas, class system ----------
// GROK-1B (vocabulary of record): CLASS sets the hue, distance and tier
// set the strength, danger is a state and never a resting colour. Ten
// resting classes (anchor hex, hue band, pad degree) plus S-DANGER as a
// state overlay with no pad. A kind's own hex stays its resting halo
// (SCENT_COLORS above — KEPT except the five replaced); the class
// anchor is what pads, block tints and surface tints speak. Scent rides
// emissive, halo and UI accent only — never fog, sky, terrain or light.
// Pure: no randomness, no clock, no view access. Everything not marked
// KEPT in GROK-1B is DERIVED there and stays DERIVED here.
export const SCENT_CLASSES = {
  "S-EMBER":   { hex: 0xff5a00, hue: [21, 21],   degree: 0, pad: 0 },
  "S-EARTH":   { hex: 0xa18264, hue: [30, 30],   degree: 1, pad: 1 },
  "S-METAL":   { hex: 0xffa726, hue: [33, 36],   degree: 2, pad: 2 },
  "S-STONE":   { hex: 0xd9a441, hue: [39, 45],   degree: 3, pad: 3 },
  "S-ROT":     { hex: 0xd8d8c8, hue: [60, 60],   degree: 4, pad: 4 },
  "S-GROWTH":  { hex: 0x7fae5a, hue: [83, 94],   degree: 5, pad: 5 },
  "S-COLD":    { hex: 0xc8d4e0, hue: [180, 210], degree: 6, pad: 6 },
  "S-WATER":   { hex: 0x6888e8, hue: [225, 225], degree: 7, pad: 7 }, // WATER's class (EE 3044): the sea and Delta's river are its source — the slot kept as ruled
  "S-GLIMMER": { hex: 0xb8a0ff, hue: [255, 255], degree: 8, pad: 8 },
  "S-SWEET":   { hex: 0xf0b8d8, hue: [326, 336], degree: 9, pad: 9 },
  "S-DANGER":  { hex: 0xff2418, hue: [3, 3], state: true, pad: null }, // state overlay only: hue + pulse, no pad
};
export const SCENT_KIND_CLASS = {
  husk: "S-EMBER",
  bouncer: "S-METAL", guardian: "S-METAL",
  mesa: "S-STONE", bracehold: "S-STONE", reach: "S-STONE", pillar: "S-STONE",
  pale: "S-ROT",
  moss: "S-GROWTH", thicket: "S-GROWTH", undercut: "S-GROWTH", withe: "S-GROWTH",
  flicker: "S-COLD", stratum: "S-COLD", wisp: "S-COLD",
  smallone: "S-GLIMMER",
  bloom: "S-SWEET", surface: "S-SWEET",
};
// The block rows reuse the Q2 impact map block for block (game3.js
// IMPACT_BLOCK_MATERIAL), so touch and smell agree on what a block is.
export const SCENT_BLOCK_CLASS = {
  STONE: "S-STONE", BRICK: "S-STONE", BASALT: "S-STONE", DEEPSTONE: "S-STONE", BEDROCK: "S-STONE",
  SHALE: "S-STONE", REDROCK: "S-STONE", SCAR: "S-STONE", VAULT: "S-STONE",
  DIRT: "S-EARTH", SANDSTONE: "S-EARTH", ASH: "S-EARTH",
  GRASS: "S-GROWTH", MOSS: "S-GROWTH", LEAF: "S-GROWTH", WOOD: "S-GROWTH",
  GLASS: "S-COLD", CRYSTAL: "S-GLIMMER", EMBER: "S-EMBER",
  WATER: "S-WATER", // WATER (EE 3044): a named material, not a voxel id — the sea and the river
};
// Non-monster surfaces the vocabulary names: rift, its frame and the
// bore are "small bright magic" (S-GLIMMER); a collectible is the same
// line (DERIVED, row 12); coin/credit are the metal purse (S-METAL).
export const SCENT_SURFACE_CLASS = {
  rift: "S-GLIMMER", frame: "S-GLIMMER", bore: "S-GLIMMER", collectible: "S-GLIMMER",
  coin: "S-METAL", credit: "S-METAL",
};
function hasOwn(o, k) { return Object.prototype.hasOwnProperty.call(o, k); }
export function scentClassFor(kind) {
  return typeof kind === "string" && hasOwn(SCENT_KIND_CLASS, kind) ? SCENT_KIND_CLASS[kind] : null;
}
export function scentClassForBlock(name) {
  return typeof name === "string" && hasOwn(SCENT_BLOCK_CLASS, name) ? SCENT_BLOCK_CLASS[name] : null;
}
export function scentSurfaceClass(surface) {
  return typeof surface === "string" && hasOwn(SCENT_SURFACE_CLASS, surface) ? SCENT_SURFACE_CLASS[surface] : null;
}
// The distance law (replaces "tier k only, no ramp"): k = tier x ramp;
// ramp = 0 at >= 48 blocks (FAMILIAR_RANGE_CELLS 24 x 2), linear up to
// 1.0 at 16 blocks, held to 6 blocks, then eased down to 0.5 at the
// fox's feet (smoothstep). The tier values and the 0.85 cap are KEPT.
export const SCENT_RAMP_FAR = 48, SCENT_RAMP_FULL = 16, SCENT_RAMP_HOLD = 6, SCENT_RAMP_NEAR_MIN = 0.5, SCENT_HALO_CAP = 0.85;
export function scentRamp(distBlocks) {
  const d = Math.max(0, Number(distBlocks) || 0);
  if (d >= SCENT_RAMP_FAR) return 0;
  if (d >= SCENT_RAMP_FULL) return (SCENT_RAMP_FAR - d) / (SCENT_RAMP_FAR - SCENT_RAMP_FULL);
  if (d >= SCENT_RAMP_HOLD) return 1;
  const t = d / SCENT_RAMP_HOLD;
  return SCENT_RAMP_NEAR_MIN + (1 - SCENT_RAMP_NEAR_MIN) * t * t * (3 - 2 * t);
}
export function scentHaloK(tier, distBlocks) {
  return Math.min(SCENT_HALO_CAP, (Number(tier) || 0) * scentRamp(distBlocks));
}
// Danger is a STATE: aggro or a landed hit lerps the halo toward
// STRUCK_AIR_SCENT (#ff2418) on the existing heat path, with a 2 Hz
// pulse (DERIVED in 1b) so Trust Fall's red band cannot hide it. When
// the grudge cools the resting hex returns.
export const SCENT_DANGER_HZ = 2;
export function scentDangerPulse(nowMs) {
  return 0.5 + 0.5 * Math.sin(2 * Math.PI * SCENT_DANGER_HZ * ((Number(nowMs) || 0) / 1000));
}
export function scentHaloTarget(kind, danger) {
  return danger ? STRUCK_AIR_SCENT : scentColorFor(kind);
}
// Per-class reveal pad: the class's degree on the realm WHISTLE table,
// extended through two octaves (0,2,4,7,9,12,14,16,19,21 semitones),
// from WHISTLE_BASE_HZ/4 = 196 Hz. S-DANGER has no pad.
export function scentPadHz(classId) {
  const c = typeof classId === "string" && hasOwn(SCENT_CLASSES, classId) ? SCENT_CLASSES[classId] : null;
  if (!c || c.pad === null || c.pad === undefined) return null;
  const n = WHISTLE_SEMITONES.length;
  const semi = WHISTLE_SEMITONES[c.pad % n] + 12 * Math.floor(c.pad / n);
  return (WHISTLE_BASE_HZ / 4) * Math.pow(2, semi / 12);
}
// One pad per CLASS per session (replaces one per kind). `played` is the
// caller's session Set. The flicker exemption is KEPT (his whistle is his
// cue) and does not consume the S-COLD slot. Returns the pad's Hz, or
// null when no pad plays.
export function scentPadGate(kind, played) {
  if (kind === "flicker") return null;
  const cls = scentClassFor(kind);
  if (!cls || !played || played.has(cls)) return null;
  const hz = scentPadHz(cls);
  if (hz === null) return null;
  played.add(cls);
  return hz;
}
// The Starstuff muffin's glow stays the realm accent2 (KEPT); its first
// pickup plays the S-SWEET pad, once per session.
export function scentPickupPadGate(itemKind, fired) {
  if (itemKind !== "muffin" || !fired || fired.has("muffin")) return null;
  fired.add("muffin");
  return scentPadHz("S-SWEET");
}
// UI-accent rule: a class hex may tint a border, underline, dot or glow
// at <= 0.35 alpha, never a panel fill. #ff2418 is reserved for danger
// and damage UI.
export const SCENT_UI_ALPHA_MAX = 0.35;
export function scentUiAccent(classId, alpha = SCENT_UI_ALPHA_MAX) {
  const c = typeof classId === "string" && hasOwn(SCENT_CLASSES, classId) ? SCENT_CLASSES[classId] : null;
  if (!c) return null;
  const a = Math.max(0, Math.min(c.state ? 1 : SCENT_UI_ALPHA_MAX, Number(alpha) || 0));
  return `rgba(${(c.hex >> 16) & 255}, ${(c.hex >> 8) & 255}, ${c.hex & 255}, ${+a.toFixed(3)})`;
}
// A surface's own colour wearing its class tint: a lerp toward the class
// anchor at most SCENT_UI_ALPHA_MAX (amount 0..1 scales to that cap).
export function scentSurfaceTint(baseHex, classId, amount = 1) {
  const c = typeof classId === "string" && hasOwn(SCENT_CLASSES, classId) ? SCENT_CLASSES[classId] : null;
  if (!c || c.state) return baseHex;
  return mixHex(baseHex, c.hex, Math.max(0, Math.min(1, Number(amount) || 0)) * SCENT_UI_ALPHA_MAX);
}

// ---------- atmosphere: the sun (EE 1649, F-GAME-110) ----------
// The palette already derives each realm's colors from its rift
// coordinate; the sun itself never moved — initThree lit every
// realm from one fixed direction. sunDirFor derives the light's
// direction from the same coordinate: azimuth from the whole
// 9-component mix, elevation in a 26..62 degree day band. Pure,
// pinned per realm; applied by applyRealmPalette (game3.js).
// EE 2086 (EXE+1 R2 Graphics #1, F-GAME-7/F-GAME-65): the derived
// azimuths collided on the realm map (nova 265 = ashfall 265,
// halycon 267, willow 342 vs trust 343), so the light could not name
// the realm. The 11 map realms carry pinned target angles here —
// nova stays the played-probed anchor (265/26, EE 1652) and only the
// colliding realms moved; the bar is >=17 deg pairwise azimuth
// separation, or >=12 deg elevation difference where azimuth is
// close. Off-map realms (workshop, blade-guide, jenny-codex,
// unknown) keep the derived values below.
export const SUN_TARGET = {
  nova: [265, 26], ashfall: [205, 58], "ni-knight": [312, 38],
  logos: [359, 55], elven: [110, 57], orchid: [165, 56],
  halycon: [20, 26], delta: [235, 33], willow: [342, 57],
  plain: [140, 37], trust: [75, 31],
};
const SUN_AZ_W = [13, 29, 47, 71, 97, 127, 163, 199, 239];
const SUN_EL_W = [7, 11, 17, 23, 31, 41, 53, 67, 83];
export function sunDirFor(realmId) {
  const c = realmCoord(realmId) || realmCoord("nova");
  let azs = 0, els = 0;
  for (let i = 0; i < 9; i++) { azs += c[i] * SUN_AZ_W[i]; els += c[i] * SUN_EL_W[i]; }
  const tgt = SUN_TARGET[realmId];
  const azimuthDeg = tgt ? tgt[0] : azs % 360;
  const elevationDeg = tgt ? tgt[1] : 26 + (els % 37);
  const azr = azimuthDeg * Math.PI / 180, elr = elevationDeg * Math.PI / 180;
  const R = 95;
  const r2 = (v) => Math.round(v * 100) / 100;
  return { azimuthDeg, elevationDeg,
    position: [r2(R * Math.cos(elr) * Math.cos(azr)),
               r2(R * Math.sin(elr)),
               r2(R * Math.cos(elr) * Math.sin(azr))] };
}
// The day grade: a low sun is longer, dimmer light; a high sun is
// fuller. One multiply at palette-apply time. EE 2086 (Graphics #1)
// widened the grade from 0.88 + 0.24x (realised 0.88-1.093, too
// narrow to read) to 0.78 + 0.44x over the same elevation band —
// F-GAME-110's grade leg moved under this item, recorded here.
export function sunGradeFor(realmId) {
  const el = sunDirFor(realmId).elevationDeg;
  return Math.round((0.78 + 0.44 * ((el - 26) / 36)) * 1000) / 1000;
}

// ---------- the light record (EE 2086, Graphics #1) ----------
// derivedPaletteFor stays byte-identical (F-GAME-7 PASS, F-GAME-110
// leg 3): the palette is not re-derived. What changes is the LIGHT
// applied from it. lightFor returns the applied light state per
// realm: the sun colour now carries the realm (T1 mixed into T3,
// washed less), the hemisphere ground bounce and the fog colour
// derive from T1 at readable depths instead of near-black, and the
// sun stands at the de-collided target angle with the widened day
// grade folded into the effective intensity. Pure; the Workshop
// never resolves through here (workshopPalette, the ruled
// exception, is applied via viewLight in game3.js).
export function lightFor(realmId) {
  const pal = derivedPaletteFor(realmId);
  const c = realmCoord(realmId) || realmCoord("nova");
  const k1 = coordTripletHex([c[0], c[1], c[2]]);
  const k3 = coordTripletHex([c[6], c[7], c[8]]);
  const sd = sunDirFor(realmId);
  return {
    sunColor: mixHex(mixHex(k1, k3, 0.25), 0xffffff, 0.45),
    sunPosition: sd.position,
    azimuthDeg: sd.azimuthDeg, elevationDeg: sd.elevationDeg,
    sunI: pal.sunI * sunGradeFor(realmId),
    hemiSky: pal.hemiSky, hemiGround: darkHex(k1, 0.30),
    fogColor: darkHex(k1, 0.28), fogNear: pal.fogNear, fogFar: pal.fogFar,
  };
}

// ---------- L6 (EE 2972): The Breathing Day ----------
// The day/night phase is a PURE function of the Exocortical Epoch
// clock and of nothing else: EE = floor((unix - 1795327200)/420)+1,
// c = EE mod 4. Within one EE the phase is constant; at the EE
// rollover it steps. Every player at the same EE sees the same sky.
// All factors MULTIPLY the realm's pinned light record, never replace
// it: lightFor (above) is NOT edited — phasedLightFor wraps it.
// L6-WORLD-BEGIN
export const EE_EPOCH_UNIX = NF_TUNING.EE_EPOCH_UNIX; // EXTRACT-3: tuning.json (RECORD) — 2026-11-22 00:00 CST — the same epoch the ship stamp counts from
export const EE_SECONDS = NF_TUNING.EE_SECONDS; // EXTRACT-3: tuning.json (RECORD)
// Pure on its argument: the caller passes the clock reading (ms);
// the default reads the wall clock once. No module state is written.
// (Named epochEE, not currentEE: identity.js already owns `currentEE(nowMs)` — clamped to >= 1 — in the one flat assembled scope, and a second declaration is load-fatal. Same formula.)
export function epochEE(nowMs = Date.now()) {
  return Math.floor((nowMs / 1000 - EE_EPOCH_UNIX) / EE_SECONDS) + 1;
}
// c -> the phase record. sunFactor multiplies the record's sun
// intensity AND scales its elevation (a low sun is dim: dawn and dusk
// share a height and differ in colour). skyMix: dawn is halfway
// between the night grade and the record; dusk is halfway between the
// record and the realm's dusk variant (the palette key says which).
const L6_PHASES = [
  { c: 0, sunFactor: 0.2, azimuthOffset: -5, skyMix: 0.5, nightFactor: 0, moonFactor: 0,    lampFactor: 1,   glowFactor: 1 },   // dawn
  { c: 1, sunFactor: 1.0, azimuthOffset: 5,  skyMix: 1.0, nightFactor: 0, moonFactor: 0,    lampFactor: 1,   glowFactor: 1 },   // day
  { c: 2, sunFactor: 0.2, azimuthOffset: 5,  skyMix: 0.5, nightFactor: 0, moonFactor: 0,    lampFactor: 1,   glowFactor: 1 },   // dusk
  { c: 3, sunFactor: 0,   azimuthOffset: 0,  skyMix: 0,   nightFactor: 1, moonFactor: 0.18, lampFactor: 1.6, glowFactor: 1.5 }, // night
];
export const L6_PALETTE_KEYS = ["dawn", "record", "dusk", "night"];
export const L6_MOON_FACTOR = NF_TUNING.L6_MOON_FACTOR; // tuning.json — the moon's intensity, as a fraction of the record's sun intensity
export const L6_NIGHT_FOG_SCALE = NF_TUNING.L6_NIGHT_FOG_SCALE; // tuning.json — phased fog distances at night = record x 0.8
export const L6_NIGHT_DARKEN = NF_TUNING.L6_NIGHT_DARKEN; // tuning.json — the night grade: the record's own colours, darkened (no new colour enters the game)
export const L6_DUSK_FOG = 0x1f212f; // the place-dusk's fog (the Hall's violet night, game3.js HALL_FOG) — an existing colour
export const L6_DUSK_TEAL = 0x466c63; // the place-dusk's sky-light (the soul-print's teal, game3.js HALL_TEAL) — an existing colour
export const L6_DUSK_FOG_MIX = NF_TUNING.L6_DUSK_FOG_MIX; // tuning.json — DERIVED: how far the record's fog goes toward the place-dusk
export const L6_DUSK_SKY_MIX = NF_TUNING.L6_DUSK_SKY_MIX; // tuning.json — the Hall's own hemi mix (hallAir*0.5 at full), reused
export function lightPhaseFor(ee) {
  const e = Math.floor(Number(ee));
  const c = Number.isFinite(e) ? ((e % NF_TUNING.L6_PHASE_CYCLE) + NF_TUNING.L6_PHASE_CYCLE) % NF_TUNING.L6_PHASE_CYCLE : 1; // EXTRACT-3: the period, tuning.json L6_PHASE_CYCLE (RECORD)
  const p = L6_PHASES[c];
  return { c: p.c, sunFactor: p.sunFactor, azimuthOffset: p.azimuthOffset, skyMix: p.skyMix,
    nightFactor: p.nightFactor, moonFactor: p.moonFactor, lampFactor: p.lampFactor, glowFactor: p.glowFactor };
}
// The phased variant of sunDirFor: the phase's elevation scale and
// azimuth offset applied to the record's own direction. At scale 1 and
// offset 0 it returns exactly what sunDirFor returns.
export function sunDirPhasedFor(realmId, elevationScale = 1, azimuthOffsetDeg = 0) {
  const b = sunDirFor(realmId);
  const azimuthDeg = b.azimuthDeg + azimuthOffsetDeg;
  const elevationDeg = b.elevationDeg * elevationScale;
  const azr = azimuthDeg * Math.PI / 180, elr = elevationDeg * Math.PI / 180;
  const R = 95;
  const r2 = (v) => Math.round(v * 100) / 100;
  return { azimuthDeg, elevationDeg,
    position: [r2(R * Math.cos(elr) * Math.cos(azr)),
               r2(R * Math.sin(elr)),
               r2(R * Math.cos(elr) * Math.sin(azr))] };
}
// The realm's dusk variant: the record's own fog and sky-light carried
// toward the place-dusk colours. Pure, derived, no new colour.
export function duskVariantFor(realmId) {
  const rec = lightFor(realmId);
  return {
    fogColor: mixHex(rec.fogColor, L6_DUSK_FOG, L6_DUSK_FOG_MIX),
    hemiSky: mixHex(rec.hemiSky, L6_DUSK_TEAL, L6_DUSK_SKY_MIX),
    hemiGround: mixHex(rec.hemiGround, L6_DUSK_FOG, L6_DUSK_FOG_MIX),
  };
}
// The phased record: lightFor's record with the phase applied. Same
// field names as lightFor (so the applied-light seam reads it as it
// reads the record) plus the phase's own fields. Pure.
export function phasedLightFor(realmId, ee) {
  const rec = lightFor(realmId);
  const ph = lightPhaseFor(ee);
  const night = (hex) => darkHex(hex, L6_NIGHT_DARKEN);
  let palette, hemiSky, hemiGround, fogColor;
  if (ph.c === 1) {
    palette = "record"; hemiSky = rec.hemiSky; hemiGround = rec.hemiGround; fogColor = rec.fogColor;
  } else if (ph.c === 0) {
    palette = "dawn";
    hemiSky = mixHex(night(rec.hemiSky), rec.hemiSky, ph.skyMix);
    hemiGround = mixHex(night(rec.hemiGround), rec.hemiGround, ph.skyMix);
    fogColor = mixHex(night(rec.fogColor), rec.fogColor, ph.skyMix);
  } else if (ph.c === 2) {
    palette = "dusk";
    const d = duskVariantFor(realmId);
    hemiSky = d.hemiSky; hemiGround = d.hemiGround; fogColor = d.fogColor;
  } else {
    palette = "night"; hemiSky = night(rec.hemiSky); hemiGround = night(rec.hemiGround); fogColor = night(rec.fogColor);
  }
  const moonPosition = [0 - rec.sunPosition[0], 0 - rec.sunPosition[1], 0 - rec.sunPosition[2]]; // the antipode of the record's sun
  const moonI = rec.sunI * ph.moonFactor; // 0.18 x the record's sun intensity at night (moonFactor is L6_MOON_FACTOR there), 0 otherwise
  const sd = ph.c === 3 ? null : sunDirPhasedFor(realmId, ph.sunFactor, ph.azimuthOffset);
  const sunPosition = ph.c === 3 ? moonPosition : sd.position;
  const azimuthDeg = ph.c === 3 ? (rec.azimuthDeg + 180) % 360 : sd.azimuthDeg;
  const elevationDeg = ph.c === 3 ? -rec.elevationDeg : sd.elevationDeg;
  return {
    phase: ph.c, palette, sunFactor: ph.sunFactor, skyMix: ph.skyMix, nightFactor: ph.nightFactor,
    moonFactor: ph.moonFactor, lampFactor: ph.lampFactor, glowFactor: ph.glowFactor,
    sunColor: rec.sunColor, sunPosition, azimuthDeg, elevationDeg,
    sunI: rec.sunI * ph.sunFactor,
    moonI, moonPosition, moonColor: mixHex(rec.sunColor, rec.hemiSky, 0.5),
    hemiSky, hemiGround, fogColor,
    fogNear: ph.c === 3 ? rec.fogNear * L6_NIGHT_FOG_SCALE : rec.fogNear,
    fogFar: ph.c === 3 ? rec.fogFar * L6_NIGHT_FOG_SCALE : rec.fogFar,
  };
}
// The applied-light shape for the seam: at night the one directional
// light carries the MOON (direction the antipode, 0.18 x intensity, the
// moon's colour); by day it carries the phased sun. One light, no new
// light source.
export function phasedAppliedLight(realmId, ee) {
  const p = phasedLightFor(realmId, ee);
  return { ...p,
    sunColor: p.nightFactor ? p.moonColor : p.sunColor,
    sunI: p.nightFactor ? p.moonI : p.sunI };
}
// The sky's palette re-graded by the phase: the dome reads fog, sky-light
// and void, so the phased fog and sky-light replace the record's and the
// void follows the same grade (night: darkened; dawn: halfway; dusk:
// toward the place-dusk). A light with no phase (the Workshop's ruled
// exception) returns exactly the pre-L6 palette.
export function phasedSkyPalette(pal, light) {
  if (!light || !light.palette) return { ...pal, fog: light.fogColor };
  let v = pal.void;
  if (light.palette === "night") v = darkHex(v, L6_NIGHT_DARKEN);
  else if (light.palette === "dawn") v = mixHex(darkHex(v, L6_NIGHT_DARKEN), v, light.skyMix);
  else if (light.palette === "dusk") v = mixHex(v, L6_DUSK_FOG, L6_DUSK_FOG_MIX * 0.5);
  return { ...pal, void: v, fog: light.fogColor, hemiSky: light.hemiSky };
}
// L6-WORLD-END

// ---------- DARK-BASE (EE 3051): a light floor under base geometry ----------
// Will (EE 3046, played in Halycon Vector at the dark phases, verbatim):
// "base geometry too dark". The floor lifts the LIT part of base geometry
// (the mesher's opaque + living buckets) to at least R_c x that face's own
// day light, where the day light is the realm's c=1 record evaluated for
// the face normal with three r160's Lambert irradiance (physical lights,
// no legacy PI). Sky, fog, moon, sun, hemi, lamp, glow, glass and entities
// are not touched: the floor reads the graded light, it never writes it.
// R_c (DERIVED, DESIGN-DARK-BASE-ee3051.md): geometry floors one step
// (0.1 perceptual) above its sky's own grade — night sky 0.3 -> 0.4,
// dusk sky mix 0.5 -> 0.6 — taken to linear by the 2.2 power. Day and
// dawn carry no floor (0), and neither does the Workshop (L6's ruled
// exception). Pure: no DOM, no THREE, no clock.
// DARKBASE-BEGIN
export const DARK_BASE_PERCEPTUAL = [0, 0, 0.6, 0.4]; // by L6 phase c: dawn, day, dusk, night
export const DARK_BASE_RATIO = DARK_BASE_PERCEPTUAL.map((p) => (p > 0 ? Math.pow(p, 2.2) : 0));
export const DARK_BASE_DAY_EE = NF_TUNING.DARK_BASE_DAY_EE; // tuning.json — any EE with c == 1 names the day record (EE 1 mod 4 == 1)
const DARK_BASE_Y = [0.2126, 0.7152, 0.0722]; // Rec. 709 luminance, the shader's own weights
export function darkBaseFor(realmId, ee) {
  const c = lightPhaseFor(ee).c;
  const ratio = realmId === "workshop" ? 0 : DARK_BASE_RATIO[c];
  const d = phasedAppliedLight(realmId, DARK_BASE_DAY_EE);
  const sp = d.sunPosition, sl = Math.hypot(sp[0], sp[1], sp[2]) || 1;
  return { c, ratio, day: { hemiSky: d.hemiSky, hemiGround: d.hemiGround, hemiI: paletteFor(realmId).hemiI,
    sunColor: d.sunColor, sunI: d.sunI, sunDir: [sp[0] / sl, sp[1] / sl, sp[2] / sl] } };
}
// The day irradiance factor for a face normal n (unit, world space), with
// the colours already in linear RGB (the caller converts, as THREE.Color
// does under r160's ColorManagement): ((mix(ground, sky, 0.5 n.y + 0.5) x
// hemiI + sun x sunI x max(n.d, 0)) / PI) x brightness. Mirrors the GLSL.
export function darkBaseDayIrradiance(skyLin, groundLin, sunLin, sunDir, hemiI, sunI, n, brightness = 1) {
  const w = 0.5 * n[1] + 0.5;
  const dot = Math.max(0, n[0] * sunDir[0] + n[1] * sunDir[1] + n[2] * sunDir[2]);
  return [0, 1, 2].map((i) => ((groundLin[i] * (1 - w) + skyLin[i] * w) * hemiI * brightness + sunLin[i] * sunI * brightness * dot) / Math.PI);
}
// The floor itself — the JS transliteration of the GLSL in game3.js
// (DARKBASE block; the pins hold the two together): lit and albedo are
// linear RGB, dayIrr the factor above. Returns lit itself (the same
// array, untouched) whenever the floor does not bind — so ratio 0 is the
// identity, bit for bit.
export function darkBaseFloor(lit, albedo, dayIrr, ratio) {
  const Y = (v) => DARK_BASE_Y[0] * v[0] + DARK_BASE_Y[1] * v[1] + DARK_BASE_Y[2] * v[2];
  const target = [albedo[0] * dayIrr[0] * ratio, albedo[1] * dayIrr[1] * ratio, albedo[2] * dayIrr[2] * ratio];
  const yl = Y(lit), yt = Y(target);
  if (!(yl < yt)) return lit;
  if (yl > 1e-6) { const k = yt / yl; return [lit[0] * k, lit[1] * k, lit[2] * k]; }
  return target;
}
// DARKBASE-END

// ---------- atmosphere: water (EE 1649, F-GAME-111) ----------
// Delta Wood's river was a carved dry channel with a sandstone
// bed — no water surface existed anywhere in the game. The
// smallest real water: where the river runs deep enough, a
// surface sits one block below the uncarved bank (the carve is
// round(3*depth)), above the bed. Pure and pinned; game3.js
// meshes it per chunk and animates it at transform level only.
export const WATER_MIN_DEPTH = 0.45;
export const WATER_FOAM_DEPTH = 0.65;
export function waterSurfaceY(realmId, x, z) {
  if (isSeaRealm(realmId) && seaDepthAt(realmId, x, z) >= 1) return SEA_SURFACE_Y; // WATER (EE 3044): the realm-edge sea
  if (realmId !== "delta") return null;
  const d = deltaRiver(realmId, x, z);
  if (d < WATER_MIN_DEPTH) return null;
  return heightAt(realmId, x, z) + Math.round(3 * d) - 1;
}
// ---------- atmosphere: the winds of change (EE 1649, F-GAME-112) ----------
// One deterministic wind per realm: direction from the realm's
// rift coordinate, turning one full circle per 65,536 ticks;
// strength breathing on two slow incommensurate periods priced
// by the coordinate. Same realm + same tick = the same wind on
// every client — multiplayer agrees without syncing it. Readers:
// motes, the water phase, and windState() for the sand-grain
// pass and the audio bed (one wind, three readers).

// ---------- the weather record (EE 2125, EXE+1 R2 Graphics #2) ----------
// Beside lightFor, in its pattern: one pure record per realm naming
// what the realm's air DOES — the layer Graphics #1 never touched.
// The 11 map realms carry pinned targets below (design-ee2109 P-2;
// prevailing azimuths spread >=25 deg apart or the air kind differs,
// halycon's prevailing moved 20 -> 35 so its pair with logos clears
// the bar on azimuth alone). Off-map realms derive from the
// coordinate; unknown ids fall back to nova, as lightFor does.
// airFall is a signed vertical factor: <0 sinks, 0 floats, >0 rises.
export const WEATHER_TARGET = {
  nova:        { name: "Arrival Calm", prevailingAzDeg: 250, veerDeg: 20, strengthBase: 0.30, strengthAmp: 0.15, gustAt: 0.90, airKind: "dust",   airRate: 0.7, airFall: -1.0, airSize: 0.14, airOpacity: 0.75, fogDrift: 0, waterFlow: 0, waterCalm: 1 },
  ashfall:     { name: "Cinder Drift", prevailingAzDeg: 205, veerDeg: 35, strengthBase: 0.62, strengthAmp: 0.28, gustAt: 0.80, airKind: "cinder", airRate: 1.5, airFall: -1.2, airSize: 0.16, airOpacity: 0.80, fogDrift: 3, waterFlow: 0, waterCalm: 1 },
  "ni-knight": { name: "Iron Still",   prevailingAzDeg: 312, veerDeg: 10, strengthBase: 0.22, strengthAmp: 0.10, gustAt: 0.95, airKind: "shard",  airRate: 0.5, airFall: -1.8, airSize: 0.12, airOpacity: 0.70, fogDrift: 0, waterFlow: 0, waterCalm: 1 },
  logos:       { name: "High Clear",   prevailingAzDeg: 0,   veerDeg: 15, strengthBase: 0.40, strengthAmp: 0.18, gustAt: 0.88, airKind: "dust",   airRate: 0.9, airFall: -1.0, airSize: 0.14, airOpacity: 0.70, fogDrift: 1, waterFlow: 0, waterCalm: 1 },
  elven:       { name: "Pollen Fall",  prevailingAzDeg: 110, veerDeg: 25, strengthBase: 0.35, strengthAmp: 0.20, gustAt: 0.90, airKind: "pollen", airRate: 0.8, airFall: 0,    airSize: 0.18, airOpacity: 0.80, fogDrift: 2, waterFlow: 0, waterCalm: 1 },
  orchid:      { name: "Spore Mist",   prevailingAzDeg: 165, veerDeg: 20, strengthBase: 0.28, strengthAmp: 0.14, gustAt: 0.92, airKind: "spore",  airRate: 0.6, airFall: 0,    airSize: 0.20, airOpacity: 0.85, fogDrift: 5, waterFlow: 0, waterCalm: 1 },
  halycon:     { name: "Vector Gale",  prevailingAzDeg: 35,  veerDeg: 30, strengthBase: 0.70, strengthAmp: 0.25, gustAt: 0.82, airKind: "dust",   airRate: 1.8, airFall: -1.0, airSize: 0.14, airOpacity: 0.75, fogDrift: 2, waterFlow: 0, waterCalm: 1 },
  delta:       { name: "River Wind",   prevailingAzDeg: 235, veerDeg: 25, strengthBase: 0.48, strengthAmp: 0.22, gustAt: 0.85, airKind: "leaf",   airRate: 1.0, airFall: -0.7, airSize: 0.17, airOpacity: 0.80, fogDrift: 3, waterFlow: 1.0, waterCalm: 0.5 },
  willow:      { name: "Willow Breath", prevailingAzDeg: 342, veerDeg: 40, strengthBase: 0.38, strengthAmp: 0.24, gustAt: 0.87, airKind: "leaf",  airRate: 0.9, airFall: 0,    airSize: 0.17, airOpacity: 0.80, fogDrift: 2, waterFlow: 0, waterCalm: 1 },
  plain:       { name: "Plain Dust",   prevailingAzDeg: 140, veerDeg: 30, strengthBase: 0.55, strengthAmp: 0.25, gustAt: 0.84, airKind: "dust",   airRate: 1.3, airFall: -1.0, airSize: 0.15, airOpacity: 0.75, fogDrift: 1, waterFlow: 0, waterCalm: 1 },
  trust:       { name: "Red Still",    prevailingAzDeg: 75,  veerDeg: 12, strengthBase: 0.25, strengthAmp: 0.12, gustAt: 0.93, airKind: "dust",   airRate: 0.6, airFall: -0.6, airSize: 0.13, airOpacity: 0.70, fogDrift: 0, waterFlow: 0, waterCalm: 1 },
};
const WEATHER_ORDER = ["nova", "ashfall", "ni-knight", "logos", "elven", "orchid", "halycon", "delta", "willow", "plain", "trust"];
export function weatherFor(realmId) {
  const tgt = WEATHER_TARGET[realmId];
  if (tgt) {
    const i = Math.max(0, WEATHER_ORDER.indexOf(realmId));
    return { ...tgt, phaseA: Math.round((i * 1.71 + 0.4) * 1000) / 1000, phaseB: Math.round((i * 2.93 + 1.1) * 1000) / 1000 };
  }
  if (realmId === "workshop") {
    return { name: "Still Air", prevailingAzDeg: 216, veerDeg: 5, strengthBase: 0.15, strengthAmp: 0.05, gustAt: 0.95, airKind: "dust", airRate: 0.5, airFall: -0.5, airSize: 0.14, airOpacity: 0.60, fogDrift: 0, waterFlow: 0, waterCalm: 1, phaseA: 4.2, phaseB: 7.7 };
  }
  const c = realmCoord(realmId);
  if (!c) return weatherFor("nova");
  const prev = (c[0] * 37 + c[1] * 19 + c[2] * 11 + c[8] * 5) % 360;
  return { name: "Derived Air", prevailingAzDeg: prev, veerDeg: 20, strengthBase: 0.40, strengthAmp: 0.20, gustAt: 0.88, airKind: "dust", airRate: 1.0, airFall: -1.0, airSize: 0.14, airOpacity: 0.75, fogDrift: 1, waterFlow: 0, waterCalm: 1, phaseA: Math.round((c[6] * 0.7 + c[7] * 1.3) * 1000) / 1000, phaseB: Math.round((c[3] * 0.9 + c[5] * 0.4) * 1000) / 1000 };
}

export const WIND_GUST_AT = 0.85; // legacy default; the gust threshold is per-realm now (weatherFor.gustAt)
export function windFor(realmId, tick) {
  // EE 2125 (Graphics #2, Slice A): re-derived from weatherFor. The
  // wind VEERS around its realm's prevailing direction and comes
  // back — it no longer tours all 360 deg (the full-turn behaviour
  // no fixture leg required is retired; F-GAME-112 leg 1 stands:
  // deterministic, coordinate-derived, bounded, never still).
  // Strength is the realm's own base +/- amp on the two standing
  // periods, phased per realm so no two map realms share a curve.
  const wx = weatherFor(realmId);
  const azimuthDeg = wx.prevailingAzDeg + wx.veerDeg * Math.sin((tick % 65536) / 65536 * Math.PI * 2);
  let s = wx.strengthBase + wx.strengthAmp * (0.6 * Math.sin(tick / 997 + wx.phaseA) + 0.4 * Math.sin(tick / 613 + wx.phaseB));
  s = Math.round(Math.max(0.05, Math.min(1, s)) * 1000) / 1000;
  const azr = azimuthDeg * Math.PI / 180;
  return { azimuthDeg: Math.round(azimuthDeg * 100) / 100, strength: s,
    dirX: Math.round(Math.cos(azr) * 10000) / 10000,
    dirZ: Math.round(Math.sin(azr) * 10000) / 10000,
    gust: s >= wx.gustAt };
}

export function waterCellsForChunk(realmId, cx, cz) {
  const out = [];
  if (realmId !== "delta" && !isSeaRealm(realmId)) return out; // WATER (EE 3044): the river and the sea realms
  for (let x = cx * CHUNK; x < (cx + 1) * CHUNK; x++) {
    for (let z = cz * CHUNK; z < (cz + 1) * CHUNK; z++) {
      const y = waterSurfaceY(realmId, x, z);
      if (y === null) continue;
      const sd = isSeaRealm(realmId) ? seaDepthAt(realmId, x, z) : 0; // WATER (EE 3044)
      if (sd >= 1) { out.push({ x, z, y, depth: sd, foam: sd <= SEA_FOAM_DEPTH, sea: true }); continue; } // WATER (EE 3044): a sea cell
      const d = deltaRiver(realmId, x, z);
      out.push({ x, z, y, depth: Math.round(d * 1000) / 1000, foam: d < WATER_FOAM_DEPTH });
    }
  }
  return out;
}

// WATER-BEGIN
// ---------- WATER (EE 3044): the material's pure law ----------
// Scent (S-WATER's source), the touch/wade/swim law, the moving face
// and the night recipe. DERIVED values: DESIGN-WATER-ee3044 §§2-5.
export const WATER_SCENT_RADIUS = 6; // = SCENT_RAMP_HOLD, the near band
export const WATER_SCENT_TIER = 0.55, WATER_HALO_EI = 0.4;
export const WATER_WADE_FACTOR = 0.8, WATER_SWIM_FACTOR = 0.6;
export const SWIM_FLOAT = 1.25, SWIM_KICK = 1.0, SWIM_SPRING = 4, SWIM_VMAX = 3.5;
export const WATER_SHIMMER_AMP = 0.12;
export const WATER_NIGHT_EI = [0.08, 0, 0.12, 0.30]; // by L6 phase c: dawn, day, dusk, night
function waterRealm(realmId) { return realmId === "delta" || isSeaRealm(realmId); }
// S-WATER's ONLY source: a water cell within the radius. Null otherwise.
export function waterScentAt(realmId, x, z) {
  if (!waterRealm(realmId)) return null;
  const R = WATER_SCENT_RADIUS, fx = Math.floor(x), fz = Math.floor(z);
  if (realmId !== "delta" && !(seaBeyond(realmId, fx, fz) > -(R + 2))) return null; // no sea can be in reach
  let best = Infinity;
  for (let dx = -R; dx <= R; dx++) {
    for (let dz = -R; dz <= R; dz++) {
      const d = Math.hypot(dx, dz);
      if (d > R || d >= best) continue;
      if (waterSurfaceY(realmId, fx + dx, fz + dz) !== null) best = d;
    }
  }
  if (best === Infinity) return null;
  return { cls: "S-WATER", hex: SCENT_CLASSES["S-WATER"].hex, dist: Math.round(best * 1000) / 1000 };
}
// One S-WATER pad per session through the shared class set.
export function scentWaterPadGate(near, played) {
  if (!near || !played || played.has("S-WATER")) return null;
  played.add("S-WATER");
  return scentPadHz("S-WATER");
}
// The fox at the water: the plane over his column vs his feet and the
// ground. wade = feet under the plane, standing; swim = deeper than
// his float depth (he cannot stand with his eyes clear).
export function waterContactFor(planeY, groundTop, footY) {
  if (planeY === null || planeY === undefined || !(footY < planeY + 0.05)) return { wet: false, wade: false, swim: false };
  const swim = planeY - groundTop > SWIM_FLOAT;
  return { wet: true, wade: !swim, swim };
}
// Buoyancy in place of gravity: the feet spring toward SWIM_FLOAT under
// the plane; a held jump kicks the rest point up by SWIM_KICK.
export function swimVy(footY, planeY, vy, dt, kick) {
  const target = planeY - SWIM_FLOAT + (kick ? SWIM_KICK : 0);
  const want = Math.max(-SWIM_VMAX, Math.min(SWIM_VMAX, (target - footY) * SWIM_SPRING));
  return vy + (want - vy) * Math.min(1, dt * 6);
}
// The moving face: a swell along the wind at 0.5 + waterFlow, and a
// slower cross-ripple. The *With form takes the wind once per frame.
export function waterShimmerWith(x, z, tMs, dirX, dirZ, speed) {
  const t = tMs / 1000, along = x * dirX + z * dirZ, across = x * dirZ - z * dirX;
  const v = 1 + WATER_SHIMMER_AMP * (0.65 * Math.sin(0.9 * along - 2.2 * speed * t) + 0.35 * Math.sin(0.55 * across + 1.3 * t));
  return Math.round(Math.max(1 - WATER_SHIMMER_AMP, Math.min(1 + WATER_SHIMMER_AMP, v)) * 10000) / 10000;
}
export function waterShimmer(realmId, x, z, tMs) {
  const w = windFor(realmId, Math.floor(tMs / 50));
  return waterShimmerWith(x, z, tMs, w.dirX, w.dirZ, 0.5 + (weatherFor(realmId).waterFlow || 0));
}
// L6: day keeps the shipped look (ei 0); night lends the surface a sheen
// in its own class colour so it reads under the moon.
export function waterLightRecipe(c) {
  if (!(c >= 0 && c <= 3) || Math.floor(c) !== c) return null;
  return { ei: WATER_NIGHT_EI[c], hex: SCENT_CLASSES["S-WATER"].hex };
}
// WATER-END

// The Workshop's palette (EE ~1395-1397) — a RULED EXCEPTION to the
// coordinate -> color rule: derivedPaletteFor must NOT supply the
// Workshop's colors (its coordinate would derive a grey scheme like
// any other). The Workshop is all light or all dark, a pure function
// of the fox's own lights state (a view property, game3.js — never
// a world fact): every color field is 0xffffff with the lights on,
// 0x000000 with them off; the atlas hue is 0 with the grey-rule
// saturation (a grey accent -> sat 1.0) in both registers; and the
// lighting magnitudes (fogNear/fogFar/hemiI/sunI) are HOME_PALETTE's
// in both registers, so the fox's lamp and emissive accents still
// read in the dark. The record shape is paletteFor's.
export function workshopPalette(lightsOn) {
  const c = lightsOn ? 0xffffff : 0x000000;
  return {
    void: c, fog: c, fogNear: HOME_PALETTE.fogNear, fogFar: HOME_PALETTE.fogFar,
    hemiSky: c, hemiGround: c, hemiI: HOME_PALETTE.hemiI,
    sun: c, sunI: HOME_PALETTE.sunI,
    accent: c, accent2: c,
    hue: 0, sat: 1.0, tint: c,
  };
}
// The initial-lights seam (EE ~1396): at each entry the Workshop's
// lights are ON iff the OS reports a light preference. Pure in the
// preference, so the suite can drive both registers; game3.js reads
// matchMedia("(prefers-color-scheme: light)").matches into it.
export function workshopLightsInitial(prefersLight) {
  return !!prefersLight;
}

// ---------- the quest (Nova Prime): the Deep Stone ----------------------
// A generated dungeon pocket inside scroll (0,0) of Nova Prime:
// a hall under the hill, a glowing deep stone at its far end, and a
// guardian the subspace keeps there.

export const DUNGEON = {
  realm: "nova",
  x0: 40, x1: 63, z0: 26, z1: 45, // footprint (blocks, inclusive)
  floorY: 4, ceilY: 10, // hall interior: floor top at floorY+1
  shaftX: 44, shaftZ: 30, // entrance shaft (3x3), from the surface down
  deepStone: { x: 60, y: 6, z: 35 }, // the goal block (on a pedestal)
  guardianCell: { gx: 27, gy: 19 }, // global Life-cell coords of the guardian
};
// EE 3049: the Hall Guardian's rounds (all DERIVED — DESIGN-GUARDIAN-DORMANCY-ee3049.md).
// Offsets in Life cells from his post (27,19): up to the Deep Stone's
// approach (he tends it), the north-east corner, along the north aisle to the
// shaft end, down the west wall, along the south aisle, and home to the
// post — one loop of the Hall's open aisles, clear of the six pillars.
export const GUARDIAN_PATROL_ROUTE = [
  { dx: 2, dy: -2, dwell: 4, face: { dx: 2.5, dy: -2 } }, // the Stone's approach: he tends it, face to the pedestal
  { dx: 2, dy: -5, dwell: 2 },                              // north-east corner
  { dx: -6, dy: -5, dwell: 2 },                             // the north aisle's west end, by the shaft
  { dx: -6, dy: 2, dwell: 2 },                              // south-west corner (down the west wall)
  { dx: 2, dy: 2, dwell: 2 },                               // the south aisle's east end
  { dx: 0, dy: 0, dwell: 2 },                               // back at the post
];
export const GUARDIAN_PATROL_PAUSE_MAX_TICKS = 4;  // the named bound: no pause in the rounds exceeds 4 ticks (~2.6 s at MONSTER_TICK_MS 650)
export const GUARDIAN_PATROL_PACE = 0.8;           // cells/tick walking pace (heavy, deliberate; the stalk is 1-2)
export const GUARDIAN_PATROL_ARRIVE_CELLS = 0.8;   // a waypoint is reached within this distance
export const GUARDIAN_PATROL_LEG_MAX_TICKS = 24;   // a leg the ground refuses is abandoned after this many ticks
export const GUARDIAN_PATROL_SWEEP_RAD = 0.4;      // the head sweep at a pause (rad/tick, under the 25-degree turn cap's 0.436)
export function inDungeon(x, z) {
  return x >= DUNGEON.x0 && x <= DUNGEON.x1 && z >= DUNGEON.z0 && z <= DUNGEON.z1;
}

// ---------- Fox Vision (Will, 2026-11-26) -------------------------------
// "Introduce Fox Vision, usable when inside The Unexpected Hall —
// it provides night vision of all familiars within subspace range."
// Joy's barrow line sets it up: "Find the Shadow, strike at the
// Heart. Your vision alone can fix it." Fox Vision is that vision.
// Inside the Hall the fox's sight agrees with every familiar's
// slice at once, out to the range at which subspace itself keeps
// a familiar engaged with the fox — its haunt radius. (The words
// "subspace range" live in these comments and the view's only;
// nothing player-facing names the mechanism.)

// The familiar's subspace range, in Life cells: the haunt radius
// the physics tick hunts within (see tick()). One constant, two
// readers — the hunt and the Vision can never drift apart.
export const FAMILIAR_RANGE_CELLS = 24; // F-GAME-33 (EE 1328): 48 -> 24 — a thing engages when it is a presence in the fox's vicinity (0.75 scroll), not an unseen claim 1.5 scrolls out
export const AGGRO_TICKS = 300; // EE 1023: a struck familiar's grudge, in physics ticks (~3 min)
// EE 1088 (P-3): monsters, second pass — the pack remembers, and the
// ground it hunts over is the ground as edited.
export const SEARCH_TICKS = 120; // the pack's brief search at the last known place
export const DISENGAGE_TICKS = 10; // F-GAME-42 (EE 1368, strengthening EE 1328's 120): engagement clears after this many consecutive in-realm ticks beyond the engage radius — Will's law: running away should allow the player to be safe, and 120 ticks (~78 s) at pursuit cap vs run speed was safety in name only
export const REENGAGE_TICKS = 30; // F-GAME-42 (EE 1368): after a range disengage, the thing may not re-engage for this many ticks unless the fox closes inside REENGAGE_CLOSE_CELLS — a hysteresis, so the radius edge cannot flicker the latch
export const REENGAGE_CLOSE_CELLS = 18; // F-GAME-42: 0.75x the engage radius — closing inside this during the hysteresis window re-engages at once
export const LOGIN_GUARD_TICKS = 60; // F-GAME-43 (EE 1368): the login guard's life in ticks (~39 s), ended early the first tick the fox leaves its radius
export const DISENGAGE_HARD_MULT = 1.5; // F-GAME-33: beyond this multiple of the engage radius, engaged clears at once
export const PURSUIT_CAP_CELLS = 2; // F-GAME-33: total pursuit steps per tick — world speed, aggro, stage and stalker bonuses all compose UNDER this cap, so a running fox (6.8 blocks/s) always outruns a chase (6.15 blocks/s)
export const MONSTER_TURN_RAD_PER_TICK = 25 * Math.PI / 180; // F-GAME-41 (EE 1364): a monster's heading may turn at most 25 deg per 650 ms tick — the fox's run orbit at sword range (5.2 blocks) sweeps 48.7 deg/tick, so a circling fox out-turns every monster and its facing lags the orbit by ~24 deg/tick
// F-GAME-51 (EE 1420): acceleration control — a monster's velocity
// changes only through a bounded acceleration, and its position
// only through its velocity. A_kind (cells/tick^2) is the spool a
// fox can see. Desired-speed ceilings (the monsterSpeed
// composition, PURSUIT_CAP_CELLS) survive as limits on the
// DESIRED velocity, which v' = v + a can never overshoot — a
// true |v| invariant, not a clamp applied to v.
export const MONSTER_ACCEL = { surface: 1.0, flicker: 2.0, husk: 0.5, bracehold: 0.5, guardian: 1.0, withe: 2.0, smallone: 2.0 }; // THE WITHE: the flicker's spool value (2.0) on a continuously-moving hunter — no burst clock, no stop // THE SMALL ONE: "very fast" at that same shipped ceiling (2.0) — no spool above 2.0 exists and none is created
export const GUARDIAN_RUSH_ACCEL = 4.0; // the lunge: full rush pace inside one tick, as a body
// F-GAME-114 (EE 1747): the guardian's BODY half-extent, in blocks.
// Pinned from the shipped mesh: game3.js builds the guardian at
// scale 1.7 with a torso BoxGeometry of 0.78 x 0.72 x 0.92 local
// units — about 1.33 x 1.56 blocks worn — so the deep axis's half
// is 0.78 blocks; the body box tested in subspace is the square of
// half-extent 0.8 blocks about the cell's representative block
// point (px*2+1, py*2+1 — see _guardianBodyClearAt for the centre
// convention). Before this constant the guardian was a point: its
// passability knew only the Hall's bounding box, and a centre-legal
// position already rendered the body inside pillars and walls.
export const GUARDIAN_BODY_HALF_BLOCKS = 0.8;
export const RECOIL_IMPULSE = 2.0; // _monsterStepBack's kick, in cells/tick of velocity
// F-GAME-96 (EE 1613, Will: "include monster recoil when struck - they
// also get more aggressive per hit"): a LANDED strike (strikeMonster,
// past the brace/glance return) does two things to the struck thing.
// (a) RECOIL: an impulse in velocity away from the striker —
// STRIKE_RECOIL_IMPULSE, the contact recoil's magnitude (one step
// back, not three), halved for the guardian. The impulse writes NO
// position; displacement happens only as the ordinary integrations
// carry the velocity, so every recoil step passes _monsterMove's
// constraint pass (_monsterEnterable: the F-GAME-44 bubble plus
// _monsterPassable's ground-jump <= 3 and the guardian's Hall
// bounds) — no through walls, no off ledges, no softlocks, by
// construction. This is physics state, distinct from and composing
// with F-GAME-95's mesh-only strikeFlinchTicks and the older
// recoilTicks mesh flinch; neither of those is touched.
// (b) AGGRESSION: m.hitsTaken counts landed strikes taken in the
// current fight; the escalation level is capped at
// AGGRESSION_MAX_HITS. Two dials move, both INSIDE the fight:
// the accel rate (monsterAccelFor, below) and the strike cadence
// (monsterActionInterval). Engage range is deliberately NOT a dial
// (extending FAMILIAR_RANGE_CELLS would extend pursuit against
// F-GAME-42) and grudge length is NOT extended (a landed strike
// already refreshes the full AGGRO_TICKS). No dial raises a desired
// velocity, so the EE 1427/1429 ceilings stand at every hit count.
export const STRIKE_RECOIL_IMPULSE = 2.0; // a landed strike's kick, in cells/tick of velocity
export const STRIKE_RECOIL_BOSS_FACTOR = 0.5; // the guardian recoils at half impulse — rooted, like its flinch (F-GAME-95)
export const AGGRESSION_MAX_HITS = 4; // the named escalation cap: hits past the fourth add nothing
export const AGGRESSION_ACCEL_PER_HIT = 0.25; // accel-rate gain per hit taken, up to the cap (x2.0 at the cap)
export function aggressionLevel(m) {
  return Math.max(0, Math.min(AGGRESSION_MAX_HITS, (m && m.hitsTaken) || 0));
}
export function monsterAggression(m) {
  const level = aggressionLevel(m);
  return { hits: (m && m.hitsTaken) || 0, level,
           accelFactor: 1 + AGGRESSION_ACCEL_PER_HIT * level,
           intervalCut: level };
}
export function monsterAccelFor(m) {
  // F-GAME-96: the spool rises per hit taken in this fight (a fresh
  // thing, hitsTaken 0, reads exactly the shipped MONSTER_ACCEL).
  // THE CAPTAIN (F-GAME-90 slice 2): the guardian's rate also carries
  // the limp — captainAccelFactor (defined with the Captain measures
  // below; function declarations hoist, its constants are read at
  // call time) scales the rate per stride: 100% on the whole-leg
  // stride, 62% on the peg stride. It only ever LOWERS the rate, so
  // the aggression factor and the EE 1427/1429 ceilings stand.
  return (MONSTER_ACCEL[m.kind] ?? 1.0) * (1 + AGGRESSION_ACCEL_PER_HIT * aggressionLevel(m))
    * (m && m.kind === "guardian" ? captainAccelFactor(m._captainStride || 0) : 1);
}
// ---------- NOCTURNAL ENEMIES (EE 2972, DERIVED — Will corrects rosters) ----------
// "some enemies are nocturnal" (Will, 2026-12-06). One kind-agnostic
// property on the kind record: the mechanism reads ONLY the record,
// never a kind name. Phase comes from lightPhaseFor (L6's one clock);
// every function below is a pure function of (kind record, EE).
// NOCTURNAL-WORLD-BEGIN
export const NOCTURNAL_SURGE = NF_TUNING.NOCTURNAL_SURGE; // tuning.json — DERIVED: awake nocturnal kinds at c in {2,3}: accel and strike damage x1.25
export const NOCTURNAL_DAY_SLUG = NF_TUNING.NOCTURNAL_DAY_SLUG; // tuning.json — DERIVED: a sluggish kind's accel factor (and fight-clock rate) at c in {0,1}
export const NOCTURNAL_ACCEL_CEILING = NF_TUNING.NOCTURNAL_ACCEL_CEILING; // tuning.json — the shipped spool ceiling (flicker/withe/smallone) — a surge never creates a value above it
export const NOCTURNAL_NIGHT_REGISTER = NF_TUNING.NOCTURNAL_NIGHT_REGISTER; // tuning.json — DERIVED: a night call is the kind's own motif a perfect fourth down (no new instrument)
export const NOCTURNAL_EYE_SHINE_FACTOR = NF_TUNING.NOCTURNAL_EYE_SHINE_FACTOR; // tuning.json — DERIVED: the deep-night glow factor (L6 glowFactor at c=3) — the L4 hook's shine strength
function eyeShineOf(kind) { return { hex: SCENT_COLORS[kind], factor: NOCTURNAL_EYE_SHINE_FACTOR }; } // the kind's EXISTING eye-table hex (a kind's scent colour IS its eye-flare colour)
// The kind records' nocturnal fields. A kind absent here is not
// nocturnal; behaviour at every phase is identical to the shipped one.
export const NOCTURNAL_KINDS = {
  // THE WHISTLER IS THE FLICKER KIND (EE 2870 persona on kind `flicker`: there is no `whistler` kind id). One record serves both roster rows. Day behaviour: SLUGGISH (NOCTURNAL_DAY_SLUG) — Will's EE 2978 ruling ("Flicker is sluggish by day (as first noted)"), the design §3 flicker row as written, applied at composition; the night-only call and NOCTURNAL_SURGE stand unchanged.
  flicker: { nocturnal: true, dayBehavior: "sluggish", nightSurge: NOCTURNAL_SURGE, nightOnlyCall: true, eyeShine: eyeShineOf("flicker") },
  withe: { nocturnal: true, dayBehavior: "sleep", nightSurge: NOCTURNAL_SURGE, nightOnlyCall: false, eyeShine: eyeShineOf("withe") },
  thicket: { nocturnal: true, dayBehavior: "sluggish", nightSurge: NOCTURNAL_SURGE, nightOnlyCall: false, eyeShine: eyeShineOf("thicket") },
  pillar: { nocturnal: true, dayBehavior: "sleep", nightSurge: NOCTURNAL_SURGE, nightOnlyCall: false, eyeShine: eyeShineOf("pillar") },
  mesa: { nocturnal: true, dayBehavior: "withdraw", nightSurge: NOCTURNAL_SURGE, nightOnlyCall: false, eyeShine: eyeShineOf("mesa") },
};
// The roster as the design note names it (persona -> kind id), and
// the kinds it keeps OUT. Both roster names whistler and flicker
// resolve to the one kind id `flicker`.
export const NOCTURNAL_ROSTER = { whistler: "flicker", flicker: "flicker", withe: "withe", thicket: "thicket", pillar: "pillar", mesa: "mesa" };
export const NOCTURNAL_OUT = ["guardian", "bouncer", "surface", "smallone", "bracehold", "undercut", "stratum", "bloom", "pale", "reach", "wisp"];
export function nocturnalRecordFor(kind) {
  return Object.prototype.hasOwnProperty.call(NOCTURNAL_KINDS, kind) ? NOCTURNAL_KINDS[kind] : null;
}
// The wake/sleep/surge record: a pure function of (kind, EE). EE null
// or undefined means "no clock" (every pre-L6 caller): the neutral
// record, behaviour identical to the shipped game.
export function nocturnalStateFor(kind, ee) {
  const rec = nocturnalRecordFor(kind);
  const nocturnal = !!(rec && rec.nocturnal);
  const c = (ee === null || ee === undefined) ? null : lightPhaseFor(ee).c;
  const night = nocturnal && (c === 2 || c === 3);
  const day = nocturnal && (c === 0 || c === 1);
  const sleeping = day && rec.dayBehavior === "sleep";
  const withdrawing = day && rec.dayBehavior === "withdraw";
  const sluggish = day && rec.dayBehavior === "sluggish";
  return {
    kind, nocturnal, c,
    behavior: night ? "awake" : day ? rec.dayBehavior : "awake",
    awake: !(sleeping || withdrawing),
    resting: sleeping, // no move, no engage, no strike; its fight clock does not kindle
    withdrawing, // an unengaged instance leaves the standing population; an engaged one fights on
    surge: night ? rec.nightSurge : 1,
    accelFactor: sleeping ? 0 : sluggish ? NOCTURNAL_DAY_SLUG : 1,
    fightClockRate: sluggish ? NOCTURNAL_DAY_SLUG : 1,
    call: !nocturnal || c === null ? "day" : night ? "night" : (rec.nightOnlyCall ? "silent" : "day"), // no clock = the shipped call
  };
}
// Effective accel: awake nocturnal kinds at night surge, clamped at
// the shipped ceiling (never creates a value above one the game
// already contains); sluggish kinds by day take the slug factor.
export function nocturnalAccelFor(kind, accel, ee) {
  const st = nocturnalStateFor(kind, ee);
  if (!st.nocturnal) return accel;
  if (st.surge > 1) return Math.min(accel * st.surge, Math.max(accel, NOCTURNAL_ACCEL_CEILING));
  return accel * st.accelFactor;
}
// Strike damage: the kind's existing damage x the surge at night, exactly itself otherwise.
export function nocturnalDamageFor(kind, damage, ee) {
  const st = nocturnalStateFor(kind, ee);
  return st.nocturnal && st.surge > 1 ? damage * st.surge : damage;
}
// NOCTURNAL-WORLD-END

// EE 1427 (Will, verbatim): "make sure monsters max velocity is
// 65% of the player's" — a HARD INVARIANT over every movement
// path. EE 1429 (Will, verbatim): "yes, 65% of normal run
// speed...keep the current rate for hardcore mode lol" — the
// ceiling's basis is the fox's NORMAL RUN speed; the EE 1427
// dash-based rate is preserved as the HARDCORE ceiling. The
// two bases, from game3.js:
//   normal run: the movement step clamps horizontal speed to
//     (run ? 6.8 : 4.4) x (swift charm ? 1.35 : 1) blocks/s;
//     best sustained run+swift = 9.18 blocks/s = 9.18 x 0.65
//     s-per-tick / 2 blocks-per-cell = 2.9835 cells/tick.
//   the dash: the dash OVERRIDES velocity outright —
//     state.vel = dashDir x DASH_SPEED with DASH_SPEED = 15
//     blocks/s = 4.875 cells/tick.
// Enforcement point: the DESIRED velocity is clamped to the
// ACTIVE ceiling inside _monsterMove — the one point every
// movement path passes through — and the recoil impulse is
// clamped after its kick. Since v' = v + a never overshoots
// D, |v| <= ceiling then holds as a true invariant of the
// motion, not a clamp applied to v. Consequences at the
// normal ceiling (1.939275): the pursuit cap's effective
// value is min(PURSUIT_CAP_CELLS, ceiling) = the ceiling —
// EE 1429 shaves F-GAME-33's cap of 2 slightly (in hardcore
// it is min(2, 3.16875) = 2, the EE 1427 value exactly);
// the guardian rush's desired speed becomes min(4, ceiling);
// a flicker's search/home burst (speed x 2 = 4 at world
// speed 2) is likewise bounded by the ceiling.
// EE 1429: NO player-facing hardcore switch exists yet —
// the ceiling mode is a named parameter (default "normal"),
// selected only through setMonsterCeilingMode; no game code
// calls it today. A mode UI is not this item's to invent.
export const MONSTER_TICK_MS = 650; // F-GAME-127 (EE 2025): the subspace monster tick period — the ONE source: game3.js's interval and the render interpolation denominator both read this, so they can never drift
export const MONSTER_SNAP_CELLS = 2.0; // F-GAME-127: a per-tick displacement ABOVE this is a re-placement (spawn / rift carry / _monsterKinematics), never locomotion — the largest legitimate one-tick displacement is the 1.939275-cell ceiling, just below this
export const FOX_RUN_SPEED_CELLS = 2.9835; // 9.18 blocks/s (run 6.8 x swift 1.35) in cells per 650 ms tick
export const FOX_MAX_SPEED_CELLS = 4.875; // 15 blocks/s (the dash) in cells per 650 ms tick
export const MONSTER_CEILING_NORMAL = 0.65 * FOX_RUN_SPEED_CELLS; // 1.939275 cells/tick (EE 1429)
export const MONSTER_CEILING_HARDCORE = 0.65 * FOX_MAX_SPEED_CELLS; // 3.16875 cells/tick (the EE 1427 rate, kept for hardcore)
export let MONSTER_SPEED_CEILING = MONSTER_CEILING_NORMAL; // the ACTIVE ceiling — EE 1429 default: normal
let _monsterCeilingMode = "normal";
export function monsterCeilingMode() { return _monsterCeilingMode; }
export function setMonsterCeilingMode(mode) {
  if (mode !== "normal" && mode !== "hardcore") throw new Error(`unknown monster ceiling mode: ${mode}`);
  _monsterCeilingMode = mode;
  MONSTER_SPEED_CEILING = mode === "hardcore" ? MONSTER_CEILING_HARDCORE : MONSTER_CEILING_NORMAL;
  return MONSTER_SPEED_CEILING;
}
export const MONSTER_STRIKE_ARC_RAD = Math.PI / 3; // F-GAME-41: a lunge or spit connects only with the fox inside +/-60 deg of the monster's heading (the guardian's own-cell slam is exempt — an area, not a tracked strike)
export const PACK_SHARE_CELLS = 8; // the pack radius — the strike-aggro radius (EE 1034)
export const RISE_MIN_CELLS = 56; // F-GAME-33: a rise lands 56-66 cells out (this + hash % 11) — beyond even the old 48-cell engage radius, so a rise is an encounter the fox walks toward, never one already hunting him (was 34: inside the old radius)
export const REALM_SURFACE_CAP = 32; // a realm's standing surface population bound
// F-GAME-137 (EE 2281, DERIVED): LOCAL_SURFACE_CAP — the scroll-seeding
// gate's LOCAL density bound: at most this many standing surface
// monsters whose home scroll lies within the (2r+1)x(2r+1) scroll
// neighbourhood (r = 1, a 3x3 of scrolls) of a newly opened scroll.
// 9 per 3x3 scrolls is the density the boot neighbourhood itself
// exhibits (~0.7/scroll expected, cap 9 leaves headroom). This is a
// DENSITY rule; REALM_SURFACE_CAP above stays the realm-wide standing
// bound for its other readers (gummy respawn, physics-tick respawn).
export const LOCAL_SURFACE_CAP = 9;
export const TRAVERSAL_GROWTH_FLOOR = 0.34; // EE 1023: growth lent to cells around a moving fox
export const TRAVERSAL_CELLS = 10; // EE 1023: the traversal lend's reach, in Life cells

// F-GAME-41 (EE 1364): monster heading — a state every hunting
// monster carries, in subspace cell space (radians, atan2(dy, dx)
// over cells). Pursuit turns it toward the fox at a capped rate
// and steps along it, so a monster's path curves and can never
// jink or reverse inside a tick; its strikes and its rendered
// facing both read the same heading.
export function angleWrap(a) {
  while (a > Math.PI) a -= 2 * Math.PI;
  while (a <= -Math.PI) a += 2 * Math.PI;
  return a;
}
export function turnHeadingToward(heading, desired, cap = MONSTER_TURN_RAD_PER_TICK) {
  if (heading === null || heading === undefined || !isFinite(heading)) return desired;
  const d = angleWrap(desired - heading);
  if (Math.abs(d) <= cap) return desired;
  return heading + Math.sign(d) * cap;
}
export function headingAimCell(m, dist = 8) {
  return { x: Math.round(m.gx + Math.cos(m.heading) * dist),
           y: Math.round(m.gy + Math.sin(m.heading) * dist) };
}
export function facingErrorRad(m, tx, ty) {
  if (m.heading === null || m.heading === undefined || !isFinite(m.heading)) return 0;
  return Math.abs(angleWrap(Math.atan2(ty - m.gy, tx - m.gx) - m.heading));
}
// The mesh's yaw for a subspace heading: the view's convention is
// atan2(dx, dz) - PI/2 over world axes, and a cell heading's
// (cos, sin) is exactly the (dx, dz) direction it names.
export function monsterMeshYaw(heading) {
  return Math.atan2(Math.cos(heading), Math.sin(heading)) - Math.PI / 2;
}
// F-GAME-127 (EE 2025): true render interpolation between sim states.
// The sim is untouched — same 650 ms tick, same speeds and ceilings.
// The view renders each monster at the point it has REACHED between
// its previous-tick position (ppx/ppy, snapshotted in tick()) and its
// current position, so rendered velocity is the sim's own average
// velocity, constant across the tick. Pure and unit-testable, in the
// mpSampleAt idiom. A per-tick displacement above MONSTER_SNAP_CELLS
// is a re-placement, not locomotion: return the current position.
export function interpMonsterPos(m, alpha) {
  const a = Math.max(0, Math.min(1, alpha));
  const cx = m.px !== undefined ? m.px : m.gx, cy = m.py !== undefined ? m.py : m.gy;
  const px = m.ppx !== undefined ? m.ppx : cx, py = m.ppy !== undefined ? m.ppy : cy;
  if (Math.hypot(cx - px, cy - py) > MONSTER_SNAP_CELLS) return { px: cx, py: cy };
  return { px: px + (cx - px) * a, py: py + (cy - py) * a };
}
// F-GAME-127: the heading interpolates along the SHORTEST arc between
// the previous-tick and current headings at the same alpha — the
// shipped 25 deg/tick turn spread across the tick, never a step.
export function interpMonsterHeading(m, alpha) {
  if (m.heading === null || m.heading === undefined || !isFinite(m.heading)) return m.heading;
  if (m.pheading === null || m.pheading === undefined || !isFinite(m.pheading)) return m.heading;
  const a = Math.max(0, Math.min(1, alpha));
  return angleWrap(m.pheading + angleWrap(m.heading - m.pheading) * a);
}
// F-GAME-127: the gummy equivalent — prev/curr are integer cells
// (pgx/pgy, snapshotted in _gummyTick); same snap rule, same alpha.
export function interpGummyPos(g, alpha) {
  const a = Math.max(0, Math.min(1, alpha));
  const px = g.pgx !== undefined ? g.pgx : g.gx, py = g.pgy !== undefined ? g.pgy : g.gy;
  if (Math.hypot(g.gx - px, g.gy - py) > MONSTER_SNAP_CELLS) return { gx: g.gx, gy: g.gy };
  return { gx: px + (g.gx - px) * a, gy: py + (g.gy - py) * a };
}
// F-GAME-97 (EE 1616): THREAT PRESENTATION — stance + approach constants.
// The stance is a pure read of the fight state: it is active exactly
// while a monster is engaged or aggroed and NOT inside the
// post-disengage hysteresis window (F-GAME-42), so it enters on
// engage and exits on disengage with no state of its own to drift.
export const THREAT_LEAN_RAD = 0.18; // the lean-in toward the fox, in the mesh's z-tilt terms
export const THREAT_CROUCH_FRAC = 0.12; // the lowered posture: scale.y taken off while the stance holds
export const THREAT_LEAN_SHIFT = 0.14; // the mesh's forward shift along its heading (world units)
export const THREAT_STANCE_BOSS_FACTOR = 0.5; // the guardian is rooted: half stance, like its flinch/recoil factors
export function monsterThreatStance(m) {
  const rest = { active: false, leanRad: 0, crouchFrac: 0, shift: 0 };
  if (!m || m.kind === "wisp") return rest; // the wisp never engages; it keeps its shipped face
  if (!(m.engaged || m.aggro)) return rest;
  if ((m.reengageTicks || 0) > 0) return rest; // disengaged: presentation is shipped behaviour again
  // THE WHISTLER: its menace is stillness (F-GAME-90) — the stance is
  // active (facing tracks, above) with every motion term at zero.
  if (m.kind === "flicker") return { active: true, leanRad: 0, crouchFrac: 0, shift: 0 };
  const f = m.kind === "guardian" ? THREAT_STANCE_BOSS_FACTOR : 1;
  return { active: true, leanRad: THREAT_LEAN_RAD * f, crouchFrac: THREAT_CROUCH_FRAC * f, shift: THREAT_LEAN_SHIFT * f };
}
// CX5-3 (EE 2424): THE HIT YOU TAKE IS READABLE — the incoming-hit
// lit window. Pure: a landed hit's author stands lit and shown from
// the hit until before its next action can land. The floor is the
// minimum next-action interval — monsterActionInterval floors at
// 3 ticks x MONSTER_TICK_MS (650) = 1950 ms; the shipped window is
// 4 ticks (2600 ms), so the light outlasts even a minimum-interval
// next action's wind-up read. No damage logic lives here.
export const HIT_LIT_WINDOW_MS = 2600;
export function incomingHitLitAt(hit, now) {
  if (!hit || hit.at === undefined || hit.at === null) return false;
  const age = now - hit.at;
  return age >= 0 && age < HIT_LIT_WINDOW_MS;
}
export function hitLitForMonster(hit, id, now) {
  return !!hit && hit.id === id && incomingHitLitAt(hit, now);
}
// CX5-3 amendment (EE 2440): OFF-SCREEN HITS FLASH ORANGE — the pure
// frustum classifier for the hurtPlayer seam. State-only (no THREE, no
// camera object): given the fox's facing (yaw/pitch), the vertical
// FOV in degrees (camera.fov is the VERTICAL fov), the aspect, the
// gravity direction, and the author-centre offset from the eye
// (dx, dy, dz), decide whether the author stood outside the facing
// frustum at the hit instant. Horizontal: bearing vs the horizontal
// half-FOV atan(tan(vFOV/2) * aspect), forward -sin/-cos(yaw) — the
// shipped forward idiom. Vertical: elevation vs pitch +/- vFOV/2.
// The frustum edge is inclusive (exactly at the half-FOV is
// on-screen), and an author at the fox's own position is never
// off-screen (the contact overlap exemption).
export function hitOffscreen(v) {
  if (!v) return false;
  const dx = v.dx, dy = v.dy, dz = v.dz;
  if (!Number.isFinite(dx) || !Number.isFinite(dy) || !Number.isFinite(dz)) return false;
  const fovDeg = Number.isFinite(v.fovDeg) && v.fovDeg > 0 ? v.fovDeg : 74;
  const aspect = Number.isFinite(v.aspect) && v.aspect > 0 ? v.aspect : 1;
  const gravDir = v.gravDir < 0 ? -1 : 1;
  const vFov = fovDeg * Math.PI / 180;
  const lenH = Math.hypot(dx, dz);
  if (lenH < 0.1 && Math.abs(dy) < 0.1) return false;
  let offH = false;
  if (lenH >= 0.1) {
    const fx = -Math.sin(v.yaw || 0), fz = -Math.cos(v.yaw || 0);
    const cosH = (fx * dx + fz * dz) / lenH;
    const halfH = Math.atan(Math.tan(vFov / 2) * aspect);
    offH = cosH < Math.cos(halfH) - 1e-9;
  }
  const elev = Math.atan2(dy * gravDir, lenH);
  const pitch = v.pitch || 0;
  const offV = elev < pitch - vFov / 2 || elev > pitch + vFov / 2;
  return offH || offV;
}
// F-GAME-97: the approach dynamics, named. COMMITTED LINE: while a
// monster hunts an engaged/aggro fight, its aim cell is a commit
// target captured from the fox's cell and held — re-captured only
// when the fox has moved COMMIT_RECAPTURE_CELLS from the captured
// cell, when COMMIT_TICKS expire, or at close range (<= 2 cells,
// where it re-captures every tick: direct aim as shipped). STALKER'S
// PAUSE: a stalker, once per engagement, plants for
// STALK_PAUSE_TICKS when its distance to the fox first enters the
// [MIN, MAX] mid-range band, then closes on its committed line.
// Neither dynamic ever raises a desired velocity: the commit only
// chooses WHICH cell is aimed at, and the pause only ever sets pace 0.
export const COMMIT_TICKS = 8;
export const COMMIT_RECAPTURE_CELLS = 2;
export const STALK_PAUSE_TICKS = 3;
export const STALK_PAUSE_MIN_CELLS = 5;
export const STALK_PAUSE_MAX_CELLS = 8;

// EE 1037 (item 3): the Shadow's phase, from its wounds alone —
// phase 1 unwounded-ish (hp 21–30), phase 2 at hp <= 20 (it learns
// the rush), phase 3 at hp <= 10 (shorter tells, shorter mercy).
// F-GAME-61: the thresholds are the thirds of its depth (hp 30).
export function guardianPhase(m) {
  if (!m || m.kind !== "guardian") return 0;
  return m.hp <= 10 ? 3 : m.hp <= 20 ? 2 : 1;
}

// EE 1037 (item 3): what a strike against the Shadow is WORTH, in
// hit points of damage — the Heart gate, pure so the suite pins it
// and the view quotes it. Exposed Heart: the weapon's damage, +1
// for a charged blow (item 4). Shuttered Heart: a charged blow
// cracks the shutter for 1; anything else glances — 0. Non-guardian
// things are not gated: the weapon's damage stands.

// ---------- Attempt 2 (A2-MONSTER): the fight clock ---------------------
// Will (Play 1): "monster fights are no fun — write RPG-style actions
// for the enemies that apply on timer ticks, have them morph and grow
// more dangerous." The fight clock lives here, in subspace, beside
// the hunt: while a thing is ENGAGED (or aggroed) with the fox in its
// realm, its fight ticks accrue; on its action interval it performs
// the next action in its kind's repertoire (a deterministic cycle —
// every client reads the same fight); at its kind's thresholds it
// MORPHS — a visible stage change the view renders larger and hotter
// — and grows more dangerous: action damage rises with the stage,
// the action interval shortens, and at the final stage its pursuit
// gains a step. The wisp is exempt from all of it: it cannot hurt
// you, learns no actions, and never morphs. The husk never summons
// and never calls a pack — it is solitary (Item #6) — and no kind
// summons here at all: a struck glimmer's pack already answers
// through the strike share, and a second caller would double it.
export const FIGHT_STAGE_TICKS = {
  surface: [4, 14], // F-GROK-9: Glimmer: Kindled at 4, Unbound at 14 (was 10/24 — a fought glimmer died at about tick 7, before Kindled could ever show)
  husk: [12, 28],    // Cinder Husk: Cracked at 12, Molten at 28 — slower, like its pace
  flicker: [5, 15],  // THE FLICKER: Stirred at 5, Alight at 15 — it kindles fast; it is all tempo
  bracehold: [8, 20], // THE BRACEHOLD: Rooted at 8, Entrenched at 20 — slower to kindle than a flicker, faster than a husk
  undercut: [4, 14],   // THE UNDERCUT: Carved at 4, Hollowed at 14 — the surface baseline; its escalation is the shared pack clock, not a slower private kindling
  stratum: [8, 20], // THE STRATUM: Layered at 8, Faulted at 20 — the bracehold's slower kindling; a strata thing deepens slowly
  thicket: [6, 16], // THE THICKET: Shaded at 6, Canopied at 16 — between the glimmer's quick kindling and the bracehold's slow deepening; its escalation is the pack in the canopy
  withe: [7, 18], // THE WITHE: Loosed at 7, Fallen at 18 — between the thicket's kindling and the bracehold's slow deepening; its escalation is tempo, not bulk
  bloom: [9, 22], // THE BLOOM: Bloomed at 9, Overblown at 22 — between the bracehold's deepening and the guardian's waking; a lush thing kindles slowly
  reach: [7, 17], // THE REACH: Level at 7, Crossed at 17 — between the thicket's kindling and the withe's falling; a level thing kindles at a measured pace
  pale: [6, 18], // THE PALE: Shaled at 6, Bared at 18 — the thicket's first tick at a slower second deepening; a dusting kindles as the light works on it
  pillar: [10, 20], // THE PILLAR: Posted at 10, Pillared at 20 — the last unused pair in the grain; a posted thing kindles slowly, like a guard waking in stages
  mesa: [8, 18], // THE MESA: Stepped at 8, Tabled at 18 — no new tick value: the terrace first tick of bracehold/stratum at the withe/pale second deepening; a stepped thing kindles like the terrace it is
  moss: [9, 20], // THE MOSS: Spreading at 9, Smothering at 20 — no new tick value: the bloom's lush-slow first tick at the planted second deepening; a moss thing kindles slowly under the shade
  bouncer: [6, 18], // THE BOUNCER: Sprung at 6, Loose at 18 — the pale's tick pair on a timing monster; it kindles on the hang's clock, not the ground's
  smallone: [5, 15], // THE SMALL ONE: Startled at 5, Scattered at 15 — the flicker's tick pair on the roster's mercy lesson; he startles early and scatters fast
  guardian: [10, 24], // Keeper: Woken at 10, Heart-Bared at 24
  wisp: [],
};
export const FIGHT_STAGE_NAMES = {
  surface: ["Glimpse-true", "Kindled", "Unbound"],
  husk: ["Banked", "Cracked", "Molten"],
  flicker: ["Still", "Stirred", "Alight"],
  bracehold: ["Settled", "Rooted", "Entrenched"],
  undercut: ["Scored", "Carved", "Hollowed"],
  stratum: ["Layered", "Faulted", "Sheer"],
  thicket: ["Shaded", "Canopied", "Crowned"],
  withe: ["Hung", "Loosed", "Fallen"],
  bloom: ["Budded", "Bloomed", "Overblown"],
  reach: ["Flat", "Level", "Crossed"],
  pale: ["Dusted", "Shaled", "Bared"],
  pillar: ["Flagged", "Posted", "Pillared"],
  mesa: ["Sanded", "Stepped", "Tabled"],
  moss: ["Creeping", "Spreading", "Smothering"],
  bouncer: ["Crouched", "Sprung", "Loose"],
  smallone: ["Huddled", "Startled", "Scattered"],
  guardian: ["Keeper", "Woken", "Heart-Bared"],
  wisp: ["Pale"],
};
export const MONSTER_ACTIONS = {
  surface: ["lunge", "spit", "guard"],
  husk: ["spit", "lunge", "brace"],
  flicker: ["lunge", "spit", "guard"], // THE FLICKER: the surface set — no new verbs
  bracehold: ["brace", "spit", "lunge"], // THE BRACEHOLD: brace first — its identity verb leads the cycle; all three verbs already exist
  undercut: ["spit", "guard", "lunge"], // THE UNDERCUT: spit first — its identity verb leads the cycle; all three verbs already exist
  stratum: ["guard", "lunge", "spit"], // THE STRATUM: guard first — its identity verb leads the cycle; all three verbs already exist
  thicket: ["guard", "spit", "lunge"], // THE THICKET: guard first, spit second — the last unused generic sequence; all three verbs already exist
  withe: ["lunge", "guard", "spit"], // THE WITHE: lunge first, guard second — the only unused lunge-led generic sequence; all three verbs already exist
  bloom: ["spit", "lunge", "guard"], // THE BLOOM: spit first, guard last — the last unused brace-free generic sequence; it opens at range and closes covered; all three verbs already exist
  reach: ["lunge", "spit", "guard"], // THE REACH: lunge first, spit second — the surface/flicker cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its role and its range, not its cycle; all three verbs already exist
  pale: ["spit", "lunge", "guard"], // THE PALE: spit first, guard last — the bloom's cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its light and its thinness, not its cycle; all three verbs already exist
  pillar: ["guard", "lunge", "spit"], // THE PILLAR: guard first, spit last — the stratum's cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its post and its visibility, not its cycle; all three verbs already exist
  mesa: ["guard", "lunge", "spit"], // THE MESA: guard first, spit last — the stratum/pillar cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its thinness, its range and its glimpses, not its cycle; all three verbs already exist
  moss: ["lunge", "guard", "spit"], // THE MOSS: lunge first, guard second, spit last — the withe's cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its posting and its texture, not its cycle; all three verbs already exist
  bouncer: ["lunge", "spit", "guard"], // THE BOUNCER: lunge first, spit second — the surface/flicker cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its bounce, not its cycle; all three verbs already exist
  smallone: ["lunge", "spit", "guard"], // THE SMALL ONE: lunge first, spit second — the surface/flicker/bouncer cycle reused (reuse is the cast's own precedent); he answers only when struck, but he does answer; all three verbs already exist
  guardian: ["shadow-spit", "roar"],
  wisp: [],
};
export const FIGHT_ACTION_BASE_TICKS = { surface: 5, husk: 7, guardian: 6, wisp: 0, flicker: 5, bracehold: 6, undercut: 5, stratum: 6, thicket: 5, withe: 6, bloom: 6, reach: 5, pale: 6, pillar: 6, mesa: 6, moss: 6, bouncer: 5, smallone: 5 };
export const RECOIL_TICKS = 2; // a landed strike flinches the thing for two ticks
// M2 row 95 (EE 3007, DESIGN-M2-TIME-ee2972 §2.9, PIN-M2-95-1) — DERIVED:
// the death band holds, then releases. The two spatial gates stay EXACTLY
// as EE 1998 fixed them (game3.js stepFightEvents, D1/D2: byte-unchanged
// verdicts); what they police gains a DURATION. When the fight clock
// (_fightTick) emits a lunge / spit / shadow-spit that will land — damage
// above zero, inside the action's own range and arc, the very events the
// view's two gates then judge — the monster's deathBandTicks is set to
// DEATH_BAND_TICKS and counts down on the same fight clock beside
// recoilTicks / aggroTicks, so the band's state is a state with a lifetime
// the clock can read (the monster record, the state surface), not an
// instantaneous predicate re-derived per event. The view's gates
// (game3.js stepFightEvents) are NOT touched and no verdict ever consults it.
export const DEATH_BAND_TICKS = 6; // DERIVED: fight-clock ticks the band stays held after a qualifying event
export function deathBandHolds(ticks) { return (ticks || 0) > 0; }
export function deathBandStep(ticks) { return Math.max(0, (ticks || 0) - 1); } // one fight-clock tick: counts down, releases at 0
export function deathBandNote(m) { m.deathBandTicks = DEATH_BAND_TICKS; return m.deathBandTicks; } // a qualifying event holds the band afresh
// F-GAME-95 (EE 1610): the strike-APPLIED animation — a landed strike's
// visible reaction on the monster itself, distinct from the fox's swing
// (F-GAME-83) and from the 2-tick physics-adjacent recoil above. It is
// VISUAL ONLY: strikeFlinchTicks is a timer the view reads to pose the
// mesh (offset away from the fox, a tilt, a scale pulse); no movement,
// velocity, accel, or position code reads it, ever. Timed in ticks,
// decaying linearly back to rest as the timer counts down.
export const STRIKE_FLINCH_TICKS = 12; // the reaction lasts twelve ticks
export const STRIKE_FLINCH_OFFSET = 0.38; // mesh offset at full flinch (world units, away from the fox)
export const STRIKE_FLINCH_TILT_RAD = 0.30; // mesh tilt at full flinch (radians)
export const STRIKE_FLINCH_PULSE = 0.16; // mesh scale pulse at full flinch (fraction over rest scale)
export const STRIKE_FLINCH_BOSS_FACTOR = 0.5; // the guardian (boss) reacts at half magnitude — it is 1.7x scale and rooted; the reaction still reads
export function strikeFlinchPose(flinchTicks, kind) {
  const t = Math.max(0, Math.min(STRIKE_FLINCH_TICKS, flinchTicks || 0));
  const frac = t / STRIKE_FLINCH_TICKS;
  const f = kind === "guardian" ? STRIKE_FLINCH_BOSS_FACTOR : 1;
  return { active: t > 0, frac, offset: STRIKE_FLINCH_OFFSET * frac * f, tilt: STRIKE_FLINCH_TILT_RAD * frac * f, scalePulse: 1 + STRIKE_FLINCH_PULSE * frac * f };
}
// M2 row 43 (EE 3007, DESIGN-M2-TIME-ee2972 §2.6, PIN-M2-43-1) — DERIVED:
// the river keeps cueing while you wade. The entry-edge latch above stays
// the FIRST cue, unchanged; the row's mechanism is the wading state that
// follows it. wadePulseAt(enteredAt, now) is the pulse index on a fixed
// cadence (index 0 is the entry itself); each new index while the fox
// stands in the channel re-fires the cue's ripple. The cue carries a
// STRENGTH — set to 1 by a pulse and stepped down on every 120 ms
// thermalTick by THERMAL_COOL_PER_TICK, exactly as melt warmth cools —
// so between pulses it ebbs, and after the fox leaves the river it COOLS
// OUT instead of ending with the toast. No pin and no step here cites the
// toast duration: the generic toast timer is not this row's mechanism.
export const WADE_PULSE_MS = 960; // DERIVED: 8 thermalTicks (120 ms each) between wade pulses
export function wadePulseAt(enteredAt, now) {
  if (!(Number.isFinite(enteredAt) && Number.isFinite(now)) || now < enteredAt) return 0;
  return Math.floor((now - enteredAt) / WADE_PULSE_MS);
}
export function newWashCue() { return { strength: 0, pulses: 0, lastIndex: 0, enteredAt: null }; }
// entry edge: the first cue's ripple; the wade clock starts
export function washCueEnter(cue, now) { cue.enteredAt = now; cue.lastIndex = 0; cue.strength = 1; cue.pulses += 1; return cue; }
// one wading frame: a pulse fires when the cadence index has advanced; returns true when it did
export function washCueWade(cue, now) {
  if (cue.enteredAt === null) return false;
  const k = wadePulseAt(cue.enteredAt, now);
  if (k <= cue.lastIndex) return false;
  cue.lastIndex = k; cue.strength = 1; cue.pulses += 1; return true;
}
// the fox has left the channel: the wade clock stops, the strength is left to cool
export function washCueLeave(cue) { cue.enteredAt = null; return cue; }
// one thermalTick of cooling (wading or not): the shipped melt-warmth step
export function washCueTick(cue) { cue.strength = Math.max(0, cue.strength - THERMAL_COOL_PER_TICK); return cue.strength; }
export function monsterFightStage(kind, fightTicks) {
  const th = FIGHT_STAGE_TICKS[kind] || [];
  let s = 0;
  for (const t of th) if ((fightTicks || 0) >= t) s++;
  return s;
}
export function monsterActionDamage(m, base) {
  const stage = typeof m === "object" && m ? (m.fightStage || 0) : 0;
  return base + stage; // the morph is the menace: every stage lands harder
}
// F-GAME-135: falling damage. DERIVED numbers (4 blocks free, then
// 1 hp per 3 blocks of descent) for Will's correction at played verdict.
export function fallDamageFor(descent) {
  if (!Number.isFinite(descent) || descent <= 4) return 0;
  return Math.floor((descent - 4) / 3);
}
export function monsterActionInterval(kind, stage, hitsTaken = 0) {
  const b = FIGHT_ACTION_BASE_TICKS[kind] || 0;
  if (!b) return 0;
  // F-GAME-96: each landed hit taken shortens the wait by a tick,
  // capped at AGGRESSION_MAX_HITS and floored at the shipped 3.
  return Math.max(3, b - (stage || 0) - Math.min(AGGRESSION_MAX_HITS, Math.max(0, hitsTaken || 0)));
}
// Low-HP white-out (Play 1): below a quarter of full health the
// screen starts to go white, deepening as the fox fades. Pure, so
// the suite pins the curve the view (syncHud) renders verbatim.
export const LOW_HP_FRAC = 0.25;
export function lowHpWhite(hp, maxHp) {
  if (!maxHp || maxHp <= 0) return { on: false, opacity: 0 };
  const frac = Math.max(0, hp) / maxHp;
  if (frac >= LOW_HP_FRAC) return { on: false, opacity: 0 };
  const k = (LOW_HP_FRAC - frac) / LOW_HP_FRAC; // 0 at the threshold, 1 at empty
  return { on: true, opacity: Math.min(0.88, k * 0.88) };
}


// ---------- F-GAME-94: monster HP bars ---------------------------------
// Will (EE 1610): "include hp bars on monster and boss fights, so
// the user knows how many hits remain." The fox's own HP idiom is
// hearts in #00d9ff (full) over #14406e (empty) plus a numeric
// "HP X / Y" (page3.html #hearts/#hpnum, game3.js syncHud) — the
// monster bar follows it exactly: one segment per hit point, a
// filled segment in the hearts' cyan, an empty segment in the
// hearts' deep blue, so the segment count IS the hits-remaining
// count for a damage-1 blow (the bare paw, the Small Sword at this
// head) and a damage-2 blow (the Star Lance) visibly removes two
// segments at once. monsterHpBar also reports hitsRemaining for a
// named weapon damage: ceil(hp / damage).
// SHOW RULE (pinned): a bar exists only while its monster is in a
// fight — alive AND (engaged OR aggroed). A landed strike sets both
// (strikeMonster), so first damage always raises the bar; the
// training wisp never engages, so its bar instead stands once it
// has taken damage (hp < maxHp) — it is the learning target. The
// bar CLEARS on death (alive false) and on disengage: _disengage
// clears engaged, and once the aggro grudge also cools the fight
// state is gone and the helper returns null again.
// PROMINENCE RULE (pinned): the boss (guardian) bar is exactly
// twice the normal bar's width and height in world units, rides
// higher over the larger mesh, AND is mirrored by a HUD-anchored
// boss bar in the view (#bossbar) — a normal monster gets neither
// the size nor the HUD mirror.
export const MONSTER_HP_BAR = {
  width: 1.7, height: 0.24, yOffset: 2.2,
  bossWidth: 3.4, bossHeight: 0.48, bossYOffset: 3.8,
  fillColor: "#00d9ff", emptyColor: "#14406e",
};
export function monsterMaxHp(kind) {
  return kind === "guardian" ? 30 : kind === "husk" ? 4 : kind === "bracehold" ? 4 : kind === "undercut" ? 3 : kind === "stratum" ? 3 : kind === "thicket" ? 3 : kind === "moss" ? 3 : kind === "withe" ? 3 : kind === "bloom" ? 3 : kind === "reach" ? 3 : kind === "pillar" ? 3 : kind === "smallone" ? 2 : kind === "bouncer" ? 2 : kind === "mesa" ? 2 : kind === "pale" ? 2 : kind === "surface" ? 3 : kind === "flicker" ? 2 : 2;
}
export function monsterHpBar(m, damage = 1) {
  if (!m || !m.alive) return null;
  const maxHp = m.maxHp ?? monsterMaxHp(m.kind);
  if (!maxHp || maxHp <= 0) return null;
  const hp = Math.max(0, Math.min(maxHp, m.hp ?? maxHp));
  const fighting = !!(m.engaged || m.aggro || (m.kind === "wisp" && hp < maxHp));
  if (!fighting) return null;
  const dmg = Math.max(1, damage || 1);
  const boss = m.kind === "guardian";
  const B = MONSTER_HP_BAR;
  return {
    kind: m.kind, boss, hp, maxHp, frac: hp / maxHp,
    segments: Array.from({ length: maxHp }, (_, i) => i < hp),
    hitsRemaining: Math.ceil(hp / dmg), damage: dmg,
    width: boss ? B.bossWidth : B.width,
    height: boss ? B.bossHeight : B.height,
    yOffset: boss ? B.bossYOffset : B.yOffset,
  };
}

// BOSS-IMMUNITY-BEGIN
// BOSS-IMMUNITY (EE 3051) — Will (played EE 3046, verbatim): "first
// boss was annoying, not difficult - don't make him immune for long
// periods of time". Measured on demo326 (DESIGN-BOSS-IMMUNITY-ee3051):
// the Heart was shuttered in EVERY state but `exposed` — 62 % of the
// reference fight, windows up to 5 ticks, and the stalk unbounded (a
// fox 3 cells off waited forever). The wheel is unchanged (every tick
// count, his hp, his attacks); only the GATE moves. The shutter now
// closes on his armoured beats alone, each telegraphed:
//   slam            — 1 tick, after the rear (telegraph)
//   wind + rush     — the crouch, then the first
//                     GUARDIAN_RUSH_SHUTTER_TICKS ticks of the charge
//                     (<= 3 ticks together); a longer rush opens
//   guard           — asleep at his post (pre-engagement, as shipped)
//   patrol          — SHUTTERED (EE 3125 rebase decision): GUARDIAN-DORMANCY
//                     (EE 3049) struck `guard` for `patrol` — patrol is the
//                     successor pre-engagement state (the boss record is born
//                     in it, returns to it when the fox leaves, and wakes to
//                     `stalk` at dist <= 6), so it carries guard's shutter.
//                     The MR's own interplay note named this exact case: a
//                     dormancy state not named `guard` must be added to the
//                     shuttered list, or the default-open branch would leave
//                     the pre-engagement Heart open. No in-fight window is
//                     created: the fight begins at the patrol -> stalk wake.
// Stalk and telegraph are OPEN, guarded: the weapon's damage lands;
// the charged +1 stays the exposure's prize. Bounds (DERIVED):
// no immune interval over GUARDIAN_IMMUNE_MAX_TICKS, total immune
// share of the reference fight at most GUARDIAN_IMMUNE_SHARE_MAX.
export const GUARDIAN_IMMUNE_MAX_TICKS = 3; // 3 x MONSTER_TICK_MS = 1950 ms — never longer than one exposure
export const GUARDIAN_IMMUNE_SHARE_MAX = 0.40;
export const GUARDIAN_RUSH_SHUTTER_TICKS = 2; // rush samples b.t 0 and 1 are shuttered; wind (1) + 2 = 3
export function guardianShuttered(m) {
  if (!m || m.kind !== "guardian") return false;
  const b = m.boss;
  if (!b) return true; // never ticked: asleep at his post, as shipped
  if (b.state === "guard" || b.state === "patrol" || b.state === "slam" || b.state === "wind") return true;
  if (b.state === "rush") return (b.t || 0) < GUARDIAN_RUSH_SHUTTER_TICKS;
  return false; // stalk, telegraph, exposed
}
export function guardianStrikeDamage(m, opts = {}) {
  const base = opts.damage ?? 1;
  if (!m || m.kind !== "guardian") return base;
  const exposed = !!(m.boss && m.boss.state === "exposed");
  if (exposed) return base + (opts.charged ? 1 : 0);
  if (guardianShuttered(m)) return opts.charged ? 1 : 0;
  return base; // BOSS-IMMUNITY (EE 3051): open, guarded — the weapon lands; no charge bonus
}
// BOSS-IMMUNITY-END

// Inside The Unexpected Hall: within the footprint AND down in
// the hall's own air. The hill above the hall shares the
// footprint (its surface stands at 20-24, far above the ceiling
// line) — standing on the hill is not inside; standing on the
// hall floor is, and so is standing flipped against the ceiling's
// underside, still below ceilY. The lower bound keeps the void
// below the world (the safety-net fall) from counting as inside.
// x, z are world positions; y is the fox's feet height.
export function inTheHall(x, y, z) {
  return inDungeon(Math.floor(x), Math.floor(z)) &&
    y < DUNGEON.ceilY && y > DUNGEON.floorY - 2;
}

// The toggle rule, pure so the suite can pin it: Fox Vision can
// only be switched ON inside the Hall. Switching off is always
// allowed — a sense you cannot put down would be a trap. An ON
// press outside the Hall is a quiet non-response: nothing changes.
export function foxVisionToggle(on, insideHall) {
  if (on) return false;
  return !!insideHall;
}

// Does Fox Vision reveal this familiar to a fox standing at Life
// cell (pcx, pcy)? Range only — phase is the whole point: the
// Vision sees a familiar in EVERY phase, which is what "night
// vision of all familiars" means. The dead are not revealed;
// they are already only a scar and a memory.
// ---------- Joy's station (F-GAME-62) --------------------------------------
// Will (EE 1427 playtest, verbatim): "joy hides / doesn't stay in
// view". Joy is a companion light meant to be seen (EE 995, item 8:
// "Joy should be present, visually"), but stepJoy stationed her
// BEHIND the fox (back 1.15, side 0.95, up 2.35): with forward =
// (-sin yaw, -cos yaw) and right = (cos yaw, -sin yaw) — the code's
// own convention (cf. riftEnd's dirx/dirz) — that anchor sits in the
// camera's blind spot, and every turn re-anchored her behind the
// new facing. The anchor geometry was the whole defect; she was
// never visibility-flagged off.
//
// Her new station is the front-quarter: AHEAD of the fox and to the
// same (right) side, at her unchanged hovering height. The numbers
// are forced by the real camera rig (game3.js: PerspectiveCamera
// vertical FOV 74 deg, half-angle 37 deg; eye at pos.y + 1.62;
// standing pitch -0.05 rad): the anchor's perpendicular offset from
// the view axis can never fall below ~1.24 blocks (side 0.95 across,
// up 2.35 - 1.62 = 0.73 above the eye), so a forward reach of 1.35
// would still sit 43.4 deg off axis at rest — outside the cone. At
// ahead 2.8 the rest angle is 25.0 deg, and the movement sims in
// test3.mjs (run at 6.8 blocks/s; full turns at 1.5 rad/s, bob
// included) stay inside the cone with margin. Side and up are the
// original station's values, unchanged: only the forward sign and
// reach moved, and the follow rate below.
//
// The follow keeps stepJoy's exponential law, k = 1 - exp(-rate*dt),
// stiffened from 3.2 to JOY_FOLLOW_RATE: at 3.2 the run steady-state
// lag (speed / rate = 6.8 / 3.2 = 2.13 blocks) trails her back out
// of the cone (run sim worst 61.7 deg at the new station); at 10 the
// lag is 0.68 blocks and every sim stays <= 32.5 deg.
export const JOY_ANCHOR_AHEAD = 2.8; // blocks ahead of the fox (was: 1.15 BEHIND)
export const JOY_ANCHOR_SIDE = 0.95; // blocks to his right (unchanged)
export const JOY_ANCHOR_UP = 2.35; // blocks above his feet (unchanged hovering height)
export const JOY_FOLLOW_RATE = 10; // exponential chase rate, 1/s (was 3.2)

// Joy's anchor point for a fox at pos facing yaw — pure so the
// suite can pin it (the foxVisionToggle idiom). The sin(now/340)
// bob is NOT here; stepJoy adds it to the returned y.
// ---------- Joy's waypoint lean (F-GAME-72) ----------------------------------
// Will (EE 1522 playtest, verbatim): "Joy should subtly guide the user
// toward the waypoint". Her anchor is computed exactly as F-GAME-62
// ships it (joyAnchor), then its horizontal offset is rotated toward
// the waypoint's bearing by JOY_WAYPOINT_LEAN of the angular gap —
// a lean, never a pointing: the offset's length and height are
// preserved, and the result is clamped to JOY_GUIDE_MAX_OFF_AXIS_RAD
// from the fox's forward axis, inside the F-GAME-62 cone (rest angle
// 25.0 deg of the 37 deg half-cone; the clamp keeps the guided
// anchor at ~32.8 deg worst). With no waypoint, the anchor passes
// through value-for-value unchanged.
export const JOY_WAYPOINT_LEAN = 0.35;
export const JOY_GUIDE_MAX_OFF_AXIS_RAD = 0.52; // ~29.8 deg in the xz-plane
export function joyGuidedAnchor(anchor, pos, yaw, waypoint) {
  if (!waypoint) return { x: anchor.x, y: anchor.y, z: anchor.z };
  const ox = anchor.x - pos.x, oz = anchor.z - pos.z;
  const len = Math.hypot(ox, oz);
  if (!(len > 0)) return { x: anchor.x, y: anchor.y, z: anchor.z };
  const fx = -Math.sin(yaw), fz = -Math.cos(yaw);
  const rx0 = Math.cos(yaw), rz0 = -Math.sin(yaw); // the right vector
  // Angle of a vector from the forward axis, toward the right.
  const rel = (vx, vz) => Math.atan2(vx * rx0 + vz * rz0, vx * fx + vz * fz);
  const aOff = rel(ox, oz);
  const wx = waypoint.x - pos.x, wz = waypoint.z - pos.z;
  if (!(Math.hypot(wx, wz) > 0)) return { x: anchor.x, y: anchor.y, z: anchor.z };
  const aWp = rel(wx, wz);
  let d = aWp - aOff;
  while (d > Math.PI) d -= Math.PI * 2;
  while (d < -Math.PI) d += Math.PI * 2;
  let aNew = aOff + d * JOY_WAYPOINT_LEAN;
  aNew = Math.max(-JOY_GUIDE_MAX_OFF_AXIS_RAD, Math.min(JOY_GUIDE_MAX_OFF_AXIS_RAD, aNew));
  // Offset world direction: forward rotated by aNew toward the right.
  const rx = Math.cos(yaw), rz = -Math.sin(yaw);
  const dx = fx * Math.cos(aNew) + rx * Math.sin(aNew);
  const dz = fz * Math.cos(aNew) + rz * Math.sin(aNew);
  return { x: pos.x + dx * len, y: anchor.y, z: pos.z + dz * len };
}

// ---------- Joy's talk-pulse (F-GAME-67) -------------------------------------
// Will (EE 1522 playtest, verbatim): "Joy should pulse when she talks
// - an emergent property of the voice stream". The pulse is a pure
// function of the PLAYING beat's own stream position: the narration
// element's currentTime against its duration (game3.js stepJoy reads
// narration.speaking, the real Audio element). The envelope is the
// stream's own shape: a phrase swell (sin over the beat's progress)
// carrying a syllabic ripple whose phase is locked to currentTime —
// pause the stream and the pulse freezes with it; it is not a
// wall-clock metronome. No stream position (idle, or a beat with no
// duration yet) means no pulse: exactly 0.
export const JOY_TALK_PULSE_MAX = 0.45; // scale swell at envelope peak
export function joyTalkPulse(currentTime, duration) {
  if (!(duration > 0) || !(currentTime > 0)) return 0;
  const t = Math.min(currentTime, duration);
  const phrase = Math.sin((t / duration) * Math.PI);
  const syll = 0.5 + 0.5 * Math.sin(t * 23.0) * Math.sin(t * 8.3 + 1.7);
  const v = phrase * (0.35 + 0.65 * syll);
  return Math.max(0, Math.min(1, v));
}

// ---------- the breakthrough popup cap (F-GAME-71) ---------------------------
// Will (EE 1522 playtest, verbatim): "\"broken through - for good\" only
// show this effect twice per game session". The shaping strike's
// breakthrough popup (game3.js) may SHOW at most this many times per
// game session; the break itself, its yield, and every other feedback
// are uncapped. A game session is one load of the game: game3.js
// keeps the shown-count in a module-level counter, the same scoping
// idiom as its other per-session state (e.g. collectBeaten, "played
// this session"), so a fresh load resets the allowance by
// construction. Pure predicate, pinned by the suite.
export const BREAKTHROUGH_POPUP_CAP = 2;
export function breakthroughPopupAllowed(shownCount) {
  return (shownCount || 0) < BREAKTHROUGH_POPUP_CAP;
}

export function joyAnchor(pos, yaw) {
  const sx = Math.sin(yaw), cz = Math.cos(yaw);
  return {
    x: pos.x - sx * JOY_ANCHOR_AHEAD + cz * JOY_ANCHOR_SIDE,
    y: pos.y + JOY_ANCHOR_UP,
    z: pos.z - cz * JOY_ANCHOR_AHEAD - sx * JOY_ANCHOR_SIDE,
  };
}

export function foxVisionReveals(m, pcx, pcy) {
  if (!m || !m.alive) return false;
  const dx = m.gx - pcx, dy = m.gy - pcy;
  return dx * dx + dy * dy <= FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS;
}

// F-GAME-69 (EE 1531): the Small Sword's damage rises 1 -> 2 — a real
// step up from the bare paw (damage 1). The Star Lance keeps its own
// distinction, read from this same table and the view: its reach is
// 7.5 blocks against the sword's 5.2, and its swing renders at 1.5x
// scale in the fox's hand (game3.js showSwing). Damage parity at 2
// does not collapse the Lance: it is the longer arm, found deeper in
// Nova Prime's spawn scroll, and the guardian's shuttered-Heart gate
// (guardianStrikeDamage) answers both weapons by the same rule.

// ---------- things placed in the world: a weapon, three charms --------
// Feedback #9: a real weapon beyond the bare strike, and powerups
// with visible effects, placed so a first session meets both. The
// Star Lance waits in Nova Prime's spawn scroll, in plain sight of
// Arrival; the charms sit one per place a first session visits.
// Placement is deterministic (seed hashes), like everything else.

export const ITEM_DEFS = {
  sword: {
    kind: "sword", name: "the Small Sword", weapon: true,
    range: 5.2, damage: 2,
    blurb: "a small sword, bright and ready — it reaches a little farther than your bare paw",
    use: "A weapon. Swung, it hits for 2 at 5.2 blocks — two landed swings fell a glimmer.",
  },
  lance: {
    kind: "lance", name: "the Star Lance", weapon: true,
    range: 7.5, damage: 2,
    blurb: "it reaches farther and hits harder",
    use: "A weapon. Swung, it hits for 2 at 7.5 blocks — two landed swings fell even a glimmer.",
  },
  swift: {
    kind: "swift", name: "the Swift Charm", weapon: false,
    blurb: "your stride lengthens — the meadow goes by quicker",
    use: "Worn, it works on its own — no key, no keeping: your stride is a third longer, everywhere.",
  },
  ward: {
    kind: "ward", name: "the Ward Charm", weapon: false,
    blurb: "it will turn one blow aside for you",
    use: "Worn, it works on its own: the next blow that would land on you is turned aside, once.",
  },
  bright: {
    kind: "bright", name: "the Bright Charm", weapon: false,
    blurb: "the glimpses last longer; the dark gives up its shapes sooner",
    use: "Worn, it works on its own: dark things hold their visible phase longer, so you see them coming.",
  },
};
// Where each item stands: {realmId, bx, bz} in block coords. The
// view computes the standing height; the hall charm sits on the
// barrow floor (fixed y handled there too).
export const ITEM_SPOTS = {
  sword: { realmId: "nova", bx: 11, bz: 10 },
  lance: { realmId: "nova", bx: 15, bz: 12 },
  bright: { realmId: "nova", bx: 24, bz: 6 },
  swift: { realmId: "ashfall", bx: 13, bz: 11 },
  ward: { realmId: "nova", bx: 52, bz: 35, y: DUNGEON.floorY + 1 },
};

// Crafting tables (EE ~1395): fixtures, not takeable items — they
// stand in the Workshop's arrival scroll (0,0), flanking Arrival,
// placed by genChunk on the generation path in the ITEM_SPOTS /
// muffin-spot idiom (a deterministic spot table, read by the view
// for the use interaction). Tables exist ONLY in the Workshop:
// every other realm's table list is empty by this table.
export const CRAFTING_TABLE_SPOTS = [
  { realmId: "workshop", bx: 5, bz: 8 },
  { realmId: "workshop", bx: 11, bz: 8 },
];
export function craftingTableSpotsFor(realmId) {
  return CRAFTING_TABLE_SPOTS.filter((t) => t.realmId === realmId)
    .map((t) => ({ ...t }));
}

// ---------- wg9: nature (F-GAME-9, WORLDGEO-DESIGN-EE1311 \u00a74/\u00a75) -------
// REPRESENTATION DECLARATION (wg9): the starstuff muffin is carried
// as a placed ITEM in the existing item idiom (Subspace.items, the
// same record shape as the Lance and the charms: {id, kind, realmId,
// bx, bz, y, taken}) \u2014 NOT as a new BLOCK id. No BLOCK id 19 exists.
// Eating is the one proposed interaction (design \u00a74.3): walking over
// a muffin takes it via pickupItem, restores MUFFIN_HEAL hp in the
// view, and the taking is ALSO inscribed as an AIR override at the
// muffin's ground cell (the existing override mechanism), so the
// consumed muffin never reappears in that visit's generated chunks.
export const MUFFIN_HEAL = 2;
export const MUFFIN_DEF = {
  kind: "muffin", name: "a starstuff muffin", weapon: false,
  blurb: "a small piece of subspace, baked \u2014 it smells faintly of galaxies",
  use: "Walk over it and it is eaten, restoring 2 HP, once.",
  heal: MUFFIN_HEAL,
};
// Meadow-mix realms (REALM_GEN mix === "meadow"): the gummy bears'
// only country, per design \u00a74.2's realm list.
export const GUMMY_REALMS = ["nova", "elven", "orchid", "delta", "willow", "plain"];
export const MUFFINS_PER_REALM = 3;
export const GUMMIES_PER_REALM = 2;

// ---------- deterministic kernels (JS fallbacks, bit-identical) --------

function scramble(h) {
  h = (h ^ (h << 13)) >>> 0;
  h = (h ^ (h >>> 17)) >>> 0;
  h = (h ^ (h << 5)) >>> 0;
  return h >>> 0;
}
function xorshift(s) {
  s = (s ^ (s << 13)) >>> 0;
  s = (s ^ (s >>> 17)) >>> 0;
  s = (s ^ (s << 5)) >>> 0;
  return s >>> 0;
}
const _enc = new TextEncoder();

export function hashStringJS(str) {
  let h = 2166136261 >>> 0;
  for (const b of _enc.encode(str)) {
    h = Math.imul(h ^ b, 16777619) >>> 0;
  }
  return scramble(h);
}
export function genFoamJS(seed, w, h) {
  let s = scramble((seed ^ 0x9e3779b9) >>> 0);
  if (s === 0) s = 0x2545f491;
  const out = new Array(w * h);
  for ( let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const i = y * w + x;
      if (x === 0 || y === 0 || x === w - 1 || y === h - 1) out[i] = "=";
      else {
        s = xorshift(s);
        out[i] = s % 100 < 30 ? "=" : " ";
      }
    }
  }
  return out.join("");
}
export function lifeStepJS(layer, w, h) {
  const out = new Uint8Array(w * h);
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      let n = 0;
      for (let dy = -1; dy <= 1; dy++) {
        for (let dx = -1; dx <= 1; dx++) {
          if (dx === 0 && dy === 0) continue;
          const nx = x + dx, ny = y + dy;
          if (nx >= 0 && ny >= 0 && nx < w && ny < h && layer[ny * w + nx]) n++;
        }
      }
      const alive = layer[y * w + x] !== 0;
      out[y * w + x] = alive ? (n === 2 || n === 3 ? 1 : 0) : n === 3 ? 1 : 0;
    }
  }
  return out;
}

export const kernels = {
  usingWasm: false,
  _ex: null,
  _mem: null,
  async init(wasmBytes) {
    if (wasmBytes) {
      try {
        const { instance } = await WebAssembly.instantiate(wasmBytes, {});
        this._ex = instance.exports;
        this._mem = this._ex.memory;
        this.usingWasm = true;
        return true;
      } catch (e) {
        this.usingWasm = false;
      }
    }
    return false;
  },
  _in(n) {
    return new Uint8Array(this._mem.buffer, this._ex.in_ptr(), n);
  },
  _out(n) {
    return new Uint8Array(this._mem.buffer, this._ex.out_ptr(), n);
  },
  hash(str) {
    if (this.usingWasm) {
      const bytes = _enc.encode(str);
      this._in(bytes.length).set(bytes);
      return this._ex.hash_bytes(bytes.length) >>> 0;
    }
    return hashStringJS(str);
  },
  foam(seed, w, h) {
    if (this.usingWasm) {
      this._ex.gen_foam(seed >>> 0, w, h);
      return String.fromCharCode(...this._out(w * h));
    }
    return genFoamJS(seed, w, h);
  },
  life(layer, w, h) {
    if (this.usingWasm) {
      this._in(layer.length).set(layer);
      this._ex.life_step(w, h);
      return new Uint8Array(this._out(w * h));
    }
    return lifeStepJS(layer, w, h);
  },
};

// ---------- small deterministic noise (terrain) --------------------------

// Lattice value noise over block coords, from the seed hash. Pure.
function latticeHash(seedStr, x, z) {
  return kernels.hash(`${seedStr}|${x},${z}`) / 4294967296;
}
function vnoise(seedStr, x, z, cell) {
  const gx = Math.floor(x / cell), gz = Math.floor(z / cell);
  const fx = x / cell - gx, fz = z / cell - gz;
  const sx = fx * fx * (3 - 2 * fx), sz = fz * fz * (3 - 2 * fz);
  const a = latticeHash(seedStr, gx, gz), b = latticeHash(seedStr, gx + 1, gz);
  const c = latticeHash(seedStr, gx, gz + 1), d = latticeHash(seedStr, gx + 1, gz + 1);
  return a + (b - a) * sx + (c - a) * sz + (a - b - c + d) * sx * sz;
}

// Surface height of a column, from the realm seed alone (Life never
// moves the ground itself — it grows features on it; see genChunk).
// EE 995 feedback (Will, 2026-11-26): "all of the worlds are
// identical — still using coordinates." Each realm now has its own
// landform language, not just its own noise seed: a terrain profile
// (mode + measures) read by heightAt, baseBlockAt and genChunk.
// Nova Prime and Ashfall Haven keep their exact historical formulas
// (their profiles encode them) — the played world does not move.
// P-5 (EE 1087 batch, Feature 5): one generation record per realm —
// REALM_GEN. Verticality (mode + measures), feature density and
// tree form, and the block-mix character, in ONE table keyed by
// realm identity, read by heightAt, baseBlockAt and genChunk. The
// measures below are the EE 995 values verbatim — Nova Prime and
// Ashfall Haven keep their exact historical formulas (their records
// encode them) and no realm's heights move; what P-5 adds is the
// record itself, the world-record scroll that carries it (the
// realmgen section below), and the organic dressing in baseBlockAt
// and genChunk. REALM_TERRAIN stays exported as REALM_GEN's
// verticality slice, so its existing readers never move.
export const REALM_GEN = {
  nova:      { mode: "roll",    base: 11, amp: 7,   amp2: 2.5, s1: 18, s2: 5, density: 0.011, trunk: 3, canopy: "oak",    mix: "meadow", lushT: 0.62, dryT: 0.66 },
  ashfall:   { mode: "ridge",   base: 9,  amp: 13,  amp2: 3,   s1: 18, s2: 5, density: 0.004, trunk: 3, canopy: "none",   mix: "strata", strataPeriod: 11 },
  "ni-knight": { mode: "terrace", base: 12, amp: 9, amp2: 2,   s1: 22, s2: 6, step: 3, density: 0.006, trunk: 0, canopy: "pillar", mix: "flags" },
  logos:     { mode: "terrace", base: 11, amp: 8,  amp2: 2,   s1: 30, s2: 8, step: 2, density: 0.004, trunk: 3, canopy: "none", mix: "sand" },
  elven:     { mode: "roll",    base: 11, amp: 6,  amp2: 2.5, s1: 16, s2: 5, density: 0.02,  trunk: 4, canopy: "oak",    mix: "meadow", lushT: 0.45, dryT: 0.66 },
  orchid:    { mode: "roll",    base: 11, amp: 3,  amp2: 1.5, s1: 20, s2: 6, density: 0.005, trunk: 3, canopy: "oak",    mix: "meadow", lushT: 0.75, dryT: 0.66 },
  halycon:   { mode: "roll",    base: 12, amp: 2,  amp2: 1,   s1: 34, s2: 10, density: 0,     trunk: 3, canopy: "none",   mix: "pale" },
  delta:     { mode: "channel", base: 11, amp: 6,  amp2: 2.5, s1: 18, s2: 5, density: 0.009, trunk: 3, canopy: "oak",    mix: "meadow", lushT: 0.62, dryT: 0.66 },
  willow:    { mode: "roll",    base: 11, amp: 8,  amp2: 3,   s1: 20, s2: 6, density: 0.011, trunk: 4, canopy: "willow", mix: "meadow", lushT: 0.55, dryT: 0.66 },
  plain:     { mode: "roll",    base: 12, amp: 1.2, amp2: 0.6, s1: 40, s2: 12, density: 0.003, trunk: 3, canopy: "oak",   mix: "meadow", lushT: 0.62, dryT: 0.80 },
  trust:     { mode: "ridge",   base: 8,  amp: 17,  amp2: 3.5, s1: 16, s2: 5, density: 0.004, trunk: 3, canopy: "none",   mix: "strata", strataPeriod: 9 },
  // The Workshop (EE ~1395): FLAT by record — amp/amp2 are 0, so the
  // roll formula yields one level floor (base) at every column; no
  // density, no canopy. baseBlockAt's workshop branch supplies the
  // single material; genChunk's guards keep every feature pass out.
  workshop:  { mode: "roll",    base: 14, amp: 0,   amp2: 0,   s1: 18, s2: 5, density: 0,     trunk: 0, canopy: "none",   mix: "flat" },
  // The Blade Guide (F-GAME-52): stepped, symmetric ground
  // (terrace, the family's stepped measures), bare — no canopy, no
  // tree density. Its population guards stand at the monster-seed
  // and muffin sites below.
  "blade-guide": { mode: "terrace", base: 12, amp: 9, amp2: 2, s1: 22, s2: 6, step: 3, density: 0, trunk: 0, canopy: "none", mix: "flags" },
  // The Jenny Codex (F-GAME-52): woven, stepped ground (terrace)
  // under its own seed — a meadow-canopied terrace in the family's
  // range; the world's general law populates it (it sleeps and
  // wakes, not a steward's audience).
  "jenny-codex": { mode: "terrace", base: 11, amp: 8, amp2: 2, s1: 24, s2: 7, step: 2, density: 0.005, trunk: 3, canopy: "oak", mix: "meadow", lushT: 0.58, dryT: 0.66 },
};
export function realmGenParams(realmId) {
  return REALM_GEN[realmId] || REALM_GEN.nova;
}
export const REALM_TERRAIN = Object.fromEntries(Object.entries(REALM_GEN)
  .map(([id, g]) => {
    const t = { mode: g.mode, base: g.base, amp: g.amp, amp2: g.amp2, s1: g.s1, s2: g.s2 };
    if (g.step) t.step = g.step;
    return [id, t];
  }));
export function terrainFor(realmId) {
  return REALM_TERRAIN[realmId] || REALM_TERRAIN.nova;
}
// A strata realm's shale bands: the period is the realm's recorded
// character (REALM_GEN.strataPeriod); the phase is derived from the
// realm's seed — except Ashfall's, whose bands are historical
// (period 11, rows 4–5) and pinned exactly where they always were.
// Trust Fall wore Ashfall's bands verbatim until P-5; its period 9
// and seed-derived phase are its own geology now.
export function strataBand(realmId, y) {
  const g = realmGenParams(realmId);
  const period = g.strataPeriod || 11;
  const phase = realmId === "ashfall" ? 4
    : kernels.hash(`${realmById(realmId).seed}|strata`) % period;
  const m = ((y % period) + period) % period;
  return m === phase || m === (phase + 1) % period;
}
// The two slow fields P-5's organic dressing reads (exported so
// the suite can pin the dressing against the fields themselves):
// the patch field (cell 26) that clusters the meadow mix and
// Halycon's dusting, and the cluster field (cell 17) that gathers
// the boulders. Pure functions of the realm's seed, as all
// generation inputs are.
export function patchField(realmId, x, z) {
  return vnoise(`${realmById(realmId).seed}|patch`, x, z, 26);
}
export function clusterField(realmId, x, z) {
  return vnoise(`${realmById(realmId).seed}|cluster`, x, z, 17);
}
// The worn path (nova, P-5): the walked way from the arrival pad
// to the Hall's shaft mouth, worn into the surface dress — a pure
// function of the two endpoints. Dress only: it never moves a
// height, and it stops at the dungeon's edge (the Hall's own
// ground is built, not worn).
export function hallPathWear(x, z) {
  if (inDungeon(x, z)) return false;
  const ax = ARRIVAL.nova.x, az = ARRIVAL.nova.z;
  const bx = DUNGEON.shaftX + 1, bz = DUNGEON.shaftZ + 1;
  const dx = bx - ax, dz = bz - az;
  const t = Math.max(0, Math.min(1,
    ((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz)));
  const px = ax + t * dx, pz = az + t * dz;
  return Math.hypot(x - px, z - pz) <= 1.6;
}
// Delta Wood's river: the same noise read by heightAt (which carves
// the channel) and baseBlockAt (which dresses its bed).
export function deltaRiver(realmId, x, z) {
  if (realmId !== "delta") return 0;
  const v = vnoise(`${realmById(realmId).seed}|river`, x, z, 26);
  if (v <= 0.60 || v >= 0.68) return 0;
  return Math.sin(((v - 0.60) / 0.08) * Math.PI); // 0 at the banks, 1 mid-stream
}
export function baseHeightAt(realmId, x, z) {
  const r = realmById(realmId);
  const t = terrainFor(realmId);
  const n1 = vnoise(`${r.seed}|h1`, x, z, t.s1);
  const n2 = vnoise(`${r.seed}|h2`, x, z, t.s2);
  let h;
  if (t.mode === "ridge") {
    // Sharper, more rugged: ridged noise.
    const ridge = 1 - Math.abs(2 * n1 - 1);
    h = Math.max(4, Math.floor(t.base + ridge * ridge * t.amp + n2 * t.amp2));
    // Ashfall's historical formula returned here — the Deep Stone
    // barrow below never raised Ashfall's ground. (Trust Fall,
    // the other ridge realm, is new: the barrow rule is the
    // generic one, as it is for every other realm.)
    if (realmId === "ashfall") return h;
  } else if (t.mode === "terrace") {
    h = t.base + Math.floor((n1 * t.amp + n2 * t.amp2) / t.step) * t.step;
  } else if (t.mode === "channel") {
    h = Math.floor(t.base + n1 * t.amp + n2 * t.amp2) -
      Math.round(3 * deltaRiver(realmId, x, z));
  } else {
    h = Math.floor(t.base + n1 * t.amp + n2 * t.amp2);
  }
  // The Deep Stone barrow: a raised hill over the dungeon footprint,
  // so the hall always has rock above its ceiling. (The Workshop is
  // flat by ruling — EE ~1395 — so the barrow never raises it.)
  if (realmId !== "workshop" &&
      x >= DUNGEON.x0 - 2 && x <= DUNGEON.x1 + 2 &&
      z >= DUNGEON.z0 - 2 && z <= DUNGEON.z1 + 2) {
    h += 7;
  }
  return h;
}

// ---------- wg8: the coordinate-keyed terrain layer (F-GAME-8) -------------
// WORLDGEO-DESIGN-EE1311 §3: REALM_GEN and the historical height
// formula above (now baseHeightAt) are NOT replaced — Nova's and
// Ashfall's formulas are pinned history. wg8 adds a layer derived
// purely from the realm's rift coordinate c = realmCoord(id), the
// same source wg7's palettes and the EE 1286 sky read:
//   coordSeed = "coord|" + c.join(".")
//   ampDelta(c)  = (c0+c1+c2) mod 3            in {0,1,2} blocks
//   cellDelta(c) = 22 + 4*((c6+c7+c8) mod 4)   in {22,26,30,34}
//   deltaH = round(ampDelta * (2*vnoise(coordSeed, x, z, cellDelta) - 1))
//   heightAt = baseHeightAt + deltaH
// Subtlety bound, by construction: |deltaH| <= 2 everywhere
// (ampDelta <= 2, |2*vnoise-1| <= 1); ampDelta is 0 for Nova,
// Ashfall, Trust, Elven and Orchid, so those realms' ground does
// not move at all; cellDelta >= 22 keeps the adjacent-column
// deltaH step <= 1. heightAt stays a pure function of
// (realmId, x, z): same state in, same blocks out.
// Exclusion zones — deltaH = 0 identically where:
//   (a) the Arrival pad, |x-8| <= 3 and |z-8| <= 3 (all realms);
//   (b) the Deep Stone dungeon footprint + 2 (the barrow zone);
//   (c) ITEM_SPOTS +-1 (the spot's own realm);
//   (d) standing tunnel/carve footprints and the transit pocket:
//       these are not visible to a pure (realmId, x, z) function,
//       and by construction they never read the unlayered value —
//       a tunnel end's floorY is recorded at craft time from the
//       stand paths, which read heightAt (the layered value), and
//       genChunk stamps the bore from that stored floorY; the
//       transit pocket scroll generates as the vault corridor
//       alone and never consults heightAt at all. So no bore
//       mouth's anchoring can disagree with the ground under it.
export function terrainAmpDelta(realmId) {
  const c = realmCoord(realmId) || realmCoord("nova");
  return (c[0] + c[1] + c[2]) % 3;
}
export function terrainCellDelta(realmId) {
  const c = realmCoord(realmId) || realmCoord("nova");
  return 22 + 4 * ((c[6] + c[7] + c[8]) % 4);
}
function deltaExcluded(realmId, x, z) {
  const a = ARRIVAL[realmId] || ARRIVAL.nova;
  if (Math.abs(x - a.x) <= 3 && Math.abs(z - a.z) <= 3) return true;
  if (x >= DUNGEON.x0 - 2 && x <= DUNGEON.x1 + 2 &&
      z >= DUNGEON.z0 - 2 && z <= DUNGEON.z1 + 2) return true;
  for (const s of Object.values(ITEM_SPOTS)) {
    if (s.realmId === realmId &&
        Math.abs(s.bx - x) <= 1 && Math.abs(s.bz - z) <= 1) return true;
  }
  return false;
}
export function deltaH(realmId, x, z) {
  const amp = terrainAmpDelta(realmId);
  if (amp === 0 || deltaExcluded(realmId, x, z)) return 0;
  const c = realmCoord(realmId) || realmCoord("nova");
  const v = vnoise("coord|" + c.join("."), x, z, terrainCellDelta(realmId));
  return Math.round(amp * (2 * v - 1));
}

// ---------- worldgen: large-scale mountains + caves (EE 2448) -----
// Worldgen item (Will, EE 2432: "levels need to include large scale
// caves and mountains"), designed EE 2447 (design-ee2447-worldgen).
// Composition rule (DERIVED, design §7.3): mountains are a heightAt-
// path layer — a sibling of wg8's deltaH, with the same exclusions;
// caves are a baseBlockAt-path carve — a sibling of dungeonBlockAt,
// in the tunnelBlockAt idiom (a pure overlay returning BLOCK.AIR for
// interior, null for no opinion). Heightfields cannot represent
// roofs, so caves never touch heightAt; cave fields read the LIFTED
// height, so a cave under a range uses the range's roof. Both layers
// are pure in (realmId, x, y, z): no Subspace state is read, so
// per-chunk determinism (world.js header) is preserved. No new BLOCK
// id; no new REALM_GEN fields (the layers derive from the realm seed
// + coordinate, like wg8 — the realmgen record stays byte-stable).

// Mountains: a low-frequency field (cell 112 — a range spans several
// chunks and reads at render distance) mapped through a smoothstep
// band to a lift of 0..+17. The band is wide (0.36 of the field's
// range) on purpose: vnoise's per-column gradient is at most
// 1.5/112, so the lift's per-column rise is at most
// 17 * 1.5 * (1.5/112) / 0.36 < 1 — the lift is slope-limited to at
// most +1 rise per column BY CONSTRUCTION everywhere, which is
// stronger than the design's designated-pass guarantee (§7.1): every
// contour of a range is a walkable pass under the realmRouteCheck
// rule (climb at most 1). Peaks land at base+17, i.e. y ~ 38-42 in
// the high realms, under the CEIL_Y=46 vault; heightAt additionally
// hard-caps the layered height at 44 so no column ever crowds the
// vault band. The Workshop is excluded (flat by ruling); the wg8
// exclusions (Arrival +-3, dungeon footprint +-2, ITEM_SPOTS +-1)
// apply unchanged, so spawn and the item spots never move.
export const MOUNTAIN_CELL = 112;
export const MOUNTAIN_PEAK_LIFT = 17;
const MOUNTAIN_T = 0.52, MOUNTAIN_BAND = 0.36;
export const HEIGHT_CAP = 44;
export function mountainField(realmId, x, z) {
  const r = realmById(realmId) || realmById("nova");
  return vnoise(`${r.seed}|mountain`, x, z, MOUNTAIN_CELL);
}
export function mountainLiftAt(realmId, x, z) {
  if (realmId === "workshop") return 0;
  // Flat realms grow no ranges: a realm whose recorded terrain
  // amplitude is a whisper (amp + amp2 <= 3 — Plain View 1.8,
  // Halycon 3.0) keeps its flat character; ranges belong to realms
  // whose landform language already rises.
  const gen = realmGenParams(realmId);
  if (gen.amp + gen.amp2 <= 3) return 0;
  if (deltaExcluded(realmId, x, z)) return 0;
  // The arrival basin stays unlifted (Chebyshev 72 of Arrival): the
  // route rule (realmRouteCheck: climb at most 1) applies to the
  // COMPOSED height, and a +1 lift step landing on a +1 base step
  // would wall the route with a +2 rise; the basin exclusion keeps
  // every realm's route — and its home scroll — exactly as played,
  // and ranges rise beyond it, visible as skyline from the basin.
  // The exclusion edge is TAPERED (full lift from Chebyshev 96):
  // a hard edge would ring the basin with a cliff wherever the
  // field rides high just outside it.
  const a = ARRIVAL[realmId] || ARRIVAL.nova;
  const dBasin = Math.max(Math.abs(x - a.x), Math.abs(z - a.z));
  if (dBasin <= 72) return 0;
  const g = (mountainField(realmId, x, z) - MOUNTAIN_T) / MOUNTAIN_BAND;
  if (g <= 0) return 0;
  let lift;
  if (g >= 1) lift = MOUNTAIN_PEAK_LIFT;
  else {
    const s = g * g * (3 - 2 * g);
    lift = Math.round(MOUNTAIN_PEAK_LIFT * s);
  }
  if (dBasin >= 96 || lift === 0) return lift;
  const t = (dBasin - 72) / 24;
  return Math.round(lift * (t * t * (3 - 2 * t)));
}

// Caves: seed-derived branching gallery systems. Each anchor lattice
// cell (160 blocks) may hold one system: a main spine of ~120 steps
// of 1.7 blocks (~200 blocks of gallery) plus up to three branch
// spines gated by caveFieldAt. A spine is a walk: heading turns by a
// hashed per-step angle; the floor target is the LIFTED surface
// minus a depth profile (8-10 blocks amidships, ramping smoothly to
// 0 at both spine ends, so both ends emerge on flanks as slope
// walk-ins — never vertical drops); the realised floor is then
// slope-limited to +-1 per step, so the whole gallery floor is
// walkable at the +1 step rule. Cross-section: radius 2.3 around the
// spine (5 wide) x 5 tall. Systems are preferentially anchored where
// the mountain field rides high (the range's lift gives the roof
// thickness caves need — the Deep Stone barrow principle at
// landscape scale), and exist in any realm except the Workshop.
// caveBlockAt is column-gated for generation cost: the per-column
// interval list is computed once (nearby systems' segments, bbox-
// rejected) and memoised; the per-cell predicate is then a list
// scan. Memoisation only caches pure results.
export const CAVE_CELL = 28;
export function caveFieldAt(realmId, x, z) {
  const r = realmById(realmId) || realmById("nova");
  return vnoise(`${r.seed}|cave`, x, z, CAVE_CELL);
}
const CAVE_ANCHOR_CELL = 160, CAVE_STEPS = 120, CAVE_STEP_LEN = 1.7;
const CAVE_R = 2.3, CAVE_H = 5, CAVE_RAMP = 16;
const _caveSystems = new Map();
const _caveCols = new Map();
function caveSpineMain(realmId, seed, sysKey, sx, sz, theta0, depthMid) {
  const raw = [];
  let x = sx, z = sz, th = theta0;
  for (let k = 0; k <= CAVE_STEPS; k++) {
    raw.push({ x, z });
    th += (latticeHash(`${seed}|caveturn|${sysKey}`, k, CAVE_STEPS) - 0.5) * 0.6;
    x += Math.cos(th) * CAVE_STEP_LEN;
    z += Math.sin(th) * CAVE_STEP_LEN;
  }
  const pts = [];
  let prev = null;
  for (let k = 0; k < raw.length; k++) {
    const h = heightAt(realmId, Math.round(raw[k].x), Math.round(raw[k].z));
    const edge = Math.min(k, raw.length - 1 - k);
    const t = Math.min(1, edge / CAVE_RAMP);
    const d = depthMid * (t * t * (3 - 2 * t));
    let f = h - Math.round(d);
    if (f < 2) f = 2;
    if (prev !== null) f = Math.max(prev - 1, Math.min(prev + 1, f));
    pts.push({ x: raw[k].x, z: raw[k].z, f });
    prev = f;
  }
  return pts;
}
function caveSpineBranch(realmId, seed, sysKey, startPt, theta0, steps, depthMid) {
  const raw = [];
  let x = startPt.x, z = startPt.z, th = theta0;
  for (let k = 0; k <= steps; k++) {
    raw.push({ x, z });
    th += (latticeHash(`${seed}|caveturn|${sysKey}`, k, steps) - 0.5) * 0.6;
    x += Math.cos(th) * CAVE_STEP_LEN;
    z += Math.sin(th) * CAVE_STEP_LEN;
  }
  const pts = [{ x: raw[0].x, z: raw[0].z, f: startPt.f }];
  let prev = startPt.f;
  for (let k = 1; k < raw.length; k++) {
    const h = heightAt(realmId, Math.round(raw[k].x), Math.round(raw[k].z));
    let f = h - depthMid;
    if (f < 2) f = 2;
    f = Math.max(prev - 1, Math.min(prev + 1, f));
    pts.push({ x: raw[k].x, z: raw[k].z, f });
    prev = f;
  }
  return pts;
}
function caveSystemFor(realmId, ci, cj) {
  const key = `${realmId}|${ci}|${cj}`;
  if (_caveSystems.has(key)) return _caveSystems.get(key);
  let sys = null;
  if (realmId !== "workshop") {
    const r = realmById(realmId) || realmById("nova");
    const seed = r.seed;
    const ax = ci * CAVE_ANCHOR_CELL + 24 +
      Math.floor(latticeHash(`${seed}|caveanchor`, ci, cj) * (CAVE_ANCHOR_CELL - 48));
    const az = cj * CAVE_ANCHOR_CELL + 24 +
      Math.floor(latticeHash(`${seed}|caveanchor`, cj, ci + 7919) * (CAVE_ANCHOR_CELL - 48));
    const gate = latticeHash(`${seed}|cavesys`, ci, cj);
    if (gate < 0.30 + 0.45 * mountainField(realmId, ax, az)) {
      const sysKey = `${ci},${cj}`;
      const depthMid = 8 + Math.floor(latticeHash(`${seed}|cavedepth`, ci, cj) * 3);
      const th0 = latticeHash(`${seed}|cavehead`, ci, cj) * Math.PI * 2;
      const main = caveSpineMain(realmId, seed, sysKey, ax, az, th0, depthMid);
      const segs = [];
      const toSegs = (pts) => {
        for (let i = 0; i + 1 < pts.length; i++) {
          segs.push({ x1: pts[i].x, z1: pts[i].z, x2: pts[i + 1].x,
            z2: pts[i + 1].z, f1: pts[i].f, f2: pts[i + 1].f });
        }
      };
      toSegs(main);
      for (const frac of [0.25, 0.5, 0.75]) {
        const bi = Math.floor(CAVE_STEPS * frac);
        const bp = main[bi], bn = main[Math.min(bi + 1, main.length - 1)];
        if (!bp || !bn) continue;
        if (caveFieldAt(realmId, Math.round(bp.x), Math.round(bp.z)) < 0.15) continue;
        const side = latticeHash(`${seed}|cavebranch`, ci * 31 + bi, cj) > 0.5 ? 1 : -1;
        const bth = Math.atan2(bn.z - bp.z, bn.x - bp.x) +
          side * (0.6 + latticeHash(`${seed}|cavebranchang`, bi, cj) * 0.5);
        toSegs(caveSpineBranch(realmId, seed, `${sysKey}|b${bi}`, bp, bth, 40, depthMid));
      }
      sys = { segs, ax, az };
    }
  }
  if (_caveSystems.size > 8192) _caveSystems.clear();
  _caveSystems.set(key, sys);
  return sys;
}
let _caveColKey = "", _caveColIv = null;
function caveIntervalsAt(realmId, x, z) {
  const key = `${realmId}|${x}|${z}`;
  // Single-entry memo first: generation visits a column's 64 cells
  // consecutively, so the hot path never rebuilds the key's list —
  // this is what keeps the per-cell carve predicate cheap enough
  // for the 3-chunks/frame budget (see the EE 2448 gen-cost note).
  if (key === _caveColKey) return _caveColIv;
  if (_caveCols.has(key)) {
    _caveColKey = key;
    _caveColIv = _caveCols.get(key);
    return _caveColIv;
  }
  let out = null;
  if (realmId !== "workshop" && !deltaExcluded(realmId, x, z)) {
    const ci = Math.floor(x / CAVE_ANCHOR_CELL), cj = Math.floor(z / CAVE_ANCHOR_CELL);
    for (let i = ci - 2; i <= ci + 2; i++) {
      for (let j = cj - 2; j <= cj + 2; j++) {
        const sys = caveSystemFor(realmId, i, j);
        if (!sys) continue;
        for (const s of sys.segs) {
          if (x < Math.min(s.x1, s.x2) - 3 || x > Math.max(s.x1, s.x2) + 3 ||
              z < Math.min(s.z1, s.z2) - 3 || z > Math.max(s.z1, s.z2) + 3) continue;
          const dx = s.x2 - s.x1, dz = s.z2 - s.z1;
          const len2 = dx * dx + dz * dz || 1;
          let t = ((x - s.x1) * dx + (z - s.z1) * dz) / len2;
          t = Math.max(0, Math.min(1, t));
          const px = s.x1 + dx * t, pz = s.z1 + dz * t;
          const ddx = x - px, ddz = z - pz;
          if (ddx * ddx + ddz * ddz <= CAVE_R * CAVE_R) {
            const f = Math.round(s.f1 + (s.f2 - s.f1) * t);
            (out = out || []).push([f, f + CAVE_H - 1]);
          }
        }
      }
    }
  }
  if (_caveCols.size > 262144) _caveCols.clear();
  _caveCols.set(key, out);
  _caveColKey = key;
  _caveColIv = out;
  return out;
}
// The cave carve, in the tunnelBlockAt idiom: BLOCK.AIR for a cave
// interior cell, null elsewhere. Band discipline: interior air never
// sits below y=2, and never pokes into the surface dress band
// (y > h-3) except in a mouth column, where the gallery floor itself
// has ramped to within 4 of the surface and the carve opens the
// surface block — that opening is the entrance. Consulted by
// baseBlockAt after the dungeon overlay.
export function caveBlockAt(realmId, x, y, z, h = heightAt(realmId, x, z)) {
  if (y < 2) return null;
  const iv = caveIntervalsAt(realmId, x, z);
  if (!iv) return null;
  // Home-scroll protection: inside the home scroll ([0,64) x [0,64))
  // the carve never breaks the surface block — the played surface
  // stands exactly (Ashfall's surface golden is the binding case);
  // sub-surface carve there still stands, and mouths form from the
  // first scroll ring outward.
  const homeScroll = x >= 0 && x < 64 && z >= 0 && z < 64;
  for (const [lo, hi] of iv) {
    if (y >= lo && y <= hi && (y <= h - 3 || (lo >= h - 4 && !homeScroll))) return BLOCK.AIR;
  }
  return null;
}
// Mouths in a region, per the design's mouth rule (§7.2): a column
// whose carve reaches its surface block, with an outside neighbour
// column (surface not carved) whose ground is within +1 step /
// -4 fall of the mouth's cave floor — a slope walk-in, not a drop.
export function caveEntrancesFor(realmId, x0, z0, x1, z1) {
  const out = [];
  if (realmId === "workshop") return out;
  for (let z = z0; z < z1; z++) {
    for (let x = x0; x < x1; x++) {
      const h = heightAt(realmId, x, z);
      if (caveBlockAt(realmId, x, h, z, h) !== BLOCK.AIR) continue;
      let floorY = -1;
      for (let y = 2; y <= h; y++) {
        if (caveBlockAt(realmId, x, y, z, h) === BLOCK.AIR) { floorY = y; break; }
      }
      if (floorY < 0) continue;
      let ok = false;
      for (const [nx, nz] of [[x + 1, z], [x - 1, z], [x, z + 1], [x, z - 1]]) {
        const nh = heightAt(realmId, nx, nz);
        if (caveBlockAt(realmId, nx, nh, nz, nh) === BLOCK.AIR) continue;
        if (floorY - nh <= 1 && nh - floorY <= 4) { ok = true; break; }
      }
      if (ok) out.push({ x, z, floorY });
    }
  }
  return out;
}
// The layered surface height: every consumer of heightAt — chunk
// generation, baseBlockAt's default, the stand paths, carve floor
// anchoring, monster/item placement — reads THIS value; the
// unlayered baseHeightAt remains only as the layer's input and
// the re-pin reference for the historical formulas.
// F-GAME-85 / F-GAME-86 (EE 1553, Will EE 1551): the reactive-cue
// rules, pure so the headless suite exercises exactly what the game
// decides with. The water cue's entry-edge latch: armed while the
// fox is outside Delta Wood's river channel, fires on entry, re-arms
// on exit (the banterApproachArmed idiom, as a pure step).
export function riverEntryStep(armed, inRiver) {
  return { fire: !!(armed && inRiver), armed: !inRiver };
}
// The sand cue's per-session cap (Will: "at most once or twice per
// session"; the value 2 follows the BREAKTHROUGH_POPUP_CAP precedent,
// F-GAME-71). The counter itself lives module-level in the view and
// is never persisted — module load is the session.
export const SAND_MELT_CUE_CAP = 2;
export function sandMeltCueAllowed(shownCount) {
  return shownCount < SAND_MELT_CUE_CAP;
}

// ---------- ExoSand XS-1 (F-GAME-77, EE 1588): the thermal field ----------
// EXOSAND-GEOMETRY-DESIGN.md \u00a72.1/\u00a76 XS-1. Every sand-bearing surface
// cell carries a temperature in play \u2014 cold (ambient), warm, melt \u2014
// as SESSION state living beside the world the way monster state
// does: computed per tick for cells near the fox, forgotten with
// distance, NEVER written to the shared geometry record and NEVER
// into generation. heightAt/genChunk stay pure; only the set (XS-3,
// not this slice) will ever write to the record. XS-1 exercises
// cold/warm only: the ambient cap sits below the melt threshold, so
// no cell melts, no verb exists, and no geometry changes here \u2014 the
// three-state architecture is carried whole so XS-2 raises the field
// past melt without reshaping it.
export const THERMAL_RADIUS = 5;        // EE 2183 Slice B: 3 -> 5 (a patch wide enough to stand inside)        // cells (centre distance) the fox warms
export const THERMAL_FORGET_RADIUS = 10; // EE 2183 Slice B: 8 -> 10 (the cooling trail fades before it is forgotten) // beyond this the field forgets a cell
export const THERMAL_WARM_PER_TICK = 0.25;
export const THERMAL_COOL_PER_TICK = 0.05;
export const THERMAL_AMBIENT_CAP = 1;   // warmth from presence alone tops out here
export const THERMAL_MELT_AT = 1.5;     // the melt state begins (unreached in XS-1)
export function thermalStateOf(warmth) {
  return warmth >= THERMAL_MELT_AT ? "melt" : warmth > 0 ? "warm" : "cold";
}
// The sand-bearing judgement, read from the standing block: the
// surface cell (y = heightAt) as baseBlockAt dresses it \u2014 sandstone
// is the sand-state surface of the REALM_GEN mix/strata vocabulary
// (mix "sand"/"pale" realms wear it whole; meadow realms wear it in
// their dry flats). No new generation rule is introduced.
// EE 1648 (ExoSand micro-opt, profile-first): heightAt is a pure
// function of (realmId, x, z) — pinned as such by XS-1 — and it is
// ~94% of the sand-bearing judgement's cost (7.4us of 7.9us per
// cell, EE 1648 profile). The judgement caches heights per chunk
// so the thermal scan and the melt refusal stop re-deriving the
// same terrain on every tick. Only the height is cached;
// baseBlockAt still judges live on every call, so any state the
// standing-block read carries stays live. The cache is bounded:
// past SAND_HEIGHT_CACHE_CHUNKS chunks it empties and refills —
// a pure cache, so emptying changes no value it can return.
export const SAND_HEIGHT_CACHE_CHUNKS = 256;
const _sandHeightCache = new Map();
function _sandHeightAt(realmId, x, z) {
  const cx = Math.floor(x / CHUNK), cz = Math.floor(z / CHUNK);
  const ck = realmId + "|" + cx + "," + cz;
  let e = _sandHeightCache.get(ck);
  if (!e) {
    if (_sandHeightCache.size >= SAND_HEIGHT_CACHE_CHUNKS) _sandHeightCache.clear();
    e = { h: new Float32Array(256), known: new Uint8Array(256) };
    _sandHeightCache.set(ck, e);
  }
  const i = (z - cz * CHUNK) * CHUNK + (x - cx * CHUNK);
  if (!e.known[i]) { e.h[i] = heightAt(realmId, x, z); e.known[i] = 1; }
  return e.h[i];
}
export function isSandBearingAt(sub, realmId, x, z) {
  const h = _sandHeightAt(realmId, x, z);
  return baseBlockAt(sub, realmId, x, h, z, h) === BLOCK.SANDSTONE;
}
// The warm tint target, derived \u2014 never tabled: the realm's wg7
// accent (derivedPaletteFor, itself a pure function of the realm's
// 9-component rift coordinate) with its hue normalised to full
// brightness, so warmth shifts a surface TOWARD the accent's hue at
// any realm brightness. Two realms with different coordinates give
// two different warm tints, recomputed on every call.
export function warmTintFor(realmId) {
  const accent = derivedPaletteFor(realmId).accent;
  const r = (accent >> 16) & 255, g = (accent >> 8) & 255, b = accent & 255;
  const mx = Math.max(r, g, b);
  if (mx === 0) return 0xffffff;
  const s = 255 / mx;
  return ((Math.round(r * s) << 16) | (Math.round(g * s) << 8)
    | Math.round(b * s)) >>> 0;
}
// The vertex-colour multiplier a warmth value applies over a cell's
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
export const THERMAL_DISPLAY_EXPONENT = 2.2; // EE 2183 Slice A, EE 2192: retained ONLY as the sRGB encode exponent used in the EE 2192 exponent derivation (no longer the shaping exponent)
export const THERMAL_DISPLAY_TARGET_RB = 2.20; // EE 2192 (Graphics #4 return, DERIVED): the formula-level displayed R/B separation every realm is normalised to at warmth 1
// EE 2214 (XS-3, F-GAME-78/79): the melt's own look. A cell at melt
// state does not tint like a merely warm cell: its multiplier is the
// warmth-1 warm multiplier composed with a melt sheen — the glint
// component of the cell's own grain mix (sandGrainGlint, below),
// amplified by MELT_SHEEN_GLINT_GAIN and weighted per channel by
// the universal heat tint, so a melt pool shimmers unevenly, bright
// where its grains glint. Pure and derived (wg7 warm tint + the
// grain field); no table. On a non-glint cell the sheen is zero and
// the multiplier IS the warm multiplier, exactly.
export const MELT_SHEEN_GLINT_GAIN = 10; // EE 2214 (XS-3, DERIVED): the grain glint's amplification in the melt sheen
// EE 2220 (XS-3 return, Leg A): the EE 2214 sheen rode ONLY on the
// ~8% of cells whose grains glint, so the measured displayed melt-vs-
// warm R/B ratio-of-ratios was 1.1001 against the pre-registered
// >= 1.25 bar (TEST EE 2217). The melt sheen now stands on EVERY
// melt-state cell: a fixed per-channel factor (strong red lift, mid
// green lift, blue SUPPRESSED below 1) composed with the warm
// multiplier, with the grain glint amplifying it further exactly as
// before. Per-cell displayed R/B separation vs warm is
// MELT_SHEEN_FACTOR[0]/MELT_SHEEN_FACTOR[2] = 7.5 by construction.
export const MELT_SHEEN_FACTOR = [3.0, 1.8, 0.4]; // EE 2220 (XS-3 return, DERIVED): the melt sheen's per-channel factor on every melt-state cell. Blue is suppressed hardest: the displayed R channel saturates under the sun lighting, so the separation is carried by the blue channel's fall (builder probe EE 2220: factor blue 0.75 measured 1.149 whole-frame; 0.4 is the strengthening that clears the bar with margin)
export function thermalMeltMultiplier(realmId, x, y, z) {
  const base = thermalWarmMultiplier(realmId, 1);
  const glint = sandGrainGlint(realmId, x, y, z);
  return base.map((v, i) => v * MELT_SHEEN_FACTOR[i] * (1 + glint * MELT_SHEEN_GLINT_GAIN * THERMAL_HEAT_TINT[i]));
}
// EE 2220 (XS-3 return, Leg B): the cap cells a set must ALSO record.
// A slumped column's glass stands BELOW the generation surface: the
// melt removed the blocks above it through the SESSION override
// layer only, so on reload generation resurrects those blocks and
// buries the glass (TEST EE 2217: after reload every set cell read
// SANDSTONE at generation height). The set therefore records, for
// each set column, one AIR line per generation-filled cell above
// the glass — the same carve lines a chisel would write — so the
// record alone reproduces the slumped shape. Pure: reads only.
export function setCapCells(sub, realmId, setCells) {
  const caps = [];
  for (const c of setCells || []) {
    const h = heightAt(realmId, c.x, c.z);
    for (let y = c.y + 1; y <= h; y++) {
      const bb = baseBlockAt(sub, realmId, c.x, y, c.z, h);
      if (bb !== BLOCK.AIR && bb !== CARVE) caps.push({ x: c.x, y, z: c.z });
    }
  }
  return caps;
}
export function thermalWarmMultiplier(realmId, warmth) {
  const w = Math.max(0, Math.min(1, warmth));
  const tint = warmTintFor(realmId);
  const n = [((tint >> 16) & 255) / 255, ((tint >> 8) & 255) / 255,
    (tint & 255) / 255];
  const eff = n.map((v, i) => v * (1 - THERMAL_HEAT_LEAN)
    + THERMAL_HEAT_TINT[i] * THERMAL_HEAT_LEAN);
  const rawFor = (ww) => eff.map((v, i) => 1 + ww * (v - 1) * THERMAL_ACCENT_LEAN
    + ww * THERMAL_LIFT * v + ww * THERMAL_HEAT_LIFT * THERMAL_HEAT_TINT[i]);
  const raw = rawFor(w);
  const raw1 = rawFor(1);
  // EE 2183 (Graphics #4, Slice A): the separation was raised to a
  // uniform THERMAL_DISPLAY_EXPONENT around the geometric mean.
  // EE 2192 (Graphics #4 return, design-ee2192 §3.2): that uniform
  // exponent is SUPERSEDED by per-realm displayed-separation
  // normalisation. VARIANT BUILT (stated per design §3.2's
  // implementation note): a FIXED per-realm exponent E derived once
  // from the realm's raw warmth-1 separation rawRB(1) --
  //   E = THERMAL_DISPLAY_EXPONENT * ln(THERMAL_DISPLAY_TARGET_RB) / ln(rawRB(1))
  // -- applied at every warmth, so the displayed separation at
  // warmth 1 is exactly THERMAL_DISPLAY_TARGET_RB (2.20) for every
  // realm by construction, the geometric mean is preserved exactly
  // as Slice A preserved it, and mid-warmth still reads as a
  // gradient (calc.py / design §3.3 partial-warmth arithmetic is
  // computed under this fixed-E variant). Guard: a realm with no
  // warmth-1 separation to shape (rawRB(1) <= 1) returns its raw
  // multiplier unchanged; warmth 0 returns raw unchanged, so
  // identity at w=0 is exact.
  if (w === 0) return raw;
  const rawRB1 = raw1[0] / raw1[2];
  if (!(rawRB1 > 1)) return raw;
  const E = THERMAL_DISPLAY_EXPONENT * Math.log(THERMAL_DISPLAY_TARGET_RB) / Math.log(rawRB1);
  const g = Math.cbrt(raw[0] * raw[1] * raw[2]);
  return raw.map((v) => g * Math.pow(v / g, E));
}
// A fresh field: no warmth anywhere, no warm sand seen yet. Cells
// are a Map of "x,z" -> warmth in (0, THERMAL_AMBIENT_CAP].
export function newThermalField() {
  return { realmId: null, cells: new Map(), sawWarm: false };
}
export function thermalWarmthAt(field, x, z) {
  return field.cells.get(x + "," + z) || 0;
}
// One tick of the field around the fox at (foxX, foxZ) in realmId.
// Sand-bearing cells within THERMAL_RADIUS warm by
// THERMAL_WARM_PER_TICK up to the ambient cap; every other held cell
// cools by THERMAL_COOL_PER_TICK toward ambient and is forgotten at
// zero, or at once beyond THERMAL_FORGET_RADIUS. Returns
// { firstWarm } \u2014 true exactly once per field, on the first tick
// any warm sand exists (the teaching leg's trigger, \u00a72.6).
export function thermalTick(field, sub, realmId, foxX, foxZ) {
  if (field.realmId !== realmId) { field.cells.clear(); field.realmId = realmId; }
  const warmed = new Set();
  const x0 = Math.floor(foxX - THERMAL_RADIUS - 1), x1 = Math.floor(foxX + THERMAL_RADIUS + 1);
  const z0 = Math.floor(foxZ - THERMAL_RADIUS - 1), z1 = Math.floor(foxZ + THERMAL_RADIUS + 1);
  for (let x = x0; x <= x1; x++) {
    for (let z = z0; z <= z1; z++) {
      if (Math.hypot(x + 0.5 - foxX, z + 0.5 - foxZ) > THERMAL_RADIUS) continue;
      if (!isSandBearingAt(sub, realmId, x, z)) continue;
      const key = x + "," + z;
      const curW = field.cells.get(key) || 0;
      // EE 2220 (XS-3 return, Leg A root cause): presence RAISES a
      // cell toward the ambient cap and never lowers one. The
      // EE 2214 code clamped with Math.min(cap, curW + tick), which
      // dragged a melt-boosted cell (MELT_BOOST 2) straight down to
      // the cap (1) on the first tick after the melt — melt-state
      // warmth survived ~one tick, so the melt tint branch almost
      // never stood at capture and the displayed melt-vs-warm
      // separation measured 1.03-1.15 against the 1.25 bar across
      // runs, all timing luck. A boosted cell inside the radius now
      // keeps its boost (the fox stands in his melt; it stays
      // molten); outside the radius the cooling branch below fades
      // it by THERMAL_COOL_PER_TICK as always. Presence alone still
      // never crosses the cap: a cell below it rises to it exactly.
      if (curW < THERMAL_AMBIENT_CAP) {
        field.cells.set(key, Math.min(THERMAL_AMBIENT_CAP,
          curW + THERMAL_WARM_PER_TICK));
      }
      warmed.add(key);
    }
  }
  for (const [key, w] of field.cells) {
    if (warmed.has(key)) continue;
    const ci = key.indexOf(",");
    const x = Number(key.slice(0, ci)), z = Number(key.slice(ci + 1));
    if (Math.hypot(x + 0.5 - foxX, z + 0.5 - foxZ) > THERMAL_FORGET_RADIUS) {
      field.cells.delete(key);
      continue;
    }
    const nw = w - THERMAL_COOL_PER_TICK;
    if (nw <= 0.001) field.cells.delete(key); else field.cells.set(key, nw);
  }
  let firstWarm = false;
  if (!field.sawWarm && field.cells.size > 0) { field.sawWarm = true; firstWarm = true; }
  return { firstWarm };
}

// ---------- ExoSand XS-2 (F-GAME-78 + F-GAME-89, EE 1590): the melt + the Sand Power ----------
// EXOSAND-GEOMETRY-DESIGN.md §2.1/§2.2/§2.6/§6 XS-2. The fox's sand
// skill, in the record's own words (design §2.1): "his sand power".
// Named in the Fox Vision pattern — two plain words for a thing the
// fox HAS: SAND POWER. The skill is gated on the first monster
// defeat: that defeat charges flux through economy.js's single
// credit seam (creditDefeatFlux), the shaping teaching fires on the
// charge (design §2.6), and the skill is held from that moment.
// Before the skill, NO melt verb exists — warmth only (XS-1's
// tease). After it, the melt answers (game3.js trySandMelt).
export const SAND_SKILL_NAME = "Sand Power";
export function newSandSkill() {
  return { held: false, taught: false };
}
// The gate step, pure: the first flux charge grants the skill and
// fires the teaching exactly once; later charges change nothing.
export function sandSkillGainOnCharge(skill) {
  if (skill.held) return { gained: false, teach: false };
  skill.held = true;
  const teach = !skill.taught;
  skill.taught = true;
  return { gained: true, teach };
}
export const MELT_RADIUS = 3;      // cells (centre distance) — the contact/fight neighbourhood (§2.1)
export const MELT_MAX_DELTA = 2;   // wg8 discipline (§7.5): a column moves at most |delta| <= 2 per melt event
export const MELT_BOOST = 2;       // the field value activation drives near cells to — past THERMAL_MELT_AT (1.5)
export const MELT_WADE_FACTOR = 0.55; // wading: the fox moves at this share of his pace in his own melt
// F-GAME-142 (EE 2329): stored flux speeds the melt — the charge the
// fox has stored up deepens each press. Below MELT_FLUX_STEP stored
// flux the bound is MELT_MAX_DELTA itself, exactly as shipped; each
// further step of stored flux adds one block of depth, saturating
// at +MELT_FLUX_BONUS_MAX, because stored flux itself never caps.
// Both step numbers are DERIVED (design-ee2319-fgame142 §4.2/§8).
export const MELT_FLUX_STEP = 50;      // DERIVED: stored flux per +1 of melt depth
export const MELT_FLUX_BONUS_MAX = 2;  // DERIVED: the most depth stored flux can add
export function meltDeltaCap(tokens) {
  const t = Math.max(0, Math.floor(tokens) || 0);
  return MELT_MAX_DELTA + Math.min(Math.floor(t / MELT_FLUX_STEP), MELT_FLUX_BONUS_MAX);
}
// M2 row 118 (EE 3007, DESIGN-M2-TIME-ee2972 §2.12, PIN-M2-118-1) —
// DERIVED: the melt flows at a rate. The shipped depth cap above
// (meltDeltaCap) is KEPT as the cap; what the press gains is TIME.
// The press yields the FIRST block at once (the melt begins — the
// press's own feedback stays instant) and the remaining depth
// accrues on the 120 ms thermalTick at meltFlowFor(storedFlux)
// blocks per tick toward the cap: more stored flux literally melts
// faster, measurably, per tick. Pure helpers only; the one step
// that drives them is game3.js stepMeltFlow, inside stepThermal.
export const MELT_FLOW_BASE = 0.25;  // DERIVED: blocks of depth accrued per thermalTick at no stored flux
export const MELT_FLOW_FIRST = 1;    // DERIVED: the depth the press itself yields before the flow takes over
export function meltFlowFor(storedFlux) {
  const t = Math.max(0, Math.floor(storedFlux) || 0);
  return MELT_FLOW_BASE * (1 + Math.min(Math.floor(t / MELT_FLUX_STEP), MELT_FLUX_BONUS_MAX));
}
// A flow opens at a press: pinned to the pressed cell, capped by the
// shipped cap, accruing from the press's first block.
export function meltFlowOpen(storedFlux, x, z, realmId) {
  const cap = meltDeltaCap(storedFlux);
  return { active: cap > MELT_FLOW_FIRST, cap, rate: meltFlowFor(storedFlux),
    accrued: MELT_FLOW_FIRST, applied: MELT_FLOW_FIRST, x, z, realmId };
}
// One thermalTick of the flow: the accrued depth rises by exactly
// the rate, never past the cap; `due` is the whole blocks that fell
// due this tick (0 on most ticks at low flux). Mutates the flow.
export function meltFlowTick(flow) {
  if (!flow || !flow.active) return { due: 0, accrued: flow ? flow.accrued : 0 };
  flow.accrued = Math.min(flow.cap, flow.accrued + flow.rate);
  const due = Math.floor(flow.accrued) - flow.applied;
  flow.applied += due;
  if (flow.applied >= flow.cap) flow.active = false;
  return { due, accrued: flow.accrued };
}
// Melt exclusion: the wg8 zones (deltaExcluded — Arrival pad,
// dungeon footprint, item spots) PLUS standing carve footprints
// (the shared geometry record and the chisel map) PLUS the shared
// record's own playability refusal (geoEditRefusal: spawn ground,
// the Hall, the Deep Stone, the sealed route).
// EE 1648 (ExoSand micro-opt): the excluded columns of a realm,
// built ONCE per melt press. The shipped meltExcluded scanned the
// shared record's full key set — splitting every "x,y,z" key — for
// EVERY candidate cell, so a press's cost grew linearly with the
// record forever (profile: one meltExcluded call 0.35us against an
// empty record, 568us against 1,000 geo + 500 chisel entries; a
// full press 2.4ms empty, ~29ms at that population). The set
// answers the identical question — a column is excluded iff any
// geo or chisel key stands in it — at one build per press.
export function meltExcludedColumns(sub, realmId) {
  const cols = new Set();
  const geo = sub && sub.geo ? sub.geo.get(realmId) : null;
  if (geo) for (const k of geo.keys()) {
    const i1 = k.indexOf(","), i2 = k.indexOf(",", i1 + 1);
    cols.add(k.slice(0, i1) + "," + k.slice(i2 + 1));
  }
  const ch = sub && sub.chisel ? sub.chisel.get(realmId) : null;
  if (ch) for (const k of ch.keys()) {
    const i1 = k.indexOf(","), i2 = k.indexOf(",", i1 + 1);
    cols.add(k.slice(0, i1) + "," + k.slice(i2 + 1));
  }
  return cols;
}
export function meltExcluded(sub, realmId, x, z, cols) {
  if (deltaExcluded(realmId, x, z)) return true;
  const set = cols || meltExcludedColumns(sub, realmId);
  return set.has(x + "," + z);
}
// Why a column refuses the melt, by name — null when it may melt.
// BEDROCK and DEEPSTONE refuse by name, as they refuse the carve.
export function meltRefusal(sub, realmId, x, z, cols) {
  if (meltExcluded(sub, realmId, x, z, cols)) return "excluded";
  const h = sub.groundHeightAt(realmId, x, z);
  // The STANDING block judges: a session override first, then the
  // shared record's placed block (chiselYield's judge), then base.
  const ov = sub.overrides && sub.overrides.get(realmId)
    ? sub.overrides.get(realmId).get(x + "," + h + "," + z) : undefined;
  const b = ov !== undefined ? ov
    : chiselYield(sub, realmId, x, h, z).block;
  if (b === BLOCK.BEDROCK) return "bedrock";
  if (b === BLOCK.DEEPSTONE) return "deepstone";
  if (!isSandBearingAt(sub, realmId, x, z)) return "not-sand";
  if (geoEditRefusal(realmId, x, h, z, BLOCK.AIR)) return "excluded";
  return null;
}
// The melt layer: a RUNTIME layer over generation, in the spirit of
// wg8's derived layer and XS-1's field — session state, NEVER
// written to the shared geometry record (only XS-3's set writes
// there) and never into generation. cells: "x,z" -> total slumped
// amount (a positive count of blocks the column has yielded).
export function newMeltLayer() {
  return { realmId: null, cells: new Map(), events: 0 };
}
export function meltDeltaAt(layer, x, z) {
  return layer.cells.get(x + "," + z) || 0;
}
// The ground a melted column stands at: the edited ground
// (groundHeightAt — which already reads this layer's slump through
// the session override mechanism, the muffin precedent) — named
// here so stand/monster reads have one melt-aware surface to read.
export function meltGroundHeightAt(layer, sub, realmId, x, z) {
  return sub.groundHeightAt(realmId, x, z);
}
// Wading: the fox stands IN his melt where his own column has
// slumped, or where the field at his feet is at melt state.
export function foxInMelt(layer, field, x, z) {
  return meltDeltaAt(layer, x, z) > 0 ||
    (field ? thermalWarmthAt(field, x, z) >= THERMAL_MELT_AT : false);
}
// EE 1609: would an activation here change at least one cell?
// applyMelt's own terms, read purely — the same candidate radius,
// the same meltRefusal gate, the same slump-toward-lowest-neighbour
// rule on the same standing heights, the same bedrock/deepstone
// yield check — WITHOUT mutating anything: no field boost, no
// override, no layer cell. game3.js asks this BEFORE spending flux,
// so a press on ground that cannot flow costs nothing.
export function meltWouldFlow(layer, field, sub, realmId, foxX, foxZ, cols, maxDelta = MELT_MAX_DELTA) {
  const excl = cols || meltExcludedColumns(sub, realmId);
  const cx = Math.floor(foxX), cz = Math.floor(foxZ);
  const snap = new Map();
  const heightOf = (x, z) => {
    const k = x + "," + z;
    if (!snap.has(k)) snap.set(k, sub.groundHeightAt(realmId, x, z));
    return snap.get(k);
  };
  for (let x = cx - MELT_RADIUS - 1; x <= cx + MELT_RADIUS + 1; x++) {
    for (let z = cz - MELT_RADIUS - 1; z <= cz + MELT_RADIUS + 1; z++) {
      if (Math.hypot(x + 0.5 - foxX, z + 0.5 - foxZ) > MELT_RADIUS) continue;
      if (meltRefusal(sub, realmId, x, z, excl)) continue;
      const cur = heightOf(x, z);
      let lowest = cur;
      for (const [dx, dz] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        lowest = Math.min(lowest, heightOf(x + dx, z + dz));
      }
      if (cur <= lowest) continue; // the hollow: flow pools here, it does not yield
      let delta = Math.min(cur - lowest, maxDelta);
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
// One melt event at (foxX, foxZ): the thermal field near the fox is
// driven PAST the melt threshold (the ambient cap never does this),
// and every meltable sand-bearing surface cell in MELT_RADIUS
// slumps toward its lowest neighbour — bounded by MELT_MAX_DELTA
// per event, expressed through the session override layer (AIR over
// the yielded surface blocks, exactly as a muffin-taking expresses
// itself; the shared record is never touched). A hollow — a cell
// already at its lowest neighbour's level — does not slump: it is
// where the flow pools. Returns the changed columns, once each.
export function applyMelt(layer, field, sub, realmId, foxX, foxZ, cols, maxDelta = MELT_MAX_DELTA) {
  const excl = cols || meltExcludedColumns(sub, realmId);
  if (layer.realmId !== realmId) { layer.cells.clear(); layer.realmId = realmId; }
  if (field && field.realmId !== realmId) { field.cells.clear(); field.realmId = realmId; }
  const cx = Math.floor(foxX), cz = Math.floor(foxZ);
  const cand = [];
  for (let x = cx - MELT_RADIUS - 1; x <= cx + MELT_RADIUS + 1; x++) {
    for (let z = cz - MELT_RADIUS - 1; z <= cz + MELT_RADIUS + 1; z++) {
      if (Math.hypot(x + 0.5 - foxX, z + 0.5 - foxZ) > MELT_RADIUS) continue;
      if (meltRefusal(sub, realmId, x, z, excl)) continue;
      cand.push({ x, z });
      if (field) field.cells.set(x + "," + z, MELT_BOOST);
    }
  }
  const heightOf = (x, z) => meltGroundHeightAt(layer, sub, realmId, x, z);
  const snap = new Map();
  const snapOf = (x, z) => {
    const k = x + "," + z;
    if (!snap.has(k)) snap.set(k, heightOf(x, z));
    return snap.get(k);
  };
  const changed = [];
  for (const { x, z } of cand) {
    const cur = snapOf(x, z);
    let lowest = cur;
    for (const [dx, dz] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      lowest = Math.min(lowest, snapOf(x + dx, z + dz));
    }
    if (cur <= lowest) continue; // the hollow: flow pools here, it does not yield
    let delta = Math.min(cur - lowest, maxDelta);
    // The yielded blocks themselves must not be bedrock/deepstone.
    while (delta > 0) {
      const y = cur - delta + 1;
      const bb = baseBlockAt(sub, realmId, x, y, z, heightAt(realmId, x, z));
      if (bb === BLOCK.BEDROCK || bb === BLOCK.DEEPSTONE) delta--;
      else break;
    }
    if (delta <= 0) continue;
    for (let y = cur - delta + 1; y <= cur; y++) {
      sub.setOverride(realmId, x, y, z, BLOCK.AIR);
    }
    const key = x + "," + z;
    layer.cells.set(key, (layer.cells.get(key) || 0) + delta);
    changed.push({ x, z, delta, from: cur, to: cur - delta });
  }
  if (changed.length) layer.events++;
  return { changed, boosted: cand.length };
}

// ---------- ExoSand XS-3 (F-GAME-79, EE 2214): the set ----------
// EXOSAND-GEOMETRY-DESIGN.md \u00a72.4/\u00a76 XS-3. The Sand Power's second
// act: cooling a melt pool SETS it — every melted column's standing
// surface becomes GLASS, in the exact slumped shape the melt left
// (the set changes a column's surface block, never its height).
// This section JUDGES and COMPUTES only, exactly as chiselYield
// judges and the view records: the view (game3.js trySandSet)
// writes each set cell through the shared geometry record, so the
// form stands for every fox, for good. A cell is molten — settable
// — iff the melt touched it: it stands in the melt layer with a
// slump (delta > 0), or its field warmth is at melt state at the
// press (the pool floor in the hollow, which flowed but did not
// yield). The set is a WRITE, so each candidate passes the write
// gate (geoEditRefusal) and the bedrock/deepstone judgement, by
// name. Setting discharges the melt: set cells leave the layer and
// their field boost is gone — the fox stands ON his glass; he does
// not wade in it.
export const SET_RADIUS = 3; // named apart from MELT_RADIUS so the two verbs can diverge without a rename hunt
// Why a molten column refuses the set, by name — null when it may set.
export function setRefusal(sub, realmId, x, z) {
  const y = sub.groundHeightAt(realmId, x, z);
  const ov = sub.overrides && sub.overrides.get(realmId)
    ? sub.overrides.get(realmId).get(x + "," + y + "," + z) : undefined;
  const b = ov !== undefined ? ov
    : chiselYield(sub, realmId, x, y, z).block;
  if (b === BLOCK.BEDROCK) return "bedrock";
  if (b === BLOCK.DEEPSTONE) return "deepstone";
  const g = geoEditRefusal(realmId, x, y, z, BLOCK.GLASS);
  if (g) return g;
  return null;
}
// One molten candidate column, or null: the melt's own footprint.
function setCandidate(layer, field, sub, realmId, x, z) {
  const molten = meltDeltaAt(layer, x, z) > 0 ||
    (field ? thermalWarmthAt(field, x, z) >= THERMAL_MELT_AT : false);
  if (!molten) return null;
  return { x, z, y: sub.groundHeightAt(realmId, x, z) };
}
// EE 2214: would a set here change at least one cell? applySet's own
// terms, read purely — the same radius, the same molten rule, the
// same write gate — WITHOUT mutating anything: no layer discharge,
// no field change, no record. game3.js asks this BEFORE spending
// flux, so a press on unmolten ground costs nothing. (cols is
// accepted for parity with the melt's call shape; the set's gate is
// the write gate, not the melt exclusion set, so it is not read.)
export function setWouldSet(layer, field, sub, realmId, foxX, foxZ, cols) {
  const cx = Math.floor(foxX), cz = Math.floor(foxZ);
  for (let x = cx - SET_RADIUS - 1; x <= cx + SET_RADIUS + 1; x++) {
    for (let z = cz - SET_RADIUS - 1; z <= cz + SET_RADIUS + 1; z++) {
      if (Math.hypot(x + 0.5 - foxX, z + 0.5 - foxZ) > SET_RADIUS) continue;
      if (!setCandidate(layer, field, sub, realmId, x, z)) continue;
      if (setRefusal(sub, realmId, x, z)) continue;
      return true;
    }
  }
  return false;
}
// One set event at (foxX, foxZ): computes the set cells (standing
// surface y per column, from the edited ground height) and the
// refused cells with their refusal names, and discharges the melt
// layer / field boost for the set cells. Writes NO record itself —
// the view records, through the shared record, in the same frame.
export function applySet(layer, field, sub, realmId, foxX, foxZ, cols) {
  if (layer.realmId !== realmId) { layer.cells.clear(); layer.realmId = realmId; }
  if (field && field.realmId !== realmId) { field.cells.clear(); field.realmId = realmId; }
  const cx = Math.floor(foxX), cz = Math.floor(foxZ);
  const set = [], refused = [];
  for (let x = cx - SET_RADIUS - 1; x <= cx + SET_RADIUS + 1; x++) {
    for (let z = cz - SET_RADIUS - 1; z <= cz + SET_RADIUS + 1; z++) {
      if (Math.hypot(x + 0.5 - foxX, z + 0.5 - foxZ) > SET_RADIUS) continue;
      const cand = setCandidate(layer, field, sub, realmId, x, z);
      if (!cand) continue;
      const r = setRefusal(sub, realmId, x, z);
      if (r) { refused.push({ x, z, refusal: r }); continue; }
      set.push(cand);
    }
  }
  for (const c of set) {
    layer.cells.delete(c.x + "," + c.z);
    if (field) field.cells.delete(c.x + "," + c.z);
  }
  return { set, refused };
}

// ---------- ExoSand grains (EE 1648; Will: "procedural voxel grains") ----------
// Every sand voxel carries a grain field derived deterministically
// from its full address: the realm's 9D rift coordinate — carried
// here by the realm seed, the coordinate's name in generation —
// plus the local (x, y, z), hashed by the same kernels.hash the
// tree pass and the value noise already use. The grain is a
// function of the address, evaluated on demand: never stored,
// never drawn from an asset, identical on every client and every
// run — which is what lets multiplayer agree on sand without
// syncing it. The cell-level read is the AGGREGATE of the cell's
// grains: one hash stands for the mix (a per-channel tint jitter,
// a sparse glint lift, a packing class 0..3). Per-grain iteration
// was profiled and killed: 10.45us per face at 16 grains against
// 0.89us for the aggregate, for detail the shading path cannot
// express at face granularity (EE 1648 profile).
export const GRAIN_TINT_JITTER = 0.06; // the mix's per-channel tint swing (+/-)
export const GRAIN_GLINT_AT = 0.92;    // hash fraction at which the mix glints
export const GRAIN_GLINT_LIFT = 0.05;  // the glint's uniform lift
export function sandGrainHash(realmId, x, y, z) {
  const r = realmById(realmId);
  return kernels.hash(`${r.seed}|grain|${x},${y},${z}`);
}
export function sandGrainGlint(realmId, x, y, z) {
  const h = sandGrainHash(realmId, x, y, z);
  return ((h >> 24) & 255) / 255 >= GRAIN_GLINT_AT ? GRAIN_GLINT_LIFT : 0;
}
export function sandGrainMix(realmId, x, y, z) {
  const h = sandGrainHash(realmId, x, y, z);
  const jr = ((h & 255) / 255 - 0.5) * 2 * GRAIN_TINT_JITTER;
  const jg = (((h >> 8) & 255) / 255 - 0.5) * 2 * GRAIN_TINT_JITTER;
  const jb = (((h >> 16) & 255) / 255 - 0.5) * 2 * GRAIN_TINT_JITTER;
  const glint = sandGrainGlint(realmId, x, y, z);
  return [1 + jr + glint, 1 + jg + glint, 1 + jb + glint];
}
export function sandGrainPacking(realmId, x, y, z) {
  return (sandGrainHash(realmId, x, y, z) >>> 28) & 3;
}

// GRAIN-WORLD-BEGIN
// ---------- Row 65 (W-6, EE 3007): the grain field's temporal carrier ------
// "Never stored" stands as a STORAGE rule only (W-6). The field above is
// still a pure function of its address — the carrier does not touch it.
// It adds the missing leg, Ti: the wind carries loose sand. The glints
// (the flat grain faces that catch the sun) DRIFT DOWNWIND — loose ground
// carries them, packed ground holds them still (sorting by packing class)
// — a gust carries them faster and calm lets them settle. Everything here
// is DERIVED (DIAGNOSIS-BC-GRAINS-ee3007 §2), pure, clock-free and
// random-free: same realm + same tick = same field on every client.
export const GRAIN_DRIFT_CELLS_PER_TICK = 1 / 24; // DERIVED: ~0.33 cell/s at strength 0.4 on the 20 Hz wind tick
export const GRAIN_MOBILITY = [1, 0.6, 0.3, 0];   // DERIVED: by sandGrainPacking class 0 (loose) .. 3 (packed, never moves)
// The exact integral of windFor's strength law (no clamp: base-amp >= 0.1 > 0.05
// and base+amp <= 1 for every realm, so the clamp never binds and the drift is monotone).
export function grainDriftCells(realmId, tick) {
  const wx = weatherFor(realmId);
  const T = Math.max(0, Number(tick) || 0);
  const integral = wx.strengthBase * T + wx.strengthAmp * (
    0.6 * 997 * (Math.cos(wx.phaseA) - Math.cos(T / 997 + wx.phaseA)) +
    0.4 * 613 * (Math.cos(wx.phaseB) - Math.cos(T / 613 + wx.phaseB)));
  return GRAIN_DRIFT_CELLS_PER_TICK * integral;
}
export function grainDriftOffsets(realmId, tick) {
  const wx = weatherFor(realmId);
  const az = wx.prevailingAzDeg * Math.PI / 180; // the prevailing direction (veer ignored — DERIVED)
  const ux = Math.cos(az), uz = Math.sin(az);
  const d = grainDriftCells(realmId, tick);
  return GRAIN_MOBILITY.map((m) => ({ dx: Math.round(d * m * ux) + 0, dz: Math.round(d * m * uz) + 0 }));
}
// The glint a cell shows at `tick`: the SAME pure field read at the upwind
// address its packing class has carried it from. Drift 0 (and class 3, always)
// is exactly sandGrainGlint — the shipped look is the carrier's origin.
export function sandGrainGlintAt(realmId, x, y, z, tick, offs) {
  const pack = sandGrainPacking(realmId, x, y, z);
  const o = (offs || grainDriftOffsets(realmId, tick))[pack];
  return sandGrainGlint(realmId, x - o.dx, y, z - o.dz);
}
export function grainFieldState(realmId, tick) {
  const offsets = grainDriftOffsets(realmId, tick);
  const wx = weatherFor(realmId);
  return { tick: Math.floor(Number(tick) || 0), drift: grainDriftCells(realmId, tick), offsets,
    gust: windFor(realmId, Math.floor(Number(tick) || 0)).gust, strength: windFor(realmId, Math.floor(Number(tick) || 0)).strength, azimuthDeg: wx.prevailingAzDeg };
}
// GRAIN-WORLD-END

// WATER-SEA-BEGIN
// ---------- WATER (EE 3044 / EE 3045): the realm-edge sea ----------
// Will, verbatim: "just ship water ffs" / "oceanic water." The reading
// of "oceanic" as a realm-edge sea is the DESIGN's (DESIGN-WATER-ee3044
// §1), not Will's text; every value below is DERIVED there. Each sea
// realm has ONE coastline about a scroll from the Arrival (8, 8), on the
// realm's -x/-z quarter (behind the Arrival); past it the ground goes
// down under a sea that never ends — the open half-plane of an endless
// realm. Pure: no clock, no randomness, no view access.
export const SEA_REALMS = ["delta", "willow", "halycon", "nova", "ashfall", "ni-knight", "logos", "elven", "orchid", "plain", "trust", "jenny-codex"]; // EE 3454 SEAS-IN-EVERY-REALM (named extension): seas in every realm — 12 of 14; workshop and blade-guide stay dry by their own records
export const SEA_COAST_DIST = 64, SEA_COAST_WOBBLE = 14, SEA_SHORE_W = 20, SEA_LAND_GUARD = 40;
export const SEA_SURFACE_Y = 11; // cell y as the river's convention: the plane stands at y + 1 = 12
export const SEA_FLOOR_BASE = 4, SEA_FLOOR_SPAN = 3; // floor top block y 4..7 -> depth 4..7 past the shore
export const SEA_FOAM_DEPTH = 1; // the foam line: the shallowest band
export const SEA_MONSTER_MAX_DEPTH = 1; // surface walkers keep to land and the foam line
export function isSeaRealm(realmId) {
  return realmId === "delta" || realmId === "willow" || realmId === "halycon" || realmId === "nova" || realmId === "ashfall" || realmId === "ni-knight" || realmId === "logos" || realmId === "elven" || realmId === "orchid" || realmId === "plain" || realmId === "trust" || realmId === "jenny-codex"; // EE 3454: extended in parallel with SEA_REALMS above — the two literals must agree (asserted in test3.mjs PIN-WATER-SEA-SET)
}
export function seaDirFor(realmId) {
  if (!isSeaRealm(realmId)) return null;
  const az = 180 + (((weatherFor(realmId).prevailingAzDeg % 90) + 90) % 90);
  const r = az * Math.PI / 180;
  return { azimuthDeg: az, dirX: Math.round(Math.cos(r) * 10000) / 10000, dirZ: Math.round(Math.sin(r) * 10000) / 10000 };
}
// Signed distance PAST the coastline (> 0 is seaward), or -Infinity
// off the sea realms and inside the Arrival's land guard.
export function seaBeyond(realmId, x, z) {
  const d = seaDirFor(realmId);
  if (!d) return -Infinity;
  const a = ARRIVAL[realmId] || { x: 8, z: 8 };
  const ox = x - a.x, oz = z - a.z;
  if (ox * ox + oz * oz < SEA_LAND_GUARD * SEA_LAND_GUARD) return -Infinity;
  const s = ox * d.dirX + oz * d.dirZ;
  const coast = SEA_COAST_DIST + SEA_COAST_WOBBLE * (2 * vnoise(`${realmById(realmId).seed}|coast`, x, z, 48) - 1);
  return s - coast;
}
export function seaFloorAt(realmId, x, z) {
  return SEA_FLOOR_BASE + Math.round(SEA_FLOOR_SPAN * vnoise(`${realmById(realmId).seed}|seabed`, x, z, 20));
}
// The shore: over SEA_SHORE_W blocks past the coast the ground eases
// (smoothstep) from its own height to the floor — and never rises.
export function seaShapeHeight(realmId, x, z, h) {
  const b = seaBeyond(realmId, x, z);
  if (!(b > 0)) return h;
  const t = Math.min(1, b / SEA_SHORE_W), e = t * t * (3 - 2 * t);
  const floor = Math.min(h, seaFloorAt(realmId, x, z));
  return Math.min(h, Math.round(h + (floor - h) * e));
}
// Whole blocks of sea over the generated ground (0 off the sea).
export function seaDepthAt(realmId, x, z) {
  if (!isSeaRealm(realmId) || !(seaBeyond(realmId, x, z) > 0)) return 0;
  return Math.max(0, SEA_SURFACE_Y - heightAt(realmId, x, z));
}
// WATER-SEA-END

export function heightAt(realmId, x, z) {
  // EE 2448: the mountain lift layer (worldgen) joins base + wg8
  // delta; the layered height is hard-capped at HEIGHT_CAP (44) so
  // range peaks keep clearance under the CEIL_Y=46 vault band.
  const h = baseHeightAt(realmId, x, z) + deltaH(realmId, x, z) +
    mountainLiftAt(realmId, x, z);
  const hc = h > HEIGHT_CAP ? HEIGHT_CAP : h; // WATER (EE 3044): the capped height, before the sea shapes it
  return isSeaRealm(realmId) ? seaShapeHeight(realmId, x, z, hc) : hc; // WATER (EE 3044): the sea realms' ground goes down under the sea past the coast
}
// Feature-parameter derivations (genChunk dressing only, §3.2):
// the boulder cluster gate and the grove noise cell, keyed to the
// coordinate. Density, trunk, canopy, mode, step and strataPeriod
// stay REALM_GEN's — the named differences stay named.
export function boulderClusterGate(realmId) {
  const c = realmCoord(realmId) || realmCoord("nova");
  return 0.42 + 0.02 * ((c[5] % 5) - 2);
}
export function groveCell(realmId) {
  const c = realmCoord(realmId) || realmCoord("nova");
  return 20 + (c[3] % 5);
}
// The terrain fingerprint (§3.5): heightAt sampled over the fixed
// grid x,z in [320, 384), so an independent verifier can recompute
// the rule and compare against the live world's sampled heights.
export function terrainFingerprint(realmId) {
  let min = Infinity, max = -Infinity, sum = 0;
  const seen = new Set();
  for (let z = 320; z < 384; z++) {
    for (let x = 320; x < 384; x++) {
      const h = heightAt(realmId, x, z);
      if (h < min) min = h;
      if (h > max) max = h;
      sum += h;
      seen.add(h);
    }
  }
  return {
    mode: realmGenParams(realmId).mode,
    min, max, mean: sum / (64 * 64), distinct: seen.size,
    ampDelta: terrainAmpDelta(realmId), cellDelta: terrainCellDelta(realmId),
  };
}

// ---------- wg9: nature generation (F-GAME-9) ------------------------------
// Crystalline trees: in every realm whose canopy form is oak or
// willow, a deterministic 1-in-6 fraction of generated trees (by the
// existing tree hash in genChunk's tree pass) generate as
// crystalline \u2014 BLOCK.CRYSTAL trunk + CRYSTAL canopy in the SAME
// silhouette. Canopy-none and pillar realms: none.
export function isCrystallineTree(realmId, x, z) {
  const g = realmGenParams(realmId);
  if (g.canopy !== "oak" && g.canopy !== "willow") return false;
  const r = realmById(realmId);
  return kernels.hash(`${r.seed}|tree|${x},${z}`) % 6 === 0;
}
// Whether genChunk's tree pass plants a tree at (x, z) \u2014 the same
// gate the pass itself applies (density \u00d7 grove noise, slope,
// dungeon), restated purely so muffin placement can keep clear of
// trees exactly as generated.
function treePlantedAt(realmId, x, z) {
  if (realmId === DUNGEON.realm && inDungeon(x, z)) return false;
  const g = realmGenParams(realmId);
  if (g.canopy === "none" || g.density <= 0) return false;
  const r = realmById(realmId);
  const roll = kernels.hash(`${r.seed}|tree|${x},${z}`) % 1000 / 1000;
  const grove = vnoise(`${r.seed}|grove`, x, z, groveCell(realmId));
  if (roll >= g.density * (0.25 + grove * 1.75)) return false;
  const h = heightAt(realmId, x, z);
  return Math.abs(heightAt(realmId, x + 1, z) - h) <= 1;
}
const _muffinCache = new Map();
// Starstuff muffins: exactly MUFFINS_PER_REALM per realm, in the
// scrolls around Arrival \u2014 deterministically placed by realm seed:
// every candidate column in [-16, 80) x [-16, 80) that is outside
// the Arrival clearing, clear of items (\u00b11) and of trees (the tree
// gate, \u00b11), outside the dungeon, and on gentle ground (slope
// \u2264 1, against the layered heightAt) is ranked by the realm-seed
// muffin hash; the table takes the lowest ranks greedily, at least
// 12 blocks apart. Pure in the realm seed \u2014 same table every visit.
export function muffinSpotsFor(realmId) {
  // The Workshop (EE ~1395) holds no muffins — its only placed
  // things are the crafting tables.
  if (realmId === "workshop") return [];
  // The Blade Guide (F-GAME-52) holds no muffins either — the
  // Guide's ground is an audience, not a hunting ground (the
  // design note's encounter is "not a fight, a cutting-away").
  if (realmId === "blade-guide") return [];
  if (_muffinCache.has(realmId)) return _muffinCache.get(realmId).map((s2) => ({ ...s2 }));
  const r = realmById(realmId) || realmById("nova");
  const id = r.id;
  const a = ARRIVAL[id] || ARRIVAL.nova;
  const cands = [];
  for (let z = -16; z < 80; z++) {
    for (let x = -16; x < 80; x++) {
      if (Math.max(Math.abs(x - a.x), Math.abs(z - a.z)) <= 7) continue; // outside the Arrival clearing
      if (id === DUNGEON.realm && inDungeon(x, z)) continue;
      if (Object.values(ITEM_SPOTS).some((s2) => s2.realmId === id &&
          Math.abs(s2.bx - x) <= 1 && Math.abs(s2.bz - z) <= 1)) continue; // clear of items
      let nearTree = false;
      for (let dz = -1; dz <= 1 && !nearTree; dz++)
        for (let dx = -1; dx <= 1; dx++)
          if (treePlantedAt(id, x + dx, z + dz)) { nearTree = true; break; }
      if (nearTree) continue; // clear of trees
      const h = heightAt(id, x, z);
      if (Math.abs(heightAt(id, x + 1, z) - h) > 1) continue;
      if (Math.abs(heightAt(id, x, z + 1) - h) > 1) continue;
      cands.push({ bx: x, bz: z, rank: kernels.hash(`${r.seed}|muffin|${x},${z}`) });
    }
  }
  cands.sort((p, q) => p.rank - q.rank);
  const picked = [];
  for (const c of cands) {
    if (picked.length >= MUFFINS_PER_REALM) break;
    if (picked.some((s2) => Math.hypot(s2.bx - c.bx, s2.bz - c.bz) < 12)) continue;
    picked.push({ realmId: id, bx: c.bx, bz: c.bz, y: heightAt(id, c.bx, c.bz) + 1 });
  }
  _muffinCache.set(realmId, picked);
  return picked.map((s2) => ({ ...s2 }));
}
const _gummyCache = new Map();
// Gummy-bear home spots: GUMMIES_PER_REALM deterministic spots in
// the first two scrolls of a meadow realm (blocks x in [0, 128),
// z in [0, 64) \u2014 scrolls (0,0) and (1,0)), outside the Arrival
// clearing, ranked by the realm-seed gummy hash, at least 18
// blocks apart. Cell coords (gx, gy) ride the monster-stream idiom.
export function gummySpotsFor(realmId) {
  if (_gummyCache.has(realmId)) return _gummyCache.get(realmId).map((s2) => ({ ...s2 }));
  const r = realmById(realmId) || realmById("nova");
  const id = r.id;
  const a = ARRIVAL[id] || ARRIVAL.nova;
  const cands = [];
  for (let z = 4; z < 60; z += 2) {
    for (let x = 18; x < 120; x += 2) {
      if (Math.max(Math.abs(x - a.x), Math.abs(z - a.z)) <= 7) continue; // clear of the Arrival pad
      if (id === DUNGEON.realm && inDungeon(x, z)) continue;
      cands.push({ bx: x, bz: z, rank: kernels.hash(`${r.seed}|gummy|${x},${z}`) });
    }
  }
  cands.sort((p, q) => p.rank - q.rank);
  const picked = [];
  for (const c of cands) {
    if (picked.length >= GUMMIES_PER_REALM) break;
    if (picked.some((s2) => Math.hypot(s2.bx - c.bx, s2.bz - c.bz) < 18)) continue;
    picked.push({ realmId: id, bx: c.bx, bz: c.bz,
      gx: Math.floor(c.bx / 2), gy: Math.floor(c.bz / 2) });
  }
  _gummyCache.set(realmId, picked);
  return picked.map((s2) => ({ ...s2 }));
}
// The wg9 forms whose home falls in one chunk \u2014 genChunk's muffin
// ground-clearing reads this, and verifiers enumerate by it.

// F-GAME-137 (EE 2281): far spots, sown by the same hash. A scroll
// outside the home boxes gets its spot (or none) from a pure hash of
// (realm seed, scroll coords): DERIVED \u2014 a spot exists when
// hash % 4 === 0 (one scroll in four). Placement follows the home
// pickers' own rules: the mx/my in-scroll cell idiom (6 + hash % 20
// cells), slope <= 1 against heightAt, y = heightAt + 1, and (in
// Nova) outside the Dungeon. Pure: same scroll, same spot, forever.
export function farMuffinSpotFor(realmId, sx, sy) {
  if (realmId === "workshop" || realmId === "blade-guide") return null;
  const r = realmById(realmId) || realmById("nova");
  const id = r.id;
  const h0 = kernels.hash(`${r.seed}|farmuffin|${sx},${sy}`);
  if (h0 % 4 !== 0) return null;
  const gx = sx * LIFE_N + 6 + (kernels.hash(`${r.seed}|farmx|${sx},${sy}`) % 20);
  const gy = sy * LIFE_N + 6 + (kernels.hash(`${r.seed}|farmy|${sx},${sy}`) % 20);
  const bx = gx * 2, bz = gy * 2;
  if (id === DUNGEON.realm && inDungeon(bx, bz)) return null;
  const h = heightAt(id, bx, bz);
  if (Math.abs(heightAt(id, bx + 1, bz) - h) > 1) return null;
  if (Math.abs(heightAt(id, bx, bz + 1) - h) > 1) return null;
  return { realmId: id, bx, bz, y: h + 1 };
}
export function farGummySpotFor(realmId, sx, sy) {
  if (!GUMMY_REALMS.includes(realmId)) return null;
  const r = realmById(realmId) || realmById("nova");
  const id = r.id;
  const h0 = kernels.hash(`${r.seed}|fargummy|${sx},${sy}`);
  if (h0 % 4 !== 0) return null;
  const gx = sx * LIFE_N + 6 + (kernels.hash(`${r.seed}|fargx|${sx},${sy}`) % 20);
  const gy = sy * LIFE_N + 6 + (kernels.hash(`${r.seed}|fargy|${sx},${sy}`) % 20);
  const bx = gx * 2, bz = gy * 2;
  if (id === DUNGEON.realm && inDungeon(bx, bz)) return null;
  const h = heightAt(id, bx, bz);
  if (Math.abs(heightAt(id, bx + 1, bz) - h) > 1) return null;
  if (Math.abs(heightAt(id, bx, bz + 1) - h) > 1) return null;
  return { realmId: id, bx, bz, gx, gy, y: h + 1 };
}
function isHomeScroll(sx, sy) {
  return sx >= -1 && sx <= 1 && sy >= -1 && sy <= 1;
}
export function muffinSpotsInScroll(realmId, sx, sy) {
  if (isHomeScroll(sx, sy)) {
    return muffinSpotsFor(realmId).filter((s2) =>
      scrollOfBlock(s2.bx) === sx && scrollOfBlock(s2.bz) === sy);
  }
  const spot = farMuffinSpotFor(realmId, sx, sy);
  return spot ? [spot] : [];
}
export function muffinSpotsInChunk(realmId, cx, cz) {
  const out = [];
  const sx0 = Math.floor((cx * CHUNK) / SCROLL), sx1 = Math.floor(((cx + 1) * CHUNK - 1) / SCROLL);
  const sy0 = Math.floor((cz * CHUNK) / SCROLL), sy1 = Math.floor(((cz + 1) * CHUNK - 1) / SCROLL);
  for (let sx = sx0; sx <= sx1; sx++) for (let sy = sy0; sy <= sy1; sy++)
    for (const s2 of muffinSpotsInScroll(realmId, sx, sy))
      if (Math.floor(s2.bx / CHUNK) === cx && Math.floor(s2.bz / CHUNK) === cz) out.push(s2);
  return out;
}

// ---------- scroll coordinates -------------------------------------------
// Blocks -> scrolls -> Life cells, all in "global" per-realm coords.

export function scrollOfBlock(b) {
  return Math.floor(b / SCROLL);
}
export function cellOfBlock(b) {
  return Math.floor(b / 2);
}
function scrollKey(realmId, sx, sy) {
  return `${realmId}|${sx},${sy}`;
}

// ---------- the subspace ---------------------------------------------------
// One Subspace holds every realm's live scroll states, the monsters,
// the block overrides (scars), and the inscription log. The game view
// reads generation inputs from here and reports events back here.

export class Subspace {
  constructor() {
    this.scrolls = new Map(); // scrollKey -> ScrollState
    this.monsters = []; // monster records (see spawnMonster)
    this.overrides = new Map(); // realmId -> Map("x,y,z" -> block)
    this.wal = []; // inscription segments, in order
    this.seq = 0;
    this.tickCount = 0;
    this.hatGranted = false;
    this.questDone = false;
    this.growth = new Map(); // "realm|gx,gy" -> 0..1 growth level (ramps, never snaps)
    this.chisel = new Map(); // realmId -> Map("x,y,z" -> 1|2) sub-block shaping
    this.items = []; // placed things (weapon + charms), see ITEM_DEFS
    this.dailyClaimed = new Set(); // date strings whose daily pocket was reached
    this.realmGravity = new Map(); // realmId -> +1|-1: down, remembered per WORLD (v5, feedback #25)
    this._itemsPlaced = new Set(); // realmIds whose (0,0)-scroll items exist
    this.genesisLife = null; // total alive cells when the first scrolls opened
    this._monsterSeq = 0;
    this.gummies = []; // wg9: gummy-bear records (creatures, NOT monsters \u2014 no hp, no fight state)
    this._gummySeq = 0;
    this._muffinsPlaced = new Set(); // wg9: realmIds whose muffin items exist
    this._gummiesEnsured = new Set(); // wg9: realmIds whose gummy spots are spawned
    this.fightEvents = []; // A2-MONSTER: actions/morphs the view applies (hurt, cues)
    this.loginGuard = null; // F-GAME-43: {x, y, ticksLeft} while the login guard holds, else null (armLoginGuard)
    this._nextSpawnTick = 0; // EE 995: the random-rise clock (item 9)
    this.transitPocket = null; // EE 995: the wormhole's room (items 5+6) — set by beginTransit (restored, Attempt 2)
    this.riftLinks = new Map(); // EE 1023: standing rift links, registered by the view (item 1)
    this.tunnels = new Map(); // EE 1034: standing wormholes, key -> record (the chart's resolved set)
    this.geo = new Map(); // P-1: resolved shared geometry, realmId -> Map("x,y,z" -> block) (the chart's record, replayed)
    this.dragonKilled = false; // EE 1034: the dragon flag (Beat 2 sets it; nothing here does yet) — EE 1338: no longer a flight gate
    this.log("genesis", "the chart", "the world is loaded; the dark is counted, not empty");
  }

  log(op, where, detail) {
    this.wal.push({ seq: ++this.seq, op, where, detail });
  }

  // --- scrolls ---------------------------------------------------------

  getScroll(realmId, sx, sy, create = true) {
    const key = scrollKey(realmId, sx, sy);
    let s = this.scrolls.get(key);
    if (!s && create) s = this._createScroll(realmId, sx, sy);
    return s || null;
  }

  _createScroll(realmId, sx, sy) {
    const r = realmById(realmId);
    const seed = kernels.hash(`${r.seed}|scroll|${sx},${sy}`);
    const foam = kernels.foam(seed, LIFE_N, LIFE_N);
    let grid = new Uint8Array(LIFE_N * LIFE_N);
    for (let i = 0; i < foam.length; i++) grid[i] = foam[i] === "=" ? 1 : 0;
    // Pockets arrive already grown: evolve before anyone enters.
    for (let i = 0; i < 12; i++) grid = kernels.life(grid, LIFE_N, LIFE_N);
    const s = {
      realmId, sx, sy, seed,
      grid, // Uint8Array LIFE_N*LIFE_N — the scroll's living state
      gravDir: 1, // +1: down is -y. -1: down is +y (the place remembers)
      born: this.tickCount,
    };
    this.scrolls.set(scrollKey(realmId, sx, sy), s);
    this.log("scroll", `${r.name} ${sx},${sy}`,
      `a page of the chart opens (${this.lifeOf(s)} living cells)`);
    if (this.genesisLife === null) {
      // Baseline for the escalation law, taken once the spawn
      // neighborhood exists (the game ensures 3x3 at boot).
      let total = 0;
      for (const sc of this.scrolls.values()) total += this.lifeOf(sc);
      if (this.scrolls.size >= 9) this.genesisLife = total;
    }
    // Monsters live in subspace from the start: most scrolls hold one.
    // EE 1088 (P-3): the realm's standing bound — a scroll opens its
    // monster only while the realm holds fewer than the cap.
    if (realmId !== "workshop" && realmId !== "blade-guide" &&
        // F-GAME-52: no monsters seed on the Blade Guide's ground —
        // an audience, not a hunting ground (mirrors the Workshop
        // guard, same reason of record).
        kernels.hash(`${r.seed}|mon|${sx},${sy}`) % 100 < 70 &&
        // F-GAME-137 (EE 2281): DELIBERATE DIVERGENCE — the seeding
        // gate reads the LOCAL count, not the realm count. The cap
        // was a density rule wearing a realm-wide counter: under the
        // realm count, a long outward walk emptied the world (after
        // 32 standing monsters, every far scroll opened quiet
        // forever). _realmSurfaceCount / REALM_SURFACE_CAP stand
        // untouched for their other readers (the gummy-respawn gate
        // and the physics-tick local respawn gate), which ask the
        // realm-wide question and keep getting the realm-wide answer.
        this._localSurfaceCount(realmId, sx, sy, 1) < LOCAL_SURFACE_CAP) {
      let gx = sx * LIFE_N + 6 + (kernels.hash(`${r.seed}|mx|${sx},${sy}`) % 20);
      let gy = sy * LIFE_N + 6 + (kernels.hash(`${r.seed}|my|${sx},${sy}`) % 20);
      // F-GAME-43 (EE 1368): home-realm placement clearing — a
      // scroll-spawn monster in Nova may not be placed within the
      // engage radius (24 cells) of the Arrival cell: boot builds
      // a 3x3 neighbourhood, so an uncleared placement could sit
      // ~3 cells from the fox's first breath. Relocation follows
      // the placement hash idiom (fresh salts, same 6-25 in-scroll
      // band); if no tried cell clears the radius, the spawn is
      // suppressed — the scroll opens quiet. Other realms are
      // unchanged (their Arrivals are not the login threshold).
      let placeOk = true;
      if (realmId === "nova") {
        const acx = cellOfBlock(ARRIVAL.nova.x), acy = cellOfBlock(ARRIVAL.nova.z);
        const clears = (x, y) => (x - acx) * (x - acx) + (y - acy) * (y - acy) >=
          FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS;
        if (!clears(gx, gy)) {
          placeOk = false;
          for (let k = 0; k < 40 && !placeOk; k++) {
            const cx = sx * LIFE_N + 6 + (kernels.hash(`${r.seed}|mx2|${sx},${sy}|${k}`) % 20);
            const cy = sy * LIFE_N + 6 + (kernels.hash(`${r.seed}|my2|${sx},${sy}|${k}`) % 20);
            if (clears(cx, cy)) { gx = cx; gy = cy; placeOk = true; }
          }
        }
      }
      // Item #6 (THE CINDER HUSK): an Ashfall scroll that would rise
      // a surface thing rises a husk instead when the scroll's own
      // hash says so (one in four — see huskRises).
      const riseKind = realmId === "ashfall" && huskRises(r.seed, sx, sy)
        ? "husk"
        : realmId === "nova" && flickerRises(r.seed, sx, sy)
          ? "flicker" // THE FLICKER: a Nova Prime scroll that would rise a surface thing rises a flicker instead when its hash says so (one in five — see flickerRises)
          : realmId === "nova" && bouncerRises(r.seed, sx, sy)
            ? "bouncer" // THE BOUNCER: a Nova Prime scroll that would rise a surface thing rises a bouncer instead when its hash says so (one in four — see bouncerRises); placed AFTER the flicker branch, so in Nova Prime the flicker keeps precedence and the bouncer's effective rise is (4/5)x(1/4) = 1/5 — every other realm's chain is untouched
            : realmId === "nova" && smallOneRises(r.seed, sx, sy)
              ? "smallone" // THE SMALL ONE: a Nova Prime scroll that would rise a surface thing rises a small one instead when its hash says so (one in four — see smallOneRises); placed AFTER the bouncer branch, so in Nova Prime the flicker and the bouncer keep precedence and the small one's effective rise is (4/5)x(3/4)x(1/4) = 3/20 — every other realm's chain is untouched
          : realmId === "delta" && undercutRises(r.seed, sx, sy)
            ? "undercut" // THE UNDERCUT: a Delta Wood scroll (the channel realm) that would rise a surface thing rises an undercut instead when its hash says so (one in four — see undercutRises)
            : realmId === "trust" && stratumRises(r.seed, sx, sy)
            ? "stratum" // THE STRATUM: a Trust Fall scroll that would rise a surface thing rises a stratum instead when its hash says so (one in four — see stratumRises)
            : realmId === "elven" && mossRises(r.seed, sx, sy)
            ? "moss" // THE MOSS: an Elven Path scroll that would rise a surface thing rises a moss instead when its hash says so (one in four — see mossRises); placed BEFORE the thicket branch, so in Elven the thicket's effective rise is 3/16 and the surface fallback 9/16 — every other realm's chain is untouched
            : realmId === "elven" && thicketRises(r.seed, sx, sy)
            ? "thicket" // THE THICKET: an Elven Path scroll that would rise a surface thing rises a thicket instead when its hash says so (one in four — see thicketRises)
            : realmId === "willow" && witheRises(r.seed, sx, sy)
            ? "withe" // THE WITHE: a Best Willow scroll that would rise a surface thing rises a withe instead when its hash says so (one in four — see witheRises)
            : realmId === "orchid" && bloomRises(r.seed, sx, sy)
            ? "bloom" // THE BLOOM: an Orchid Flow scroll that would rise a surface thing rises a bloom instead when its hash says so (one in four — see bloomRises)
            : realmId === "plain" && reachRises(r.seed, sx, sy)
            ? "reach" // THE REACH: a Plain View scroll that would rise a surface thing rises a reach instead when its hash says so (one in four — see reachRises)
            : realmId === "halycon" && paleRises(r.seed, sx, sy)
            ? "pale" // THE PALE: a Halycon Vector scroll that would rise a surface thing rises a pale instead when its hash says so (one in four — see paleRises)
            : realmId === "ni-knight" && pillarRises(r.seed, sx, sy)
            ? "pillar" // THE PILLAR: a Ni-Knight scroll that would rise a surface thing rises a pillar instead when its hash says so (one in four — see pillarRises); placed BEFORE the bracehold branch, so in Ni-Knight the bracehold's effective rate is 3/16 while Logos keeps 1/4
            : realmId === "logos" && mesaRises(r.seed, sx, sy)
            ? "mesa" // THE MESA: a Logos Prime scroll that would rise a surface thing rises a mesa instead when its hash says so (one in four — see mesaRises); placed BEFORE the bracehold branch, so in Logos the bracehold's effective rate is 3/16 while Ni-Knight keeps its pillar-set 3/16 — the two terrace realms end symmetric
            : (realmId === "ni-knight" || realmId === "logos") && braceholdRises(r.seed, sx, sy)
            ? "bracehold" : "surface"; // THE BRACEHOLD: a Ni-Knight or Logos Prime scroll (the two terrace realms) that would rise a surface thing rises a bracehold instead when its hash says so (one in four — see braceholdRises)
      if (placeOk) this.spawnMonster(realmId, gx, gy, riseKind);
    }
    if (realmId === DUNGEON.realm && sx === 0 && sy === 0) {
      this.spawnMonster(realmId, DUNGEON.guardianCell.gx, DUNGEON.guardianCell.gy,
        "guardian");
    }
    if (sx === 0 && sy === 0 && !this._itemsPlaced.has(realmId)) {
      this._itemsPlaced.add(realmId);
      for (const def of Object.values(ITEM_DEFS)) {
        const spot = ITEM_SPOTS[def.kind];
        if (spot.realmId !== realmId) continue;
        this.items.push({
          id: def.kind, kind: def.kind, realmId,
          bx: spot.bx, bz: spot.bz, y: spot.y ?? null, taken: false,
        });
      }
    }
    // wg9: starstuff muffins \u2014 placed items in the same idiom,
    // exactly MUFFINS_PER_REALM per open realm, from the deterministic
    // placement table (muffinSpotsFor, below).
    if (sx === 0 && sy === 0 && !this._muffinsPlaced.has(realmId)) {
      this._muffinsPlaced.add(realmId);
      const r0 = realmById(realmId);
      if (r0 && r0.open) {
        muffinSpotsFor(realmId).forEach((spot, i) => {
          this.items.push({
            id: `muffin-${realmId}-${i}`, kind: "muffin", realmId,
            bx: spot.bx, bz: spot.bz, y: null, taken: false,
          });
        });
      }
    }
    // wg9: gummy bears \u2014 guaranteed presence in meadow realms once
    // either of the first two scrolls (0,0) / (1,0) has opened.
    if ((sx === 0 && sy === 0) || (sx === 1 && sy === 0)) this.ensureGummies(realmId);
    // F-GAME-137 (EE 2281): far pickups ride the scroll's own opening.
    // A far scroll's muffin stands as a placed item exactly as home
    // muffins do; a far scroll's gummy bear ambles in through the
    // same spawnGummyBear path the home spots feed (its spot key is
    // the far scroll's own, so ensureGummies' home roll never sees
    // it). Home scrolls are untouched — their tables above stand.
    if (!isHomeScroll(sx, sy)) {
      const r0 = realmById(realmId);
      if (r0 && r0.open) {
        for (const spot of muffinSpotsInScroll(realmId, sx, sy)) {
          this.items.push({
            id: `muffin-far-${realmId}-${sx},${sy}`, kind: "muffin", realmId,
            bx: spot.bx, bz: spot.bz, y: null, taken: false,
          });
        }
      }
      const gspot = farGummySpotFor(realmId, sx, sy);
      if (gspot) this.spawnGummyBear(realmId, gspot.gx, gspot.gy, `far:${sx},${sy}`);
    }
    return s;
  }

  // Take a placed thing. Returns the def exactly once; after that the
  // thing is yours and the place no longer holds it. The taking is
  // inscribed — written outlasts shown, for gear as for scars.
  pickupItem(id) {
    const it = this.items.find((i) => i.id === id && !i.taken);
    if (!it) return null;
    it.taken = true;
    const def = ITEM_DEFS[it.kind] || (it.kind === "muffin" ? MUFFIN_DEF : null);
    if (it.kind === "muffin") {
      // wg9: consumption inscribed via the existing override
      // mechanism \u2014 an AIR override at the muffin's ground cell,
      // which genChunk honors on every regeneration this visit.
      this.setOverride(it.realmId, it.bx, heightAt(it.realmId, it.bx, it.bz) + 1, it.bz, BLOCK.AIR);
    }
    this.log("pickup", realmById(it.realmId).name,
      `${def.name} is taken up — ${def.blurb}`);
    return def;
  }
  itemAt(realmId, bx, bz, radius = 1.6) {
    for (const it of this.items) {
      if (it.taken || it.realmId !== realmId) continue;
      if (Math.abs(it.bx + 0.5 - bx) <= radius && Math.abs(it.bz + 0.5 - bz) <= radius) {
        return it;
      }
    }
    return null;
  }

  // --- wg9: gummy bears (creatures, NOT monsters) ------------------
  // They ride the monster stream's substrate idiom (spawn records in
  // cell coords with a home, wander in the physics tick, the realm
  // population bound consulted at spawn) but live in their OWN roll:
  // this.gummies, never this.monsters. They carry no hp, no fight
  // ticks, no engaged/aggro state \u2014 strikeMonster, _fightTick and
  // the fightEvents stream can never see them, so no fight record
  // of any kind can name one.
  spawnGummyBear(realmId, gx, gy, spot = -1) {
    const g = {
      id: ++this._gummySeq, kind: "gummy", realmId, gx, gy, pgx: gx, pgy: gy, // F-GAME-127: prev cell born equal to curr
      hx: gx, hy: gy, spot, alive: true, gentle: true,
    };
    this.gummies.push(g);
    this.log("gummy", `${realmById(realmId).name} ${gx * 2 + 1},${gy * 2 + 1}`,
      "a gummy bear ambles into the meadow \u2014 soft, translucent, and entirely unbothered");
    return g;
  }
  // Maintain the guaranteed presence: GUMMIES_PER_REALM living bears
  // at their deterministic home spots (gummySpotsFor) in every
  // meadow realm, subject to the realm's standing surface bound
  // (the REALM_SURFACE_CAP idiom the monster stream consults).
  ensureGummies(realmId) {
    if (!GUMMY_REALMS.includes(realmId)) return [];
    const spots = gummySpotsFor(realmId);
    const out = [];
    for (let i = 0; i < spots.length; i++) {
      let g = this.gummies.find((x) => x.alive && x.realmId === realmId && x.spot === i);
      if (!g) {
        if (this._realmSurfaceCount(realmId) + this.gummies.filter((x) => x.alive && x.realmId === realmId).length >= REALM_SURFACE_CAP) break;
        g = this.spawnGummyBear(realmId, spots[i].gx, spots[i].gy, i);
      }
      out.push(g);
    }
    this._gummiesEnsured.add(realmId);
    return out;
  }
  _gummyStepAway(g, player) {
    const pcx = cellOfBlock(player.bx), pcy = cellOfBlock(player.bz);
    const dx = g.gx - pcx, dy = g.gy - pcy;
    const axes = (dx === 0 && dy === 0) ? [[1, 0], [0, 1]]
      : Math.abs(dx) >= Math.abs(dy)
      ? [[Math.sign(dx), 0], [0, Math.sign(dy)]]
      : [[0, Math.sign(dy)], [Math.sign(dx), 0]];
    for (const [mx, my] of axes) {
      if (!mx && !my) continue;
      const nx = g.gx + mx, ny = g.gy + my;
      if (this._monsterPassable(g, nx, ny)) { g.gx = nx; g.gy = ny; return true; }
    }
    return false;
  }
  // The gummy tick: wander slowly near home; when the fox comes
  // within 2 blocks, amble away a few blocks. Nothing else \u2014 no
  // hunt, no engagement, no fight clock.
  _gummyTick(player) {
    if (player) this.ensureGummies(player.realmId);
    for (const g of this.gummies) { g.pgx = g.gx; g.pgy = g.gy; } // F-GAME-127: prev-cell snapshot, once per tick, before any gummy movement
    for (const g of this.gummies) {
      if (!g.alive) continue;
      if (player && player.realmId === g.realmId) {
        const bx = g.gx * 2 + 1, bz = g.gy * 2 + 1;
        const dist = Math.hypot(bx - player.bx, bz - player.bz);
        if (dist <= 2) {
          for (let s2 = 0; s2 < 2; s2++) if (!this._gummyStepAway(g, player)) break;
          continue;
        }
      }
      if ((this.tickCount + g.id) % 4 !== 0) continue; // slow wander
      const dir = kernels.hash(`gummy|${this.tickCount}|${g.id}`) % 4;
      const dirs = [[1, 0], [-1, 0], [0, 1], [0, -1]];
      const nx = g.gx + dirs[dir][0], ny = g.gy + dirs[dir][1];
      if (Math.abs(nx - g.hx) > 6 || Math.abs(ny - g.hy) > 6) continue;
      const a = ARRIVAL[g.realmId] || ARRIVAL.nova;
      if (Math.max(Math.abs(nx * 2 + 1 - a.x), Math.abs(ny * 2 + 1 - a.z)) <= 5) continue; // keep clear of the Arrival pad
      if (this._monsterPassable(g, nx, ny)) { g.gx = nx; g.gy = ny; }
    }
  }

  // The growth level of one global cell (0 when nothing grows there).
  growthAt(realmId, gx, gy) {
    return this.growth.get(`${realmId}|${gx},${gy}`) || 0;
  }

  lifeOf(scroll) {
    let n = 0;
    for (let i = 0; i < scroll.grid.length; i++) n += scroll.grid[i];
    return n;
  }
  totalLife() {
    let n = 0;
    for (const s of this.scrolls.values()) n += this.lifeOf(s);
    return n;
  }
  // The escalation law, demo measure: monster speed follows the size
  // of the living world — Life-cell total across opened scrolls.
  monsterSpeed() {
    if (this.genesisLife === null) return 1;
    return this.totalLife() >= this.genesisLife * 2 ? 2 : 1;
  }

  // Read one Life cell in GLOBAL cell coords (crosses scroll borders
  // transparently — this is what makes the physics non-local).
  cellAlive(realmId, gx, gy, create = false) {
    const sx = Math.floor(gx / LIFE_N), sy = Math.floor(gy / LIFE_N);
    const s = this.getScroll(realmId, sx, sy, create);
    if (!s) return 0;
    const lx = gx - sx * LIFE_N, ly = gy - sy * LIFE_N;
    return s.grid[ly * LIFE_N + lx];
  }
  // Density of living cells in the 3x3 neighborhood of a global cell.
  cellDensity(realmId, gx, gy) {
    let n = 0;
    for (let dy = -1; dy <= 1; dy++)
      for (let dx = -1; dx <= 1; dx++)
        n += this.cellAlive(realmId, gx + dx, gy + dy, false);
    return n;
  }

  // --- physics tick ------------------------------------------------------
  // One tick of the world's own physics, all of it in subspace:
  //   1. Life steps on every live scroll, with neighbor counts read
  //      across scroll borders (non-local coupling — a birth on your
  //      edge can be caused by cells in the next scroll).
  //   2. Monsters step toward the player (largest-gap axis), in cell
  //      space; crossing a scroll border is a press-in, and is logged.
  //   3. Visibility phases advance (a monster is *there* — visible and
  //      dangerous — one phase in three: its slice agreeing with yours).
  // player: {realmId, bx, bz} in block coords, or null.
  //
  // v5 (feedback #8): the tick is LOCAL. With a player present, only
  // the scrolls in the player's neighborhood (their realm, within one
  // scroll in every direction) step Life and growth; scrolls farther
  // off sleep, and catch up in bounded steps when the neighborhood
  // reaches them again — the dormancy PHYSICS Law 5's engine note
  // already proposed for monsters, applied to the whole physics.
  // With no player (tests, tools), every scroll steps, as before.
  tick(player) {
    this.tickCount++;
    let live = [...this.scrolls.values()];
    if (player) {
      const psx = scrollOfBlock(player.bx), psy = scrollOfBlock(player.bz);
      const active = [];
      for (const s of live) {
        let near = s.realmId === player.realmId &&
          Math.abs(s.sx - psx) <= 1 && Math.abs(s.sy - psy) <= 1;
        if (!near && this.riftLinks.size) {
          // EE 1023 (item 1): a stitched scroll — an end of a
          // standing rift — steps too, though it is nowhere near
          // the fox. The door keeps both its ends alive.
          for (const L of this.riftLinks.values()) {
            if ((s.realmId === L.aRealm && s.sx === L.asx && s.sy === L.asy) ||
                (s.realmId === L.bRealm && s.sx === L.bsx && s.sy === L.bsy)) {
              near = true;
              break;
            }
          }
        }
        if (near) {
          // Catch-up: a scroll that slept steps its own Life forward
          // in bounded strides (its borders read as they are now —
          // an approximation the growth ramp forgives), then rejoins
          // the coupled step below.
          const missed = s.missedTicks || 0;
          if (missed > 0) {
            const strides = Math.min(missed, 24);
            for (let i = 0; i < strides; i++) {
              s.grid = kernels.life(s.grid, LIFE_N, LIFE_N);
            }
            s.missedTicks = 0;
          }
          active.push(s);
        } else {
          s.missedTicks = (s.missedTicks || 0) + 1;
        }
      }
      live = active;
    }
    // Life, coupled. Snapshot the stepping grids first so every
    // active scroll steps from the same instant; a sleeping
    // neighbor's border reads its last state.
    const snaps = new Map();
    for (const s of live) snaps.set(scrollKey(s.realmId, s.sx, s.sy), s.grid);
    const aliveIn = (realmId, gx, gy) => {
      const sx = Math.floor(gx / LIFE_N), sy = Math.floor(gy / LIFE_N);
      const g = snaps.get(scrollKey(realmId, sx, sy)) ||
        (this.getScroll(realmId, sx, sy, false) || {}).grid;
      if (!g) return 0;
      return g[(gy - sy * LIFE_N) * LIFE_N + (gx - sx * LIFE_N)];
    };
    for (const s of live) {
      const next = new Uint8Array(LIFE_N * LIFE_N);
      const ox = s.sx * LIFE_N, oy = s.sy * LIFE_N;
      for (let ly = 0; ly < LIFE_N; ly++) {
        for (let lx = 0; lx < LIFE_N; lx++) {
          const gx = ox + lx, gy = oy + ly;
          let n = 0;
          for (let dy = -1; dy <= 1; dy++)
            for (let dx = -1; dx <= 1; dx++) {
              if (dx === 0 && dy === 0) continue;
              n += aliveIn(s.realmId, gx + dx, gy + dy);
            }
          const alive = s.grid[ly * LIFE_N + lx] !== 0;
          next[ly * LIFE_N + lx] = alive ? (n === 2 || n === 3 ? 1 : 0) : n === 3 ? 1 : 0;
        }
      }
      s.grid = next;
    }
    const pcxG = player ? cellOfBlock(player.bx) : 0;
    const pcyG = player ? cellOfBlock(player.bz) : 0;
    // Growth: the accelerator, not the switch (feedback #6). Every
    // living cell carries a growth level that leans a few percent
    // per tick toward what the local pattern would support — dense
    // Life and hard neighbor pressure raise the target; a thinning
    // pattern lowers it, and the growth ebbs just as gradually.
    // Generation reads the level, so features creep and recede over
    // ~half a minute of ticks instead of popping.
    for (const s of live) {
      const ox = s.sx * LIFE_N, oy = s.sy * LIFE_N;
      const pcache = new Map();
      for (let ly = 0; ly < LIFE_N; ly++) {
        for (let lx = 0; lx < LIFE_N; lx++) {
          const gx = ox + lx, gy = oy + ly;
          const density = this.cellDensity(s.realmId, gx, gy);
          let target = Math.max(0, (density - 3) / 4);
          const pressure = borderPressure(this, s.realmId, gx, gy, pcache);
          if (pressure >= 0.45) target = Math.max(target, pressure);
          // EE 1023 (item 7): the overworld's geometry shifts
          // subtly as the fox TRAVERSES it. A moving fox lends the
          // cells around his path a growth floor — bloom and
          // crystal creep up along the walked country through this
          // same ramp and the same mesher, and ebb once he has
          // passed. Standing still lends nothing.
          if (player && player.pace > 0 && s.realmId === player.realmId &&
              Math.max(Math.abs(gx - pcxG), Math.abs(gy - pcyG)) <= TRAVERSAL_CELLS) {
            const lend = TRAVERSAL_GROWTH_FLOOR * Math.min(1, player.pace / 3);
            if (lend > target) target = lend;
          }
          const key = `${s.realmId}|${gx},${gy}`;
          const cur = this.growth.get(key) || 0;
          if (target === 0 && cur === 0) continue;
          const next = cur + (target - cur) * 0.07;
          if (next < 0.01 && target === 0) this.growth.delete(key);
          else this.growth.set(key, next);
        }
      }
    }
    // Monsters. A thing of the dark hunts the ground it haunts —
    // and only that ground. (Playtest 1, 2026-11-22: homing had no
    // range limit and nothing ever despawned, so every scroll a
    // player ever visited converged on the fox — a fleeing,
    // non-fighting player died twice in a 7-minute watch, and
    // exploration itself was the punishment. Mario's worlds are
    // safe to wander; the threat must be local.) Within its haunt
    // a monster steps toward the player; beyond it, the
    // monster drifts back to where it rose and rests there. The
    // haunt radius is FAMILIAR_RANGE_CELLS (24 cells since
    // F-GAME-33, three quarters of a scroll): a thing engages
    // when it is a presence in the fox's vicinity, and — the
    // other half of F-GAME-33 — engagement now ENDS again (see
    // the disengage block below): outdistance a thing and it
    // lets go, turns home, and can rest and sink like a thing
    // that never engaged. Fox Vision reads the same constant: the
    // range a familiar can hunt the fox over is the range the
    // fox's Vision returns the gaze across.
    //
    // v5 (feedback #1): and things DO leave. A monster that has
    // rested at its rise-place, unwatched, for a long while sinks
    // back into the dark it came from — the record goes, the place
    // keeps only what was written in it (scars stay; a cleared
    // ground stays cleared). The dead are reaped on the same
    // schedule: a struck-out record lingers ~a minute so the view
    // can finish with it, then it is gone from the roll. Neither
    // ever happens near the player: "unwatched" means the player
    // is in another realm or at least two scrolls away.
    this._gummyTick(player); // wg9: gummy bears wander / amble away — no fight state is touched
    // F-GAME-43: the login guard's life — it ends the first tick
    // the fox leaves its radius, or when its ticks run out.
    let guardOn = false;
    if (player && this.loginGuard) {
      const g = this.loginGuard;
      const gdx = cellOfBlock(player.bx) - g.x, gdy = cellOfBlock(player.bz) - g.y;
      if (gdx * gdx + gdy * gdy > FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS ||
          --g.ticksLeft <= 0) this.loginGuard = null;
      guardOn = !!this.loginGuard;
    }
    // F-GAME-127 (EE 2025): prev-state snapshot — ONCE per tick, for
    // every alive monster, BEFORE any movement this tick (hunt, fight
    // and search can all move a body in one tick; the snapshot is the
    // tick's single prev sample, never re-taken per move call).
    for (const m of this.monsters) {
      if (!m.alive) continue;
      m.ppx = m.px !== undefined ? m.px : m.gx;
      m.ppy = m.py !== undefined ? m.py : m.gy;
      m.pheading = m.heading;
    }
    const speed = this.monsterSpeed();
    // EE 1034 (item 3): the fox's travel this tick, for intercepts.
    if (player) {
      const pvx = cellOfBlock(player.bx), pvy = cellOfBlock(player.bz);
      this._playerVel = this._playerCell
        ? { x: pvx - this._playerCell.x, y: pvy - this._playerCell.y }
        : { x: 0, y: 0 };
      this._playerCell = { x: pvx, y: pvy };
    }
    for (const m of this.monsters) {
      if (!m.alive) continue;
      if ((m.strikeFlinchTicks || 0) > 0) m.strikeFlinchTicks--; // F-GAME-95: the reaction timer counts down for EVERY kind (incl. the wisp and the guardian, which the loop below treats specially) — visual only, no motion reads it
      if (m.kind === "wisp") continue; // it waits where it was set; it is for learning on
      if (m.aggro && m.aggroTicks !== undefined && --m.aggroTicks <= 0) m.aggro = false;
      // P-4: the flute snare counts down in ticks, beside the
      // aggro grudge; `snared` is this tick's truth, read before
      // the count falls so a fresh snare slows its first tick.
      const snared = m.kind !== "husk" && (m.snareTicks || 0) > 0; // Item #6: the husk is deaf — a stamped snare field never slows it
      if (snared) m.snareTicks--;
      if (!m.engaged) m.phase = (m.phase + 1) % 3; // engaged things hold their phase: they are THERE
      if (!player || player.realmId !== m.realmId) continue;
      if (m.hx === undefined) { m.hx = m.gx; m.hy = m.gy; }
      const pcx = cellOfBlock(player.bx), pcy = cellOfBlock(player.bz);
      const ddx = pcx - m.gx, ddy = pcy - m.gy;
      // EE 1037 (item 3): the Shadow keeps its own counsel — while
      // the fox is in its realm its fight is the state machine
      // below, not the generic hunt. (When the tick presents no
      // player — a featured introduction — the loop has already
      // continued above, so the fight holds its breath like
      // everything else.)
      if ((m.recoilTicks || 0) > 0) m.recoilTicks--; // A2-MONSTER: the flinch counts down for every kind
      if ((m.deathBandTicks || 0) > 0) m.deathBandTicks = deathBandStep(m.deathBandTicks); // M2 row 95 (EE 3007, DERIVED): the death band's hold counts down beside the flinch — and releases at 0
      if (nocturnalStateFor(m.kind, this.phaseEE).resting) continue; // L6 (EE 2972): a nocturnal kind in its day sleep stays in place — no move, no engage, no strike, and its fight clock does not kindle
      if (m.kind === "guardian") { if (m.engaged || m.aggro) this._fightTick(m, pcx, pcy); this._guardianTick(m, pcx, pcy); continue; }
      // F-GAME-42 (EE 1368): the hysteresis window — while it
      // runs, the thing neither engages, hunts, nor fights the
      // fox, unless the fox closes inside REENGAGE_CLOSE_CELLS,
      // which clears the window on the spot (his choice to fight).
      let heldOff = false;
      if (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale" || m.kind === "pillar" || m.kind === "mesa" || m.kind === "moss" || m.kind === "bouncer" || m.kind === "smallone") {
        if ((m.reengageTicks || 0) > 0) {
          if (ddx * ddx + ddy * ddy <= REENGAGE_CLOSE_CELLS * REENGAGE_CLOSE_CELLS) m.reengageTicks = 0;
          else m.reengageTicks--;
        }
        heldOff = (m.reengageTicks || 0) > 0;
      }
      // EE 995 (item 9): entering the player's sphere ENGAGES a
      // surface thing of the dark — its phase pins to visible,
      // the strike can always find it, and the reaper below will
      // never sink it back WHILE it stays engaged. F-GAME-33:
      // what has found you stays — until you leave it behind
      // (the disengage block immediately below).
      if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale" || m.kind === "pillar" || m.kind === "mesa" || m.kind === "moss" || m.kind === "bouncer") && !m.engaged && !heldOff && !guardOn &&
          ddx * ddx + ddy * ddy <= FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS) {
        m.engaged = true;
        m.phase = 0;
        m.heading = Math.atan2(ddy, ddx); // F-GAME-41: the heading is born facing the fox it just found
        m.commitTx = null; m.commitTy = null; m.commitTicks = 0; // F-GAME-97: a fresh engagement starts a fresh committed line
        m.stalkPauseTicks = 0; m.stalkPaused = false; // F-GAME-97: and may take its stalker's pause again
        this.log("engage", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
          "the dark thing has entered the fox's sphere — it will not fade now");
      }
      // F-GAME-33 (EE 1328): engagement ENDS. A thing the fox has
      // outdistanced — beyond the engage radius for DISENGAGE_TICKS
      // consecutive ticks, or beyond DISENGAGE_HARD_MULT x the
      // radius at once — lets go: _disengage clears the latch with
      // its fight clock and the pack's memory, and the branches
      // below then treat it as a thing that never engaged (search
      // memory gone, it drifts home; the reaper may sink it there).
      // EE 1368 (F-GAME-42) STRENGTHENING: the range break applies
      // EVEN WHILE the strike-grudge burns — a4cda5f exempted
      // aggro, and at the pursuit cap that exemption held a fleeing
      // fox in a fight for the grudge's whole 300 ticks. Aggro
      // memory itself is untouched (AGGRO_TICKS unchanged, the
      // grudge flag keeps its own clock); it may remember the fox,
      // it may not hold a pursuit: _disengage gates pursuit behind
      // the REENGAGE_TICKS hysteresis. The count is in-realm only:
      // this block sits below the in-realm continue, so leaving
      // the realm pauses it, exactly as it pauses the fight clock.
      // F-GAME-44 (EE 1446): the flicker stands in this list now.
      // It has always ENGAGED like the others (the engage list above
      // names it) but could never let go by distance, so an engaged
      // flicker's fight clock fed on indefinitely. It likewise joins
      // the hysteresis countdown above and the login-guard clear in
      // armLoginGuard: _disengage opens the REENGAGE window for
      // every kind it releases, and the window must be able to run
      // out for the release to mean what it means for the others.
      if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale" || m.kind === "pillar" || m.kind === "mesa" || m.kind === "moss" || m.kind === "bouncer" || m.kind === "smallone") && (m.engaged || m.aggro)) {
        const rr = FAMILIAR_RANGE_CELLS, hard = rr * DISENGAGE_HARD_MULT;
        if (ddx * ddx + ddy * ddy > hard * hard) {
          this._disengage(m);
        } else if (ddx * ddx + ddy * ddy > rr * rr) {
          m.beyondTicks = (m.beyondTicks || 0) + 1;
          if (m.beyondTicks >= DISENGAGE_TICKS) this._disengage(m);
        } else {
          m.beyondTicks = 0;
        }
      }
      if ((m.reengageTicks || 0) > 0) heldOff = true; // a break this tick holds off this tick's hunt too
      // EE 1023 (item 3): an aggroed thing hunts from ANY range —
      // the haunt radius is for the unprovoked — and steps faster.
      // F-GAME-42/43 gates: not while held off by the hysteresis,
      // and not while the login guard holds.
      let facedThisTick = false; // F-GAME-97: single-turn discipline — the heading turns at most once per tick, at the F-GAME-41 cap
      if ((ddx * ddx + ddy * ddy <= FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS || m.aggro) && !heldOff && !guardOn) {
        // F-GAME-33: NO INTERCEPT. EE 1034 aimed an engaged or
        // aggroed thing at where the fox was GOING (his cell plus
        // his last tick's travel); a thing now aims at the cell
        // the fox stands on — a chase that can be dodged is a
        // fight, one that cuts off every line is a tax. A STALKER
        // also runs while the fox is far (one step more beyond 6
        // cells); close in, it walks.
        // F-GAME-41: the aim is then bent through the heading —
        // the heading turns toward the fox's cell by at most
        // MONSTER_TURN_RAD_PER_TICK and the steps run at an aim
        // cell along the heading, so the path curves smoothly
        // (wall-slides preserved: _monsterStep still chooses the
        // step) and can never jink or reverse faster than the cap.
        let tx = pcx, ty = pcy;
        let steps = speed + (m.aggro ? 1 : 0) + ((m.fightStage || 0) >= 2 ? 1 : 0); // A2-MONSTER: an Unbound/Molten/Heart-Bared thing pursues a step faster
        if (m.role === "stalker" && ddx * ddx + ddy * ddy > 36) steps += 1;
        // THE FLICKER (EE 1365 targetability): its speed lives ONLY in
        // transit. While hunting at range it bursts toward a target
        // captured at the burst's start (no mid-burst re-aim, no
        // erratic turns; correction happens on the prowl, and the
        // next burst captures afresh).
        // WHISTLER-REWORK (EE 3044): the beat's second half is the
        // SHIFT, no longer a stop — he slides across the line to the
        // fox at prowl pace, the side flipping each beat, his facing
        // on the fox. Engaged with the fox within strike reach he does
        // not burst — he CIRCLES: the ring of the fox's eight
        // neighbour cells, one cell further round each tick, at the
        // hunt pace, facing the fox (strike reach and arc stand).
        let flickerTransit = false;
        if (m.kind === "flicker") {
          const cheb = Math.max(Math.abs(ddx), Math.abs(ddy));
          const clk = m._flickerClock || 0;
          if (!(m.engaged && cheb <= 2)) {
            flickerTransit = true;
            const cyc = flickerCycleTicks(snared);
            const pos = clk % cyc;
            const bursting = pos < FLICKER_BURST_TICKS;
            m._flickerBursting = bursting;
            m._flickerClock = clk + 1;
            if (!bursting) {
              this._monsterKinematics(m);
              const aim = flickerShiftAim(m.px, m.py, pcx, pcy, flickerShiftSide(clk, snared));
              tx = aim.x; ty = aim.y;
              steps = flickerProwlPace(speed, snared);
            } else {
              if (pos === 0 || !m._flickerTarget) m._flickerTarget = { x: pcx, y: pcy };
              tx = m._flickerTarget.x; ty = m._flickerTarget.y;
              steps = flickerDashPace(speed, snared); // snared: ordinary glimmer pace; else double pace
            }
          } else {
            m._flickerBursting = false;
            m._flickerClock = clk + 1;
            const ring = flickerRingPoint(pcx, pcy, 1, clk);
            tx = ring.x; ty = ring.y;
          }
        }
        steps = Math.min(steps, PURSUIT_CAP_CELLS); // F-GAME-33: every modifier composes UNDER the cap — as a DESIRED-velocity ceiling (F-GAME-51): v' = v + a never overshoots the desired velocity, so the cap is a true |v| invariant and escape at a run stays real (the pace factors below only ever take pace away)
        // REBASE EE 1373 (Flicker x tuning composition): the turn
        // is taken AFTER the flicker block above, so a bursting
        // flicker's heading bends toward its CAPTURED target cell
        // — the burst is never re-aimed mid-burst — while every
        // other kind turns toward the fox's own cell exactly as
        // F-GAME-33/41 wrote it. F-GAME-51: movement itself no
        // longer reads the aim cell — steering aims at the target
        // and the bounded acceleration does the curving; the
        // heading still turns at the cap so facing and travel
        // stay married.
        this._turnMonster(m, m.kind === "flicker" ? pcx : tx, m.kind === "flicker" ? pcy : ty); // F-GAME-97: FACING turns toward the fox's own cell — for a bursting flicker that is NOT its movement aim (the burst still runs at the captured target below; movement never read the heading), so an engaged thing's front tracks the fox even in transit
        facedThisTick = true;
        // F-GAME-51: the composed steps become a desired PACE, and
        // the step-split accumulators (snare x0.5, husk x0.5,
        // bracehold x0.5, composing multiplicatively) become pace
        // FACTORS on that desired velocity — the same average pace
        // over any window, exact continuously instead of by
        // integer carry. (snaredSteps / huskSteps / braceholdSteps
        // stay exported and pinned as pure functions; movement
        // reads the factor.)
        let pace = steps;
        if (m.kind === "husk") pace = steps * SNARE_FACTOR; // Item #6: slow by nature — half pace, and half spool (A = 0.5)
        else if (m.kind === "bracehold") { pace = steps * SNARE_FACTOR; if (snared) pace *= SNARE_FACTOR; } // THE BRACEHOLD: the slowest hunter — half pace by nature; and it HEARS the flute (unlike the husk), so a snare halves its pace again (x0.25 snared)
        else if (m.kind === "flicker" && flickerTransit) { /* flicker transit pace already set above (the burst pace, or 0 on the stop) — the snare's factor must not re-split it */ }
        else if (snared) pace = steps * SNARE_FACTOR;
        // ONE integration toward the target — the fox's cell, or
        // the flicker's captured burst target. The constraint pass
        // inside _monsterMove holds the F-GAME-44 bubble: the body
        // presses to the adjacent cell and settles there, still
        // wanting — it never stops wanting against a living target.
        // F-GAME-97 APPROACH: the committed line and the stalker's
        // pause, inside the shipped accel model. The aim cell is the
        // commit target (see the constants); the pause sets pace 0
        // through this same move, so the body brakes inside the
        // model and its facing (turned above) keeps tracking. The
        // flicker is exempt: its burst/stop beat is its own pinned
        // approach, and its pace above is already its transit pace.
        let aimTx = tx, aimTy = ty, movePace = pace;
        if (m.kind !== "flicker" && (m.engaged || m.aggro)) {
          this._monsterKinematics(m);
          const f97dist = Math.hypot(pcx - m.px, pcy - m.py);
          if (m.role === "stalker" && !m.stalkPaused &&
              f97dist >= STALK_PAUSE_MIN_CELLS && f97dist <= STALK_PAUSE_MAX_CELLS) {
            m.stalkPaused = true; m.stalkPauseTicks = STALK_PAUSE_TICKS;
          }
          if ((m.stalkPauseTicks || 0) > 0) {
            m.stalkPauseTicks--; movePace = 0;
          } else {
            if (m.commitTx === null || m.commitTx === undefined || (m.commitTicks || 0) <= 0 ||
                Math.hypot(pcx - m.commitTx, pcy - m.commitTy) >= COMMIT_RECAPTURE_CELLS || f97dist <= 2) {
              m.commitTx = pcx; m.commitTy = pcy; m.commitTicks = COMMIT_TICKS;
            } else m.commitTicks--;
            aimTx = m.commitTx; aimTy = m.commitTy;
          }
        }
        this._monsterMove(m, aimTx, aimTy, movePace, { hunt: true });
        // EE 1088 (P-3): contact is remembered — the fox's cell is
        // the pack's last known place, shared with the pack.
        if (m.kind === "surface" || m.kind === "flicker") this._noteSeen(m, pcx, pcy); // THE FLICKER shares the pack's memory exactly as a glimmer
        if (m.kind === "undercut") this._noteSeen(m, pcx, pcy); // THE UNDERCUT shares the pack's memory exactly as a glimmer
        if (m.kind === "thicket") this._noteSeen(m, pcx, pcy); // THE THICKET shares the pack's memory exactly as a glimmer
      } else if ((m.kind === "surface" || m.kind === "flicker" || m.kind === "undercut" || m.kind === "thicket") && m.lastKnown &&
                 (m.mode === "hunt" || m.mode === "search")) {
        // EE 1088 (P-3): the trail has gone cold — search the last
        // known place briefly, then give up and go home.
        if (m.kind === "flicker") {
          // THE FLICKER searches on its transit beat too: dash and prowl (WHISTLER-REWORK: never a stop).
          const cyc = flickerCycleTicks(snared);
          const bursting = ((m._flickerClock || 0) % cyc) < FLICKER_BURST_TICKS;
          m._flickerBursting = bursting;
          m._flickerClock = (m._flickerClock || 0) + 1;
          this._monsterSearch(m, bursting ? flickerDashPace(speed, snared) : flickerProwlPace(speed, snared));
        } else {
          this._monsterSearch(m, snared ? speed * SNARE_FACTOR : speed); // consumer composition (P-3 x P-4): a snared pack searches slower — F-GAME-51: the split is a pace factor on the desired velocity now
        }
      } else if (m.kind === "flicker") {
        // WHISTLER-REWORK (EE 3044): THE PATROL — with nothing to hunt
        // or search he walks the ring of eight points round where he
        // rose (FLICKER_PATROL_RADIUS), one point further round each
        // tick, dashing on the burst and prowling on the rest. It
        // replaces both his drift home and his unasked rest: he is
        // never left standing.
        if (m.hx === undefined) { m.hx = m.gx; m.hy = m.gy; }
        const cyc = flickerCycleTicks(snared);
        const clk = m._flickerClock || 0;
        const bursting = (clk % cyc) < FLICKER_BURST_TICKS;
        m._flickerBursting = bursting;
        m._flickerClock = clk + 1;
        const wp = flickerRingPoint(m.hx, m.hy, FLICKER_PATROL_RADIUS, clk);
        this._monsterMove(m, wp.x, wp.y, bursting ? flickerDashPace(speed, snared) : flickerProwlPace(speed, snared));
      } else if (m.gx !== m.hx || m.gy !== m.hy) {
        // F-GAME-51: the drift home is ONE integration at the
        // kind's pace — the splits are pace factors, as in the hunt.
        let homePace = m.kind === "husk" ? speed * SNARE_FACTOR
          : m.kind === "bracehold" ? (snared ? speed * SNARE_FACTOR * SNARE_FACTOR : speed * SNARE_FACTOR)
          : snared ? speed * SNARE_FACTOR : speed;
        if (m.kind === "flicker") {
          // THE FLICKER drifts home on the same fixed beat: burst or hold.
          const cyc = flickerCycleTicks(snared);
          const bursting = ((m._flickerClock || 0) % cyc) < FLICKER_BURST_TICKS;
          m._flickerBursting = bursting;
          m._flickerClock = (m._flickerClock || 0) + 1;
          homePace = bursting ? (snared ? speed : speed * 2) : 0;
        }
        this._monsterMove(m, m.hx, m.hy, homePace);
      }
      // F-GAME-97 FACING PASS: a monster the hunt branch did not
      // already turn this tick — one holding/fighting in the
      // disengage window beyond the engage radius, or searching
      // while still engaged — still turns its heading toward the
      // fox, at the same cap, never twice in a tick. It never
      // pursues: facing is presentation, and F-GAME-42's held-off
      // and F-GAME-43's guard windows are respected exactly.
      if (!facedThisTick && (m.engaged || m.aggro) && !heldOff && !guardOn) this._turnMonster(m, pcx, pcy);
      // A2-MONSTER: the fight clock — an engaged or aggroed thing
      // with the fox in its realm accrues its fight, morphs, and
      // acts on its ticks. (A recoiling thing still accrues: the
      // flinch costs it movement above, not time.)
      if ((m.engaged || m.aggro) && !heldOff && !guardOn) this._fightTick(m, pcx, pcy);
    }
    // EE 995 (item 9): things of the dark also RISE at random
    // intervals while the fox walks a realm — not only when a
    // scroll is first opened. The wait is drawn fresh each time
    // from the tick's own hash (45–149 ticks, irregular by
    // construction); a rise lands at the sphere's approach
    // (56–66 cells since F-GAME-33 — beyond even the old engage
    // radius, so it arrives as an encounter, not an ambush); the local hunt is capped at five so a
    // realm stays wanderable.
    if (player && player.realmId !== "workshop" && player.realmId !== "blade-guide" && !this.transitPocket && !guardOn) { // F-GAME-43: nothing rises while the login guard holds; the Workshop (EE ~1395) holds no monsters, so nothing rises there either; the Blade Guide (F-GAME-52) holds no monsters either — the Guide's ground is an audience, not a hunting ground, so nothing rises there
      if (!this._nextSpawnTick || this._nextSpawnTick < this.tickCount) {
        this._nextSpawnTick = this.tickCount + 45 +
          (kernels.hash(`spawnwait|${this.tickCount}|${this._monsterSeq}`) % 105);
      }
      if (this.tickCount >= this._nextSpawnTick) {
        this._nextSpawnTick = this.tickCount + 45 +
          (kernels.hash(`spawnwait|${this.tickCount}|${this._monsterSeq}`) % 105);
        const pcx = cellOfBlock(player.bx), pcy = cellOfBlock(player.bz);
        let local = 0;
        for (const m of this.monsters) {
          if (!m.alive || (m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach" && m.kind !== "pale" && m.kind !== "pillar" && m.kind !== "mesa") || m.realmId !== player.realmId) continue;
          const dx = m.gx - pcx, dy = m.gy - pcy;
          if (dx * dx + dy * dy <= FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS) local++;
        }
        // EE 1088 (P-3): a rise lands beyond the farthest sight —
        // never in plain view of the fox it will hunt — and the
        // realm's standing bound caps the rise as it caps the
        // scroll-open spawn.
        if (local < 5 && this._realmSurfaceCount(player.realmId) < REALM_SURFACE_CAP) {
          const hsh = kernels.hash(`rise|${this.tickCount}|${this._monsterSeq}`);
          const ang = (hsh % 628) / 100, dist = RISE_MIN_CELLS + ((hsh >> 3) % 11);
          const gx = pcx + Math.round(Math.cos(ang) * dist);
          const gy = pcy + Math.round(Math.sin(ang) * dist);
          if (seaDepthAt(player.realmId, gx * 2 + 1, gy * 2 + 1) <= SEA_MONSTER_MAX_DEPTH) { // WATER (EE 3044): nothing rises out of the sea
          this.spawnMonster(player.realmId, gx, gy, "surface");
          this.log("rise", `${realmById(player.realmId).name} ${gx * 2 + 1},${gy * 2 + 1}`,
            "unbidden, the dark sends another — it rose at a random hour");
          }
        }
      }
    }
    // Despawn and reaping (v5, feedback #1).
    if (this.monsters.length) {
      const psx = player ? scrollOfBlock(player.bx) : 0;
      const psy = player ? scrollOfBlock(player.bz) : 0;
      const kept = [];
      for (const m of this.monsters) {
        if (!m.alive) {
          // Reap the dead once the view has had its minute.
          if (this.tickCount - (m.diedAt ?? this.tickCount) > 90) continue;
          kept.push(m);
          continue;
        }
        if (!m.engaged && !m.aggro && nocturnalStateFor(m.kind, this.phaseEE).withdrawing) {
          // L6 (EE 2972): a withdraw kind's UNENGAGED instance leaves the standing population in the day steps (it re-enters the spawn population for dusk); an engaged or struck-grudge one never despawns mid-fight — it fights on at surge 1.0 and withdraws here once the fight is over
          this.log("fade", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`, "the day comes; the dark thing withdraws to the high ground");
          continue;
        }
        if (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale" || m.kind === "pillar" || m.kind === "mesa" || m.kind === "moss" || m.kind === "bouncer" || m.kind === "smallone") {
          if (m.hx === undefined) { m.hx = m.gx; m.hy = m.gy; }
          const atHome = m.kind === "flicker" // WHISTLER-REWORK: he patrols his ring, so the ring is home to the reaper
            ? Math.max(Math.abs(m.gx - m.hx), Math.abs(m.gy - m.hy)) <= FLICKER_PATROL_RADIUS
            : m.gx === m.hx && m.gy === m.hy;
          const msx = Math.floor(m.gx / LIFE_N), msy = Math.floor(m.gy / LIFE_N);
          const unwatched = !player || player.realmId !== m.realmId ||
            Math.max(Math.abs(msx - psx), Math.abs(msy - psy)) >= 2;
          if (atHome && unwatched && !m.engaged) {
            m.restTicks = (m.restTicks || 0) + 1;
            if (m.restTicks > 150) {
              this.log("fade", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
                "unwatched, the dark thing sinks back into the dark");
              continue; // it is gone
            }
          } else {
            m.restTicks = 0;
          }
        }
        kept.push(m);
      }
      this.monsters = kept;
    }
  }

  // F-GAME-51 (EE 1420): the ONE movement primitive. A monster
  // controls acceleration, never velocity or position directly:
  // steering computes a desired velocity D toward the target, the
  // acceleration a = D - v is bounded by decomposition against
  // the current velocity (longitudinal |a_par| <= A_kind; lateral
  // |a_perp| <= |v| x MONSTER_TURN_RAD_PER_TICK, so the velocity's
  // heading can change at most 25 deg/tick — F-GAME-41's ruled
  // rate, emerging from the physics, with no clamp on any aim),
  // and semi-implicit Euler integrates v += a, p += v. Because a
  // only ever shortens (D - v), v' never overshoots D: a
  // desired-speed ceiling is a true invariant of |v|. Position
  // changes nowhere else; gx/gy are re-derived (Math.round of p)
  // by the sync at the end of this function, and the press-in
  // scroll log fires exactly as the old step logged it.
  _monsterMove(m, tx, ty, pace, opts = {}) {
    this._monsterKinematics(m);
    const A = opts.accel !== undefined ? opts.accel : nocturnalAccelFor(m.kind, monsterAccelFor(m), this.phaseEE); // L6 (EE 2972): the nocturnal surge/slug rides the shipped accel (identity when no clock or a non-nocturnal kind)
    // THE HONEYBEAR (F-GAME-90 slice 3): the surface kind's rate
    // carries the honey measures on its NON-HUNT gait — roam,
    // search, drift, home and the held-state settle: the walks by
    // which a player first meets him. honeybearAccelFactor
    // (defined with the Honeybear measures below; function
    // declarations hoist, its constants are read at call time)
    // scales the rate per step: honey-slow on a plain step,
    // slower still on the hitch step. It only ever LOWERS the
    // forward rate, and the heavy decel (HONEYBEAR_DECEL_FACTOR,
    // at the par clamp below) only ever raises the rate at which
    // velocity dies toward a slower desired velocity — neither
    // writes a position, neither changes a desired velocity's
    // direction, and the EE 1427/1429 desired-velocity ceiling
    // clamp below stands untouched. The HUNT path (opts.hunt) is
    // deliberately NOT honeyed: the shipped glimmer fight stands
    // unchanged (EE 1709 design), and the F-GAME-33/51/96 hunt,
    // pursuit and recoil pins measure exactly that shipped spool
    // on this kind — honeying the hunt would rewrite them.
    const honey = m.kind === "surface" && !opts.hunt;
    let Aeff = honey ? A * honeybearAccelFactor(m._honeybearStep || 0) : A;
    // THE LONG-EARS (F-GAME-90 slice 4): the pillar kind's binary
    // layer state for this call (see the stride gate below, after
    // the ceiling clamp, and the Long-Ears measures block).
    const longEars = m.kind === "pillar" && !opts.hunt;
    let leStride = false;
    let Dx = 0, Dy = 0;
    if (opts.desired) { Dx = opts.desired.x; Dy = opts.desired.y; }
    else if (pace > 0) {
      const dx = tx - m.px, dy = ty - m.py;
      const dist = Math.hypot(dx, dy);
      if (dist > 1e-9) {
        // Arrival taper. Hunt: full pace at distance >= 1.5 cells,
        // tapering to half pace at the 1-cell hold ring — it keeps
        // pressing (the constraint pass stops the centre; it never
        // stops wanting) and never tapers to zero against a living
        // target. Waypoints: full pace at >= 1 cell, proportional
        // inside it — momentum may carry the body past the centre
        // and steering brings it back; overshoot and recover is
        // the feel, not a bug.
        const mag = opts.hunt
          ? pace * (dist >= 1.5 ? 1 : Math.max(0.5, 0.5 + (dist - 1)))
          : pace * (dist >= 1 ? 1 : dist);
        Dx = (dx / dist) * mag; Dy = (dy / dist) * mag;
      }
    }
    // EE 1427/1429: the ACTIVE ceiling, enforced on the DESIRED velocity —
    // hunt, search, drift, burst, stalk, rush and the held-state
    // settle all pass through this one point.
    const dMag = Math.hypot(Dx, Dy);
    if (dMag > MONSTER_SPEED_CEILING && dMag > 1e-12) {
      Dx *= MONSTER_SPEED_CEILING / dMag; Dy *= MONSTER_SPEED_CEILING / dMag;
    }
    // THE LONG-EARS: BINARY motion on the pillar's NON-HUNT gaits
    // (drift home, search, the held-state settle) — accel 0 or the
    // ceiling rate, nothing between. Stillness is the default: at
    // rest with nothing asked, the rate is 0 and the body does not
    // spool. A translation is exactly ONE stride: from rest, the
    // desired velocity becomes the ceiling velocity toward the
    // target (longearsStrideVelocity; a final approach inside one
    // cell keeps its tapered desired, so the stride lands ON the
    // target, never past it) at the ceiling accel rate, so the body
    // reaches it within the tick; the stride then spends itself and
    // LONGEARS_REST_TICKS of stillness must pass before another can
    // begin. While resting, or while a carried velocity (a recoil
    // kick writes velocity only, F-GAME-96) is still on the body,
    // the desired is zeroed and the rate is the ceiling rate — the
    // body brakes to stillness inside one tick, never a gait. The
    // HUNT path (opts.hunt) is deliberately NOT gated: the shipped
    // pillar fight stands unchanged (EE 1731 design pins it), and
    // the F-GAME-33/51/97 hunt, pursuit and snare pins measure
    // exactly that shipped spool on this kind. Nothing here writes
    // a position: the stride's displacement integrates through the
    // constraint pass below (_monsterEnterable: the F-GAME-44
    // bubble plus _monsterPassable), so no stride crosses a wall
    // or occupied ground — a refused stride is spent against it
    // and the stillness follows all the same.
    if (longEars) {
      const spLE = Math.hypot(m.vx, m.vy);
      if (dMag <= 1e-12) {
        Aeff = longearsBinaryAccel(spLE > 1e-12); // moving: binary stop; still: accel 0
      } else if ((m._longearsRestTicks || 0) > 0) {
        m._longearsRestTicks--;
        Dx = 0; Dy = 0; Aeff = longearsBinaryAccel(true); // the stillness between strides
      } else if (spLE <= 1e-12) {
        if (dMag >= 1) { const sv = longearsStrideVelocity(Dx, Dy); Dx = sv.x; Dy = sv.y; }
        Aeff = longearsBinaryAccel(true); leStride = true; // THE stride: one tick at ceiling
      } else {
        Dx = 0; Dy = 0; Aeff = longearsBinaryAccel(true); // a carried velocity dies binary
      }
    }
    let ax = Dx - m.vx, ay = Dy - m.vy;
    const sp = Math.hypot(m.vx, m.vy);
    if (sp > 1e-12) {
      const ux = m.vx / sp, uy = m.vy / sp;
      const par = ax * ux + ay * uy;
      let perpx = ax - par * ux, perpy = ay - par * uy;
      const perpMag = Math.hypot(perpx, perpy);
      const perpCap = sp * MONSTER_TURN_RAD_PER_TICK;
      if (perpMag > perpCap && perpMag > 1e-12) { perpx *= perpCap / perpMag; perpy *= perpCap / perpMag; }
      const parC = Math.max(-(honey ? Aeff * HONEYBEAR_DECEL_FACTOR : Aeff), Math.min(Aeff, par)); // THE HONEYBEAR: heavy decel on the non-hunt gait — the backward clamp is DECEL_FACTOR x his own (already honey-slow) rate, so he stops like a dropped weight while starting like wading
      ax = parC * ux + perpx; ay = parC * uy + perpy;
    } else {
      // At rest there is no lateral frame: the body may start in
      // any direction, bounded by A alone. (Its FACING still turns
      // at the cap — that is _turnMonster's business, not the
      // body's.)
      const am = Math.hypot(ax, ay);
      if (am > Aeff && am > 1e-12) { ax *= Aeff / am; ay *= Aeff / am; }
    }
    const oldPx = m.px, oldPy = m.py;
    let nvx = m.vx + ax, nvy = m.vy + ay;
    let npx = m.px + nvx, npy = m.py + nvy;
    // Constraint pass: the candidate cell is round(p'). It is
    // accepted if it is the current cell or enterable; else the
    // motion projects onto the enterable axis (the old machine's
    // wall-slide, as projection) and the blocked axis's velocity
    // component is zeroed — spent against the wall. If both
    // single-axis cells are enterable but the diagonal is not (a
    // corner), the axis closing more distance to the target
    // carries the motion and the other component zeroes. If
    // nothing is enterable, the position holds and the velocity
    // zeroes. The centre therefore never enters a cell the step
    // machine would have refused.
    const fromScroll = `${Math.floor(m.gx / LIFE_N)},${Math.floor(m.gy / LIFE_N)}`;
    const c1x = Math.round(npx), c1y = Math.round(npy);
    let blocked = false;
    if ((c1x !== m.gx || c1y !== m.gy) && !this._monsterEnterable(m, c1x, c1y)) {
      const xOk = c1x === m.gx || this._monsterEnterable(m, c1x, m.gy);
      const yOk = c1y === m.gy || this._monsterEnterable(m, m.gx, c1y);
      if (xOk && (!yOk || Math.abs(tx - m.px) >= Math.abs(ty - m.py))) {
        npy = m.py; nvy = 0;
      } else if (yOk) {
        npx = m.px; nvx = 0;
      } else {
        npx = m.px; npy = m.py; nvx = 0; nvy = 0; blocked = true;
      }
    }
    // F-GAME-114: for the guardian the constraint pass above is not
    // enough — it tests the candidate CENTRE cell, destination only,
    // while the body is 1.6 blocks wide and a tick's displacement
    // can reach the 1.94-cell ceiling (rush spool, recoil carry),
    // tunnelling half-cell-wide pillars. So the guardian's accepted
    // displacement is SWEPT: the body box (GUARDIAN_BODY_HALF_BLOCKS
    // about the mesh centre) must stay clear of solid Hall geometry
    // at every sample along the step (0.2-cell samples). A refused
    // sweep falls back to the swept axis projections, mirroring the
    // wall-slide above; if neither axis sweeps clear, the position
    // holds, the velocity zeroes, and the move reports blocked —
    // the rush reads that as spent, exactly as a centre refusal.
    // Strictly guardian-only: no other kind's motion changes.
    if (m.kind === "guardian" && (npx !== oldPx || npy !== oldPy)) {
      const sweptClear = (ex, ey) => {
        const d = Math.hypot(ex - oldPx, ey - oldPy);
        const steps = Math.max(1, Math.ceil(d / 0.2));
        for (let i = 1; i <= steps; i++) {
          if (!this._guardianBodyClearAt(m, oldPx + (ex - oldPx) * (i / steps), oldPy + (ey - oldPy) * (i / steps))) return false;
        }
        return true;
      };
      if (!sweptClear(npx, npy)) {
        if (npx !== oldPx && sweptClear(npx, oldPy)) { npy = oldPy; nvy = 0; }
        else if (npy !== oldPy && sweptClear(oldPx, npy)) { npx = oldPx; nvx = 0; }
        else { npx = oldPx; npy = oldPy; nvx = 0; nvy = 0; blocked = true; }
      }
    }
    m.vx = nvx; m.vy = nvy; m.px = npx; m.py = npy;
    m.gx = Math.round(m.px); m.gy = Math.round(m.py);
    const toScroll = `${Math.floor(m.gx / LIFE_N)},${Math.floor(m.gy / LIFE_N)}`;
    if (toScroll !== fromScroll) {
      this.log("press-in", `${realmById(m.realmId).name} ${toScroll}`,
        "the dark thing crosses from the next page, unfelt until seen");
    }
    const movedCells = Math.hypot(m.px - oldPx, m.py - oldPy);
    // THE CAPTAIN: the stride ledger advances by the distance the
    // constraint pass actually let the body travel — a stride the
    // wall refused is not a stride taken, so the limp can never
    // change WHICH cells are enterable, only how fast the body
    // accelerates toward them (see the Captain block below).
    if (m.kind === "guardian") captainAdvanceStride(m, movedCells);
    // THE HONEYBEAR: the step ledger advances by the distance the
    // constraint pass actually let the body travel — a step the
    // wall refused is not a step taken, so the hitch can never
    // change WHICH cells are enterable, only how fast the body
    // accelerates toward them (see the Honeybear block below).
    if (m.kind === "surface") honeybearAdvanceSteps(m, movedCells);
    // THE LONG-EARS: a stride that integrated (or was refused by
    // the constraint pass) is spent — the stillness follows.
    if (leStride) m._longearsRestTicks = LONGEARS_REST_TICKS;
    return { blocked, moved: movedCells };
  }

  // F-GAME-51: held states integrate at desired velocity 0 — the
  // body plants its feet and its velocity dies inside the tell
  // (<= 2 ticks at A = 1 from stalk pace), so the rush starts
  // from a body at rest whose direction is its heading.
  _monsterSettle(m) {
    return this._monsterMove(m, 0, 0, 0, { desired: { x: 0, y: 0 } });
  }

  // F-GAME-51: continuous state, lazily born from the derived
  // cell for hand-built records (the suite stages many) and any
  // restore path that predates it. Spawn writes it directly.
  _monsterKinematics(m) {
    if (m.px === undefined || m.py === undefined ||
        Math.round(m.px) !== m.gx || Math.round(m.py) !== m.gy) {
      // No continuous state yet — or the record was RE-PLACED by
      // a gx/gy write (a hand-staged record, a restore): the
      // derived cell is the placement of record, so the
      // continuous position is born from it, and a body
      // teleported by such a write arrives at rest there. (In
      // shipped operation round(p) === (gx, gy) at every entry —
      // the integrator's sync maintains it — so this fires only
      // on first move and on re-placement.)
      const teleported = m.px !== undefined;
      m.px = m.gx; m.py = m.gy;
      if (teleported) { m.vx = 0; m.vy = 0; }
    }
    if (m.vx === undefined || m.vy === undefined) { m.vx = 0; m.vy = 0; }
  }

  // F-GAME-51: a cell a moving body may enter — F-GAME-44's
  // bubble (never the fox's own cell) AND the shipped ground
  // rule (_monsterPassable). _monsterPassable reads m.gx/m.gy as
  // the current cell, which during integration is still the
  // pre-move derived cell — correct by construction.
  _monsterEnterable(m, cx, cy) {
    if (this._playerCell && cx === this._playerCell.x && cy === this._playerCell.y) return false;
    return this._monsterPassable(m, cx, cy);
  }

  // Recoil after contact: F-GAME-51 — an IMPULSE, not a step. The
  // call writes no position; it kicks the velocity away from the
  // player by RECOIL_IMPULSE, and the next integrations carry the
  // body back ~1 cell before hunt steering recovers it — "one
  // step back, not three" (EE 1034) in effect, as physics. The
  // mesh flinch (recoilTicks) is untouched.
  _monsterStepBack(m, away, impulse = RECOIL_IMPULSE) {
    this._monsterKinematics(m);
    const len = Math.hypot(away.x, away.y);
    if (!(len > 0)) return;
    m.vx += (away.x / len) * impulse;
    m.vy += (away.y / len) * impulse;
    // EE 1427/1429: even a kick may not put a body over the active ceiling.
    const vm = Math.hypot(m.vx, m.vy);
    if (vm > MONSTER_SPEED_CEILING && vm > 1e-12) {
      m.vx *= MONSTER_SPEED_CEILING / vm; m.vy *= MONSTER_SPEED_CEILING / vm;
    }
  }


  // F-GAME-96: a landed strike's recoil. The direction is away from
  // the striker's cell (the cell strikeMonster was handed; the fox's
  // last tick cell when none was named); with no direction there is
  // no kick — the hit still counts. The kick itself is
  // _monsterStepBack's ceiling-clamped impulse: velocity only, so
  // the displacement that follows is integrated, terrain-clamped
  // motion, never a teleport.
  _monsterStrikeRecoil(m, strikerCell = null) {
    const from = strikerCell || this._playerCell;
    if (!from) return false;
    this._monsterKinematics(m);
    const away = { x: m.px - from.x, y: m.py - from.y };
    if (!(Math.hypot(away.x, away.y) > 0)) return false; // the striker shares the thing's cell: no blow direction exists
    const impulse = STRIKE_RECOIL_IMPULSE * (m.kind === "guardian" ? STRIKE_RECOIL_BOSS_FACTOR : 1);
    this._monsterStepBack(m, away, impulse);
    return true;
  }

  // F-GAME-114: is the guardian's BODY clear at a continuous
  // position? The body box (GUARDIAN_BODY_HALF_BLOCKS about the
  // mesh centre, standing span floorY+1..floorY+2) must stay inside
  // the Hall's interior span and off every solid block column the
  // Hall really has — perimeter brick, the six pillar columns, the
  // Deep Stone pedestal, the shaft's spiral bricks — read through
  // baseBlockAt/isSolid, the same oracle the fox collides against.
  // Outside the dungeon realm there is no Hall geometry to consult
  // and the bounding-box rule alone stands, as shipped.
  _guardianBodyClearAt(m, px, py) {
    if (m.realmId !== DUNGEON.realm) return true;
    const H = GUARDIAN_BODY_HALF_BLOCKS;
    // The body is centred on the cell's representative block point
    // (bx = px*2+1 — the same point _monsterPassable has always
    // named for a cell), NOT on the view's mesh anchor
    // (monsterWorldPos places the mesh group at that block's
    // centre, +0.5). Centring on the mesh anchor would make the
    // guardian's own post row impassable past the (60,40) pillar
    // corner and rewrite the shipped fight (F-GAME-41/51 rush
    // travel, F-GAME-61's proxy) — the fixture bars wall ENTRY,
    // and the representative-point box refuses every pillar,
    // pedestal and wall cell while keeping the shipped reach.
    const cx = px * 2 + 1, cz = py * 2 + 1;
    if (cx - H < DUNGEON.x0 + 1 || cx + H > DUNGEON.x1 ||
        cz - H < DUNGEON.z0 + 1 || cz + H > DUNGEON.z1) return false;
    const bx0 = Math.floor(cx - H), bx1 = Math.floor(cx + H - 1e-9);
    const bz0 = Math.floor(cz - H), bz1 = Math.floor(cz + H - 1e-9);
    for (let bx = bx0; bx <= bx1; bx++) {
      for (let bz = bz0; bz <= bz1; bz++) {
        for (let y = DUNGEON.floorY + 1; y <= DUNGEON.floorY + 2; y++) {
          if (isSolid(baseBlockAt(this, m.realmId, bx, y, bz))) return false;
        }
      }
    }
    return true;
  }

  _monsterPassable(m, gx, gy) {
    const bx = gx * 2 + 1, bz = gy * 2 + 1;
    if (m.kind === "guardian") {
      // The guardian keeps the hall: the bounding box stands as the
      // outer bound, and F-GAME-114 adds the Hall's real geometry —
      // a cell is passable only if the guardian's whole body, centred
      // on that cell, clears every solid column it would occupy.
      if (!(bx >= DUNGEON.x0 + 1 && bx <= DUNGEON.x1 - 1 &&
            bz >= DUNGEON.z0 + 1 && bz <= DUNGEON.z1 - 1)) return false;
      return this._guardianBodyClearAt(m, gx, gy);
    }
    if (seaDepthAt(m.realmId, bx, bz) > SEA_MONSTER_MAX_DEPTH) return false; // WATER (EE 3044): surface things keep to the land and the shallows
    // Surface things walk the surface AS EDITED: a step is fine if
    // the ground — the replayed record's ground, not generation's
    // ghost — doesn't jump by more than a body-height (EE 1088, P-3).
    const cur = this.groundHeightAt(m.realmId, m.gx * 2 + 1, m.gy * 2 + 1);
    const nxt = this.groundHeightAt(m.realmId, bx, bz);
    return Math.abs(nxt - cur) <= 3;
  }

  // EE 1088 (P-3): the surface height of one block column in the
  // world AS EDITED — the ground a monster stands on is the ground
  // the player shaped. Layers resolve exactly as genChunk stamps
  // them: local overrides over the geometry record (P-1's resolved
  // layer, when this Subspace carries one) over base generation. A
  // realm carrying neither edits nor a record returns heightAt
  // untouched, so the unedited world paths exactly as shipped.
  groundHeightAt(realmId, bx, bz) {
    const h = heightAt(realmId, bx, bz);
    const ov = this.overrides.get(realmId);
    const geo = this.geo ? this.geo.get(realmId) : null;
    if ((!ov || ov.size === 0) && (!geo || geo.size === 0)) return h;
    for (let y = WORLD_H - 1; y >= 0; y--) {
      const key = `${bx},${y},${bz}`;
      let b;
      if (ov && ov.has(key)) b = ov.get(key);
      else if (geo && geo.has(key)) b = geo.get(key);
      else if (y > h) continue; // open air above the generated surface
      else {
        b = baseBlockAt(this, realmId, bx, y, bz, h);
        if (b === CARVE) b = BLOCK.AIR;
      }
      if (b !== BLOCK.AIR) return y;
    }
    return 0; // a column carved to the bedrock: the bedrock holds
  }

  // EE 1088 (P-3): how many living surface things a realm holds —
  // the standing bound both automatic sources consult.
  // F-GAME-137 (EE 2281): the LOCAL standing count — living surface
  // monsters (the same kind set _realmSurfaceCount counts) whose
  // HOME scroll (hx/hy, where the thing rose) lies within
  // radiusScrolls of scroll (sx, sy). The seeding gate's density
  // question: "is the place being opened already crowded?"
  _localSurfaceCount(realmId, sx, sy, radiusScrolls) {
    let n = 0;
    for (const m of this.monsters) {
      if (!m.alive || m.realmId !== realmId) continue;
      if (!(m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale" || m.kind === "pillar" || m.kind === "mesa" || m.kind === "moss" || m.kind === "bouncer" || m.kind === "smallone")) continue;
      const hsx = Math.floor(m.hx / LIFE_N), hsy = Math.floor(m.hy / LIFE_N);
      if (Math.abs(hsx - sx) <= radiusScrolls && Math.abs(hsy - sy) <= radiusScrolls) n++;
    }
    return n;
  }

  _realmSurfaceCount(realmId) {
    let n = 0;
    for (const m of this.monsters) {
      if (m.alive && (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale" || m.kind === "pillar" || m.kind === "mesa" || m.kind === "moss" || m.kind === "bouncer" || m.kind === "smallone") && m.realmId === realmId) n++; // Item #6: husks count toward the cap exactly as surface things do; THE FLICKER counts the same way; THE BRACEHOLD counts the same way
    }
    return n;
  }

  // EE 1088 (P-3): contact, remembered and shared. The fox's cell
  // becomes the pack's last known place: packmates within the
  // strike-aggro radius (the pack is the group that already answers
  // a blow together) are told, so when the trail dies the whole
  // pack — not just the one who saw him — searches the same ground.
  _noteSeen(m, pcx, pcy) {
    m.mode = "hunt";
    m.lastKnown = { x: pcx, y: pcy };
    m.searchTicks = 0;
    for (const o of this.monsters) {
      if (o === m || !o.alive || (o.kind !== "surface" && o.kind !== "flicker" && o.kind !== "undercut" && o.kind !== "thicket") ||
          o.realmId !== m.realmId) continue;
      const dx = o.gx - m.gx, dy = o.gy - m.gy;
      if (dx * dx + dy * dy > PACK_SHARE_CELLS * PACK_SHARE_CELLS) continue;
      o.lastKnown = { x: pcx, y: pcy };
      if (o.mode === "search") o.searchTicks = SEARCH_TICKS; // fresh trail: full clock
      else if (!o.mode) o.mode = "hunt"; // at rest: it joins the pack's hunt
    }
  }

  // F-GAME-33 (EE 1328): let go. The latch, the fight clock and
  // the pack's memory of the fox clear together — the thing is a
  // never-engaged thing again: it drifts home in the hunt's own
  // else-branch, rests there, and can sink under the reaper's
  // ordinary unwatched rule. Written in the log, like the engage.
  _disengage(m) {
    m.engaged = false;
    m.beyondTicks = 0;
    m.reengageTicks = REENGAGE_TICKS; // F-GAME-42: the hysteresis window opens with the break
    m.fightTicks = 0;
    m.fightStage = 0;
    m.hitsTaken = 0; // F-GAME-96: the fight is over — the per-hit escalation resets with it (the F-GAME-42 scoping: nothing escalated outlives the fight)
    m.nextActionTick = 0;
    m.actionSeq = 0;
    m.guardTicks = 0;
    m.mode = null;
    m.lastKnown = null;
    m.searchTicks = 0;
    m.commitTx = null; m.commitTy = null; m.commitTicks = 0; // F-GAME-97: the committed line lets go with the fight
    m.stalkPauseTicks = 0; m.stalkPaused = false; // F-GAME-97: the pause is spent with the engagement
    this.log("disengage", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
      "the fox is gone from its world — the dark thing lets go and turns for home");
  }

  // F-GAME-43 (EE 1368): the login guard. Armed by the view at
  // spawn (game3.js, beside the Arrival placement): for up to
  // LOGIN_GUARD_TICKS the fox's threshold is safe — engagements
  // targeting him from before the login clear at once, nothing
  // engages, hunts, fights, or rises while it holds (the tick
  // reads this.loginGuard), and it ends the first tick the fox
  // leaves its radius (FAMILIAR_RANGE_CELLS around the login
  // cell) or when its ticks run out, whichever comes first.
  armLoginGuard(cx, cy) {
    this.loginGuard = { x: cx, y: cy, ticksLeft: LOGIN_GUARD_TICKS };
    // F-GAME-44 (EE 1446): the flicker clears with the others below.
    for (const m of this.monsters) {
      if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale" || m.kind === "pillar" || m.kind === "mesa" || m.kind === "moss" || m.kind === "bouncer" || m.kind === "smallone") && m.engaged) this._disengage(m);
    }
    this.log("login-guard", `${cx * 2 + 1},${cy * 2 + 1}`,
      "the fox arrives under guard — the threshold holds while he finds his feet");
  }

  // F-GAME-41 (EE 1364): turn the monster's heading toward a cell
  // by at most the turn cap. A monster with no heading yet (it has
  // never hunted) takes the desired heading whole — that is its
  // engagement facing, not a turn. Standing on the target cell
  // turns nothing: there is no direction to face.
  _turnMonster(m, tx, ty) {
    if (tx === m.gx && ty === m.gy) return;
    const desired = Math.atan2(ty - m.gy, tx - m.gx);
    m.heading = turnHeadingToward(m.heading, desired);
  }

  // EE 1088 (P-3): the search. The pack has lost the fox; it goes to
  // where he was last known and works the ground briefly — a ring of
  // waypoints around the place, time-sliced so one unreachable point
  // (a trench the player dug is a wall to the searcher too) never
  // eats the whole search — then gives up: the memory clears and the
  // shipped drift home resumes. Written in the log at both ends.
  _monsterSearch(m, speed) {
    if (m.mode === "hunt") {
      m.mode = "search";
      m.searchTicks = SEARCH_TICKS;
      this.log("search", `${realmById(m.realmId).name} ${m.lastKnown.x * 2 + 1},${m.lastKnown.y * 2 + 1}`,
        "the pack has lost the fox — it searches where he was last known");
    }
    if (--m.searchTicks <= 0) {
      m.mode = null;
      m.lastKnown = null;
      m.searchTicks = 0;
      this.log("give-up", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
        "the search cools — the pack disperses, each to where it rose");
      return;
    }
    const lk = m.lastKnown;
    let tx = lk.x, ty = lk.y;
    if (m.gx === lk.x && m.gy === lk.y) {
      // At the place: work the ring. The slice turns every 15 ticks.
      const RING = [[2, 0], [0, 2], [-2, 0], [0, -2],
                    [2, 2], [-2, 2], [2, -2], [-2, -2]];
      const idx = Math.floor((SEARCH_TICKS - m.searchTicks) / (m.kind === "flicker" ? 1 : 15)) % RING.length; // WHISTLER-REWORK: his ring turns every tick
      tx = lk.x + RING[idx][0];
      ty = lk.y + RING[idx][1];
      if (m.gx === tx && m.gy === ty && m.kind !== "flicker") return; // holding this waypoint (never for the Whistler — he works the ring)
    }
    this._monsterMove(m, tx, ty, speed); // F-GAME-51: one integration at the search pace (the parameter keeps its shipped name and meaning — a pace now, not a step count)
  }

  // --- monsters ------------------------------------------------------------

  // L6 (EE 2972): the phase clock the standing monsters read. null = no clock
  // (every pre-L6 caller, the whole shipped suite): identity everywhere.
  // The view writes it at realm entry and on EE rollover only.
  setPhaseEE(ee) { this.phaseEE = (ee === null || ee === undefined) ? null : Math.floor(ee); }
  spawnMonster(realmId, gx, gy, kind) {
    const spawnHp = kind === "guardian" ? 30 : kind === "husk" ? 4 : kind === "bracehold" ? 4 : kind === "undercut" ? 3 : kind === "stratum" ? 3 : kind === "thicket" ? 3 : kind === "moss" ? 3 : kind === "withe" ? 3 : kind === "bloom" ? 3 : kind === "reach" ? 3 : kind === "pillar" ? 3 : kind === "smallone" ? 2 : kind === "bouncer" ? 2 : kind === "mesa" ? 2 : kind === "pale" ? 2 : kind === "surface" ? 3 : kind === "flicker" ? 2 : 2; // F-GAME-94: the bar's scale is the spawn count, recorded once
    const m = {
      id: ++this._monsterSeq, realmId, gx, gy, kind,
      px: gx, py: gy, ppx: gx, ppy: gy, pheading: null, vx: 0, vy: 0, // F-GAME-127: prev-state born equal to curr (pheading mirrors the null heading born below); F-GAME-51: continuous position + velocity (cells, cells/tick); gx/gy are the DERIVED cell (Math.round of p), written here at spawn placement and by the integrator's sync only
      nativeRealmId: realmId, // where it rose; carrying never rewrites this
      hx: gx, hy: gy, // where it rose; where it rests (v5 despawn)
      restTicks: 0,
      // EE 1088 (P-3): the pack's memory — where the fox was last
      // known, and what the thing is doing about it.
      mode: null, lastKnown: null, searchTicks: 0,
      engaged: false, // EE 995: set once it enters the fox's sphere; F-GAME-33: clears again on disengage (see _disengage)
      beyondTicks: 0, // F-GAME-33: consecutive in-realm ticks spent beyond the engage radius while engaged
      reengageTicks: 0, // F-GAME-42: ticks left in the post-disengage hysteresis window (0 = free to engage)
      heading: null, // F-GAME-41: the monster's facing in subspace cell space (radians); born on engagement, turned at the cap
      commitTx: null, commitTy: null, commitTicks: 0, // F-GAME-97: the committed approach line (aim cell + ticks left)
      stalkPauseTicks: 0, stalkPaused: false, // F-GAME-97: the stalker's mid-range pause (ticks left; whether this engagement has taken it)
      // A2-MONSTER: the fight clock — ticks in this fight, the morph
      // stage they have earned, the action cycle, brace and recoil.
      fightTicks: 0, fightStage: 0, nextActionTick: 0, actionSeq: 0,
      // THE FLICKER: its fixed burst/stop beat — clock, current state,
      // and the burst target captured at the burst's start.
      _flickerClock: 0, _flickerBursting: kind === "flicker", _flickerTarget: null,
      _braceAcc: 0, // THE BRACEHOLD: its own pace ledger — never the husk's, never the snare's
      guardTicks: 0, recoilTicks: 0, hurtSeq: 0, strikeFlinchTicks: 0, hitsTaken: 0, // F-GAME-95: strikeFlinchTicks is the strike-applied reaction timer (visual only; see STRIKE_FLINCH_TICKS); F-GAME-96: hitsTaken counts landed strikes taken in the current fight (the aggression count)
      phase: 1 + (kernels.hash(`phase|${this._monsterSeq}`) % 2),
      alive: true,
      // EE 1034 (item 3): a surface thing takes TWO hits now — a
      // fight, not a swat. F-GROK-9: a glimmer takes THREE now —
      // the bare paw takes three landed strikes, the sword and
      // the Lance (damage 2) two — so a fought glimmer lives past its
      // Kindled morph (fight tick 4) and is seen larger before it
      // dies. The wisp keeps two; it is for learning on.
      // EE 1037 (item 3): the Shadow takes SIX true strikes now —
      // but see the gate below: most strikes are not true. The
      // number is not the difficulty; the shuttered Heart is.
      // F-GAME-61 (EE 1443): Will's played verdict — "fight was
      // far too easy" — the cadence alone did not bite, so the
      // Heart is deepened behind the same gate: hp 30, ten
      // charged Lance strikes on the exposed Heart, phases
      // still at the thirds (20/10). The gate still teaches.
      hp: spawnHp, maxHp: spawnHp, // THE BRACEHOLD: hp 4, the husk's count — the Star Lance fells it in two true strikes // Item #6: the husk is hard — four true strikes (the Lance's damage 2 fells it in two); F-GROK-9: the glimmer's 3 is above; THE FLICKER is hp 2 — the lightest fighting thing in the cast (paw x2, sword dmg x1, Star Lance dmg x1)
      boss: null, // EE 1037 (item 3): the Shadow's fight state (guardians only)
      // EE 1034 (item 3): one surface thing in three is a STALKER —
      // it runs to cut the fox off; the rest are hunters.
      role: kind === "surface"
        ? (kernels.hash(`role|${this._monsterSeq}`) % 3 === 0 ? "stalker" : "hunter")
        : kind === "husk" ? "hunter" // Item #6: always a hunter, never a stalker — it comes straight at the fox
        : kind === "flicker" ? "hunter" // THE FLICKER: always a hunter, never a stalker — it comes straight at the fox
        : kind === "bracehold" ? "hunter" // THE BRACEHOLD: always a hunter, never a stalker — it plants and comes straight at the fox
        : kind === "undercut" ? "hunter" // THE UNDERCUT: always a hunter, never a stalker — it comes straight at the fox
        : kind === "stratum" ? "stalker" // THE STRATUM: always a stalker, never a hunter — it runs to cut the fox off
        : kind === "thicket" ? "hunter" // THE THICKET: always a hunter, never a stalker — it comes straight at the fox, and its kin come with it
        : kind === "withe" ? "hunter" // THE WITHE: always a hunter, never a stalker — it comes straight at the fox, alone in the strands
        : kind === "bloom" ? "hunter" // THE BLOOM: always a hunter, never a stalker — it comes straight at the fox, alone in the lush
        : kind === "reach" ? "stalker" // THE REACH: always a stalker, never a hunter — it runs to cut the fox off, across the flat
        : kind === "pale" ? "hunter" // THE PALE: always a hunter, never a stalker — it comes straight at the fox across the bare flats, alone in the light
        : kind === "pillar" ? "stalker" // THE PILLAR: always a stalker, never a hunter — it runs to where the fox is going and posts itself there, in plain view
        : kind === "mesa" ? "hunter" // THE MESA: always a hunter, never a stalker — it comes straight at the fox across the steps, alone on the terraces
        : kind === "bouncer" ? "hunter" // THE BOUNCER: always a hunter, never a stalker — it comes straight at the fox, alone on the bounce
        : kind === "moss" ? "stalker" // THE MOSS: always a stalker, never a hunter — it runs to where the fox is going and posts itself in the moss on his line, in plain texture
        : kind,
    };
    this.monsters.push(m);
    return m;
  }
  // Carrying (Will, 2026-11-24): "monsters start out native to
  // different regions of subspace, but can be carried across by
  // the rifts players open." A carried thing thereafter LIVES in
  // the region it was carried to: its haunt (hx, hy) moves with
  // it, so the step and despawn logic treats it as a resident of
  // the new ground — it hunts there, drifts home there, and rests
  // and fades there like anything that rose there. Nativeness
  // does not move: nativeRealmId still names where it rose, and
  // carrying never rewrites it. 'surface' things and cinder husks
  // (Item #6) are carriable — wisps wait where they were set, and
  // the guardian keeps its hall.
  carryMonster(m, toRealmId, gx, gy) {
    if (!m || !m.alive) return false;
    if (m.kind === "wisp" || m.kind === "guardian") return false;
    const nativeId = m.nativeRealmId ?? m.realmId;
    m.realmId = toRealmId;
    m.gx = gx;
    m.gy = gy;
    m.px = gx; m.py = gy; m.vx = 0; m.vy = 0; // F-GAME-51: a carried thing arrives at rest — its continuous state is re-placed with its cell
    m.hx = gx;
    m.hy = gy;
    m.restTicks = 0;
    m.mode = null; // EE 1088 (P-3): carried through a rift, the trail is cold
    m.lastKnown = null;
    m.searchTicks = 0;
    this.log("carry", `${realmById(toRealmId).name} ${gx * 2 + 1},${gy * 2 + 1}`,
      `the dark thing is carried through a rift from ${realmById(nativeId).name}, where it rose, to ${realmById(toRealmId).name}, where it now lives`);
    return true;
  }
  monsterVisible(m) {
    if (!m.alive) return false;
    if (m.kind === "wisp") return true; // the training thing stays in the light
    if (m.engaged) return true; // EE 995: engaged things do not fade
    // Item #6: the husk does not phase-dance — it stays shown for
    // two phases of three (the Bright Charm's longer glimpse is
    // its natural state, inside this same visibility mechanism).
    if (m.kind === "husk") return m.phase !== 2;
    if (m.kind === "bracehold") return m.phase !== 2; // THE BRACEHOLD: a planted thing does not phase-dance either — shown two phases of three, like the husk
    if (m.kind === "bloom") return m.phase !== 2; // THE BLOOM: the lush holds it in the light — it does not phase-dance either; shown two phases of three, like the husk, at normal pace
    if (m.kind === "pale") return m.phase !== 2; // THE PALE: the brightest light in the world holds it in view — it does not phase-dance either; shown two phases of three, like the husk, at normal pace
    if (m.kind === "pillar") return m.phase !== 2; // THE PILLAR: on treeless flagged stone the realm holds it in view — it does not phase-dance either; shown two phases of three, like the husk, at normal pace
    // THE FLICKER: shown fully while prowling; while bursting it is between
    // glimpses — the phase mechanism inverted from the glimmer,
    // showing only on phase 2. Visibility only, never invulnerability.
    if (m.kind === "flicker") return m._flickerBursting ? m.phase === 2 : true;
    return m.phase === 0;
  }
  // A strike that lands: the thing is edited out of the world, and
  // the place keeps the scar — an override the generator will honor
  // on every future derivation of that chunk.
  strikeMonster(m, strikerCell = null) {
    if (!m.alive) return false;
    // A2-MONSTER: a braced thing turns the blow — the guard/brace
    // action's whole worth. The glance spends the brace, deals
    // nothing, and does not count as a landed strike (no recoil).
    // THE BRACEHOLD: its brace turns only a FRONTAL blow (the fox
    // inside its heading arc, the F-GAME-41 gate read the other
    // way) — a strike from behind its arc lands true and does not
    // spend the brace. With no striker cell named, the old rule
    // stands whole (the blow is read as frontal).
    if ((m.guardTicks || 0) > 0) {
      const rearArc = m.kind === "bracehold" && strikerCell &&
        facingErrorRad(m, strikerCell.x, strikerCell.y) > MONSTER_STRIKE_ARC_RAD + 1e-9;
      if (!rearArc) {
        m.guardTicks = 0;
        this.log("guard", realmById(m.realmId).name,
          `the ${m.kind === "husk" ? "cinder husk" : m.kind === "flicker" ? "flicker" : m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : m.kind === "stratum" ? "stratum" : m.kind === "thicket" ? "thicket" : m.kind === "withe" ? "withe" : m.kind === "bloom" ? "bloom" : m.kind === "reach" ? "reach" : m.kind === "pale" ? "pale" : m.kind === "pillar" ? "pillar" : m.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" : m.kind === "bouncer" ? "bouncer" : m.kind === "smallone" ? "small one" : "dark thing"} braces — the strike glances off`);
        return false;
      }
    }
    m.hp--;
    m.hitsTaken = (m.hitsTaken || 0) + 1; // F-GAME-96: a landed strike counts toward this fight's aggression (the glance above returns before this line; a miss never calls strikeMonster)
    // A2-MONSTER: every landed strike recoils the thing — the view
    // flinches its mesh on recoilTicks (the countdown lives
    // here; movement does not — the hunt's discipline is pinned). hurtSeq lets the view sound
    // the hurt noise exactly when a strike truly landed.
    m.recoilTicks = RECOIL_TICKS;
    m.strikeFlinchTicks = STRIKE_FLINCH_TICKS; // F-GAME-95: the reaction starts exactly here — a landed strike only (the glance above returns before this line, a miss never calls strikeMonster)
    m.hurtSeq = (m.hurtSeq || 0) + 1;
    if (m.hp > 0) {
      // F-GAME-96: the recoil — a real impulse in the physics state,
      // away from the blow. The wisp is exempt: it never engages or
      // integrates motion (it waits where it was set, for learning
      // on), so it keeps only its recoilTicks flinch, as shipped.
      if (m.kind !== "wisp") this._monsterStrikeRecoil(m, strikerCell);
      // EE 1023 (item 3): a struck thing AGGROES. It engages —
      // phase pinned, there to be struck at — and hunts the fox
      // past its haunt until the grudge cools (the monster step
      // keeps the clock). The training wisp is exempt: it waits
      // where it was set, for learning on.
      if (m.kind !== "wisp") {
        m.aggro = true;
        m.aggroTicks = AGGRO_TICKS;
        if (!m.engaged) { m.engaged = true; m.phase = 0; }
        // EE 1034 (item 3): the pack answers a blow. Surface things
        // near a struck thing share its grudge — striking one of a
        // group is striking the group. Item #6: the husk is
        // solitary — its blow calls no pack (and, its kind not
        // being "surface", a pack call never reaches it either).
        if (m.kind === "surface" || m.kind === "flicker" || m.kind === "undercut" || m.kind === "thicket") for (const o of this.monsters) {
          if (o === m || !o.alive || (o.kind !== "surface" && o.kind !== "flicker" && o.kind !== "undercut" && o.kind !== "thicket") ||
              o.realmId !== m.realmId) continue;
          const pdx = o.gx - m.gx, pdy = o.gy - m.gy;
          if (pdx * pdx + pdy * pdy > 64) continue;
          o.aggro = true;
          o.aggroTicks = Math.max(o.aggroTicks || 0, AGGRO_TICKS);
          if (!o.engaged) { o.engaged = true; o.phase = 0; }
        }
      }
      this.log("strike", realmById(m.realmId).name,
        `the ${m.kind === "guardian" ? "guardian" : m.kind === "husk" ? "cinder husk" : m.kind === "flicker" ? "flicker" : m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : m.kind === "stratum" ? "stratum" : m.kind === "thicket" ? "thicket" : m.kind === "withe" ? "withe" : m.kind === "bloom" ? "bloom" : m.kind === "reach" ? "reach" : m.kind === "pale" ? "pale" : m.kind === "pillar" ? "pillar" : m.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" : m.kind === "bouncer" ? "bouncer" : m.kind === "smallone" ? "small one" : "dark thing"} is struck and holds (${m.hp} left)`);
      return false;
    }
    m.alive = false;
    // F-GROK-9 (d): the dead thing's queued fight events die with
    // it — a status word ("it braces") must never outlive its creature.
    this.fightEvents = this.fightEvents.filter((ev) => ev.monsterId !== m.id);
    m.diedAt = this.tickCount; // the reaper's clock (v5, feedback #1)
    const bx = m.gx * 2 + 1, bz = m.gy * 2 + 1;
    const by = m.kind === "guardian" ? DUNGEON.floorY + 1 : heightAt(m.realmId, bx, bz) + 1;
    this.setOverride(m.realmId, bx, by, bz, BLOCK.SCAR);
    this.log("scar", `${realmById(m.realmId).name} ${bx},${bz}`,
      (m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale" || m.kind === "pillar" || m.kind === "mesa" || m.kind === "moss" || m.kind === "bouncer" || m.kind === "smallone") && m.nativeRealmId && m.nativeRealmId !== m.realmId
        ? `struck out of the world; the place keeps the scar — the ${m.kind === "husk" ? "cinder husk" : m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : m.kind === "stratum" ? "stratum" : m.kind === "thicket" ? "thicket" : m.kind === "withe" ? "withe" : m.kind === "bloom" ? "bloom" : m.kind === "reach" ? "reach" : m.kind === "pale" ? "pale" : m.kind === "pillar" ? "pillar" : m.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" : m.kind === "bouncer" ? "bouncer" : m.kind === "smallone" ? "small one" : "flicker"} rose in ${realmById(m.nativeRealmId).name}`
        : m.kind === "smallone" ? "the Small One was struck out of the world; the book remembers" : "struck out of the world; the place keeps the scar"); // THE SMALL ONE: killed at home, his scar line names him — the book remembers which foxes did (EE 1795-1796 design pin); every other kind's generic line stands
    return true;
  }

  // A2-MONSTER: one tick of the fight clock for one engaged thing.
  // Runs after its movement (the stage a tick earns never moves the
  // thing on that same tick). Fires the next repertoire action when
  // the schedule comes due; the action's world half happens here
  // (a brace raises guardTicks), and its view half —
  // hurt for the fox, sounds, words — is queued as a fight event
  // the view drains (the boss.slamTick idiom, generalized).
  _fightTick(m, pcx, pcy) {
    const rep = MONSTER_ACTIONS[m.kind] || [];
    if (!rep.length) return; // the wisp learns nothing
    if ((m.guardTicks || 0) > 0) m.guardTicks--;
    const fcRate = nocturnalStateFor(m.kind, this.phaseEE).fightClockRate; // L6 (EE 2972): a sluggish kind's fight clock kindles at half rate by day (rate 1 for every other case)
    if (fcRate >= 1 || (m._nocFightAcc = (m._nocFightAcc || 0) + fcRate) >= 1) {
      if (fcRate < 1) m._nocFightAcc -= 1;
      m.fightTicks = (m.fightTicks || 0) + 1;
    }
    const stage = monsterFightStage(m.kind, m.fightTicks);
    if (stage !== (m.fightStage || 0)) {
      m.fightStage = stage;
      this.fightEvents.push({ type: "monsterAction", action: "morph",
        monsterId: m.id, kind: m.kind, damage: 0, stage,
        gx: m.gx, gy: m.gy, realmId: m.realmId, tick: this.tickCount });
      this.log("morph", realmById(m.realmId).name,
        `the ${m.kind === "husk" ? "cinder husk" : m.kind === "guardian" ? "guardian" : m.kind === "flicker" ? "flicker" : m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : m.kind === "stratum" ? "stratum" : m.kind === "thicket" ? "thicket" : m.kind === "withe" ? "withe" : m.kind === "bloom" ? "bloom" : m.kind === "reach" ? "reach" : m.kind === "pale" ? "pale" : m.kind === "pillar" ? "pillar" : m.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" : m.kind === "bouncer" ? "bouncer" : m.kind === "smallone" ? "small one" : "dark thing"} morphs — ${FIGHT_STAGE_NAMES[m.kind][stage]} (stage ${stage})`);
    }
    if (!m.nextActionTick) m.nextActionTick = this.tickCount + monsterActionInterval(m.kind, stage, m.hitsTaken) - 1; // first action lands ON the interval-th fight tick (F-GAME-96: the cadence reads hits taken)
    if (this.tickCount < m.nextActionTick) return;
    m.nextActionTick = this.tickCount + monsterActionInterval(m.kind, stage, m.hitsTaken); // F-GAME-96: cadence escalation
    const action = rep[(m.actionSeq || 0) % rep.length];
    m.actionSeq = (m.actionSeq || 0) + 1;
    const dx = pcx - m.gx, dy = pcy - m.gy;
    const dist = Math.max(Math.abs(dx), Math.abs(dy)); // Chebyshev, the hunt's own measure
    const ev = { type: "monsterAction", action, monsterId: m.id, kind: m.kind,
      damage: 0, stage, gx: m.gx, gy: m.gy, realmId: m.realmId, tick: this.tickCount };
    // F-GAME-41: the front-arc gate — a tracked strike (lunge,
    // spit, shadow-spit) connects only with the fox inside
    // +/-MONSTER_STRIKE_ARC_RAD of the monster's heading at the
    // strike tick. A monster with no heading yet has never
    // hunted; it faces its fox by the old rule (error 0). The
    // guardian's slam is NOT here and takes no gate: it is an
    // own-cell 3x3 ground AoE applied in the view (game3.js),
    // avoided by not standing adjacent, not by out-facing it.
    const inArc = facingErrorRad(m, pcx, pcy) <= MONSTER_STRIKE_ARC_RAD + 1e-9;
    if (action === "lunge") {
      // A strike-range action: it connects within two cells. It does
      // NOT step the thing in subspace — monster movement has one
      // discipline (the hunt's steps, the snare's split, the husk's
      // pace), pinned exactly by the suite, and an action that
      // smuggled extra steps would break all three. The view
      // carries the lunge's motion (the mesh darts on the event).
      if (dist <= 2 && inArc) ev.damage = nocturnalDamageFor(m.kind, monsterActionDamage(m, 1), this.phaseEE); // F-GAME-41: distance AND facing
      if (ev.damage > 0) deathBandNote(m); // M2 row 95 (EE 3007, DERIVED): a lunge that will land inside the band holds it
      this.fightEvents.push(ev);
    } else if (action === "spit" || action === "shadow-spit") {
      const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach" || m.kind === "mesa") ? 9 : 11; // THE REACH: its spit reaches only nine, like the husk's and the withe's — it must close and cross; the 10-11 band is safe footing against it // THE WITHE: its spit falls short like the husk's — range 9; the 10-11 band is safe footing against it
      if (dist <= range && inArc) { // F-GAME-41: distance AND facing
        ev.damage = nocturnalDamageFor(m.kind, monsterActionDamage(m, m.kind === "guardian" ? 2 : 1), this.phaseEE);
        if (ev.damage > 0) deathBandNote(m); // M2 row 95 (EE 3007, DERIVED): a spit that will land inside the band holds it
        this.fightEvents.push(ev);
      }
    } else if (action === "guard" || action === "brace") {
      m.guardTicks = 3; // braced for the next three ticks; one glance spends it
      this.fightEvents.push(ev);
    } else if (action === "roar") {
      this.fightEvents.push(ev); // no damage: the sound of growing bolder
    }
  }
  drainFightEvents() {
    const evs = this.fightEvents;
    this.fightEvents = [];
    return evs;
  }

  // --- the Shadow (EE 1037, item 3) ------------------------------------------
  // The Unexpected Hall's guardian becomes a real fight. In the
  // world's terms: the Shadow bears the Heart at its chest, and the
  // Heart is its weak point (canon — Joy's barrow line: "Find the
  // Shadow, strike at the Heart"). Most of the time the Heart is
  // SHUTTERED — guarded, dim, and strikes glance off it. The fight
  // is a wheel the fox learns to read:
  //   patrol   — it walks its rounds of the hall and tends the stone
  //              (EE 3049: the dormancy is struck — before the fox comes
  //              he is AT WORK; see GUARDIAN_PATROL_ROUTE). It wakes to
  //              the fight on the shipped condition, the fox within 6.
  //   stalk    — woken, it comes at the fox (no intercept —
  //              F-GAME-41: like the hunters, it aims at the
  //              fox's current cell through its capped heading)
  //              until it stands in slam reach.
  //   telegraph — it REARS for 2 ticks (1 tick in phase 3): held
  //              still, eyes flaring. The tell is long on purpose:
  //              the lesson is *move*.
  //   slam     — one tick: it falls on its own cell and the cells
  //              beside it. game3 reads slamTick and applies the
  //              hurt (game3 owns all player hurt); a fox who
  //              moved a cell, jumped, or dashed is not there.
  //   exposed  — the slam spends it: 3 ticks (2 in phase 3) with
  //              the chest-Heart flared full. Strikes land true.
  //   wind/rush (phase 2+) — after an exposure it lowers, locks its
  //              line from its (capped) heading at rush start —
  //              never re-aimed mid-rush — and rushes up to 4 cells
  //              along it; then it is exposed again, briefly.
  // Phases derive from hp (guardianPhase): the fight tightens as
  // the Shadow loses it. If the fox leaves the hall's reach the
  // wheel goes back to its rounds; the wounds persist.
  // EE 3049 (GUARDIAN-DORMANCY, DESIGN-GUARDIAN-DORMANCY-ee3049.md): the
  // rounds. One leg per tick: turn toward the waypoint and walk it at
  // GUARDIAN_PATROL_PACE; on arrival a BOUNDED pause (the waypoint's dwell,
  // never above GUARDIAN_PATROL_PAUSE_MAX_TICKS) in which his head still
  // works — he faces the Stone at the Stone, sweeps the hall at the corners.
  // A leg that cannot be walked (the ground refuses it) is abandoned after
  // GUARDIAN_PATROL_LEG_MAX_TICKS so no push against geometry becomes a
  // stand. Waypoints are offsets from his post, so the rounds follow him
  // wherever the subspace seated him. No wake logic lives here.
  _guardianPatrol(m, b) {
    const route = GUARDIAN_PATROL_ROUTE;
    if (!(b.wp >= 0)) b.wp = 0; // a hand-staged or restored record carries no rounds yet
    if (!(b.dwell >= 0)) b.dwell = 0;
    if (!(b.leg >= 0)) b.leg = 0;
    const wp = route[b.wp % route.length];
    const tx = m.hx + wp.dx, ty = m.hy + wp.dy;
    if (b.dwell > 0) {
      b.dwell--;
      this._monsterSettle(m);
      if (wp.face) this._turnMonster(m, m.hx + wp.face.dx, m.hy + wp.face.dy);
      else m.heading = angleWrap((m.heading || 0) + (b.dwell % 2 ? 1 : -1) * GUARDIAN_PATROL_SWEEP_RAD);
      return;
    }
    if (Math.hypot(m.px - tx, m.py - ty) <= GUARDIAN_PATROL_ARRIVE_CELLS || b.leg >= GUARDIAN_PATROL_LEG_MAX_TICKS) {
      b.wp = (b.wp + 1) % route.length; b.leg = 0; b.dwell = Math.min(wp.dwell, GUARDIAN_PATROL_PAUSE_MAX_TICKS);
      return;
    }
    b.leg++;
    this._turnMonster(m, tx, ty);
    this._monsterMove(m, tx, ty, GUARDIAN_PATROL_PACE);
  }
  _guardianTick(m, pcx, pcy) {
    if (!m.boss) m.boss = { state: "patrol", t: 0, slamTick: -1, slamCell: null, rushDir: null, wp: 0, dwell: 0, leg: 0 };
    const b = m.boss;
    const phase = guardianPhase(m);
    const distC = Math.max(Math.abs(pcx - m.gx), Math.abs(pcy - m.gy));
    if (b.state === "patrol") {
      if (distC <= 6) {
        b.state = "stalk"; b.t = 0;
        m.engaged = true; m.phase = 0;
        m.heading = Math.atan2(pcy - m.gy, pcx - m.gx); // F-GAME-41: the heading is born facing the fox who woke it
        this.log("boss", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
          "the Shadow wakes — the fight for the Heart begins");
      } else {
        this._guardianPatrol(m, b); // EE 3049: he walks his rounds — never a statue waiting for a switch
      }
      return;
    }
    if (distC > 8 && b.state === "stalk") {
      b.state = "patrol"; b.t = 0; b.dwell = 0; b.leg = 0; // the fox is gone from the hall's reach: back to his rounds
      m.hitsTaken = 0; // F-GAME-96: the guardian's fight has ended — its escalation resets as _disengage resets the others' (death likewise ends it)
      return;
    }
    b.t++;
    if (b.state === "stalk") {
      // F-GAME-41: NO INTERCEPT in the stalk either (an extension
      // beyond the EE 1328 delta, which left the Shadow its own
      // intercept) — it aims at the fox's current cell, through
      // the same capped heading as the generic hunt.
      this._turnMonster(m, pcx, pcy);
      // F-GAME-51: the stalk is ONE integration at stalk pace —
      // steering aims at the fox's cell itself and the bounded
      // acceleration (A = 1) does the curving the aim cell used
      // to fake. Slam reach below reads the derived cell, as
      // shipped.
      this._monsterMove(m, pcx, pcy, phase === 3 ? 2 : 1, { hunt: true });
      const nd = Math.max(Math.abs(pcx - m.gx), Math.abs(pcy - m.gy));
      if (nd <= 1) {
        b.state = "telegraph"; b.t = 0;
        this.log("boss", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
          "the Shadow rears — its slam is coming");
      }
    } else if (b.state === "telegraph") {
      this._monsterSettle(m); // F-GAME-51: held — it plants its feet and its velocity dies inside the tell
      if (b.t >= (phase === 3 ? 1 : 2)) {
        b.state = "slam"; b.t = 0;
        b.slamTick = this.tickCount;
        b.slamCell = { gx: m.gx, gy: m.gy };
        this.log("boss", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
          "the Shadow falls — the slam lands");
      }
    } else if (b.state === "slam") {
      this._monsterSettle(m); // F-GAME-51: held
      b.state = "exposed"; b.t = 0;
    } else if (b.state === "exposed") {
      this._monsterSettle(m); // F-GAME-51: held
      if (b.t >= (phase === 3 ? 2 : 3)) {
        // The wheel alternates its spends: a slam's exposure is
        // followed (phase 2+) by the rush; a rush's exposure is
        // followed by the stalk, so the slam always comes round
        // again — neither attack is the whole fight.
        if (phase >= 2 && !b.afterRush) { b.state = "wind"; b.t = 0; }
        else { b.state = "stalk"; b.t = 0; b.afterRush = false; }
      }
    } else if (b.state === "wind") {
      // F-GAME-41: while it winds, the Shadow turns at the cap
      // like everything else; the rush direction is taken from
      // that heading at rush start and locked — no mid-rush
      // re-aim (the rush below reads rushDir only).
      this._turnMonster(m, pcx, pcy);
      this._monsterSettle(m); // F-GAME-51: held — the rush starts from a body at rest
      if (b.t >= 1) {
        b.rushDir = { x: Math.round(Math.cos(m.heading)), y: Math.round(Math.sin(m.heading)) };
        b.rushTravelled = 0;
        b.state = "rush"; b.t = 0;
      }
    } else if (b.state === "rush") {
      // F-GAME-51: steering suspended. The desired velocity is
      // rushDir x min(4, MONSTER_SPEED_CEILING) (EE 1427/1429) with
      // A = GUARDIAN_RUSH_ACCEL — rushDir locked
      // from the heading at rush start, never re-aimed. The rush
      // accumulates travelled distance and ends at 4 cells or
      // when the constraint pass fully blocks it; then exposed,
      // as shipped. The fox's cell refuses it (F-GAME-44) through
      // the same enterable() as every other motion.
      const d = b.rushDir || { x: 0, y: 0 };
      this._monsterKinematics(m);
      // EE 1427: on the final tick the desired speed is the
      // distance REMAINING of the 4-cell travel, so the travel
      // cap stays exact at the capped speed — the rush takes
      // the ticks it takes. A tick that moves nothing (the
      // constraint pass let only the in-cell axis through) is a
      // constraint-block too: the rush ends, exposed.
      const remain = 4 - (b.rushTravelled || 0);
      let dvx = d.x * Math.min(4, MONSTER_SPEED_CEILING, remain);
      let dvy = d.y * Math.min(4, MONSTER_SPEED_CEILING, remain);
      const dvLen = Math.hypot(dvx, dvy);
      if (dvLen > remain && dvLen > 1e-12) { dvx *= remain / dvLen; dvy *= remain / dvLen; }
      const res = this._monsterMove(m, m.px + dvx * 4, m.py + dvy * 4, 0,
        { desired: { x: dvx, y: dvy }, accel: GUARDIAN_RUSH_ACCEL });
      b.rushTravelled = (b.rushTravelled || 0) + res.moved;
      if (res.blocked || res.moved < 1e-9 || b.rushTravelled >= 4 - 1e-9) {
        this.log("boss", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
          "the Shadow rushes — and spends itself");
        b.state = "exposed"; b.t = 0; b.afterRush = true;
      }
    }
  }

  // --- gravity ---------------------------------------------------------------
  // v5 (feedback #25): down is remembered per WORLD, not per page.
  // A flip anywhere in a realm is the realm's down everywhere in
  // it, from then on — the memory lives on the realm, and every
  // scroll of the realm is kept in step with it. (PHYSICS Law 3
  // frames the naming as per-room; the per-world ruling is the
  // wider memory, and the law's text is Will's to amend — see
  // V5-REPORT.md.) Scrolls created before any flip still carry
  // their own gravDir, which gravityOf honors until the realm's
  // first flip sets the realm memory.

  gravityOf(realmId, sx, sy) {
    const remembered = this.realmGravity.get(realmId);
    if (remembered !== undefined) return remembered;
    const s = this.getScroll(realmId, sx, sy, false);
    return s ? s.gravDir : 1;
  }
  flipGravity(realmId, sx, sy) {
    const next = -this.gravityOf(realmId, sx, sy);
    this.realmGravity.set(realmId, next);
    for (const s of this.scrolls.values()) {
      if (s.realmId === realmId) s.gravDir = next;
    }
    this.log("warp", realmById(realmId).name,
      `down is now ${next > 0 ? "down" : "up"} across the whole realm — the world remembers`);
    return next;
  }
  // Attune this view to a gravity the SHARED chart declares (the
  // gravity scroll, demo10): the realm's down as read back from
  // subspace, applied without a flip's inscription — reading is not
  // writing. Every scroll of the realm is kept in step, exactly as
  // a flip keeps them. Returns true when the realm's down actually
  // changed under this call.
  applyRealmGravity(realmId, dir) {
    const next = dir < 0 ? -1 : 1;
    const changed = this.realmGravity.get(realmId) !== next;
    this.realmGravity.set(realmId, next);
    for (const s of this.scrolls.values()) {
      if (s.realmId === realmId) s.gravDir = next;
    }
    return changed;
  }

  // --- overrides (scars and other inscribed block edits) ----------------------

  setOverride(realmId, x, y, z, block) {
    if (!this.overrides.has(realmId)) this.overrides.set(realmId, new Map());
    this.overrides.get(realmId).set(`${x},${y},${z}`, block);
  }
  getOverride(realmId, x, y, z) {
    const m = this.overrides.get(realmId);
    return m ? m.get(`${x},${y},${z}`) : undefined;
  }

  // --- the chisel: granular deformation (feedback #10) ------------------
  // A block is not all-or-nothing any more. Each chisel stroke shapes
  // it down a level (the view draws it shrunk by its level); the
  // third stroke breaks it, and the breaking is an inscription — an
  // AIR override the generator honors forever. Shaping is written
  // too: levels live here, in the world truth, not in the view.
  chiselLevel(realmId, x, y, z) {
    const m = this.chisel.get(realmId);
    return m ? m.get(`${x},${y},${z}`) || 0 : 0;
  }
  // EE 1023 (item 1): rift links REGISTER in subspace. While a link
  // stands, the tick steps the far end's scroll alongside the
  // player's neighborhood — the two ends of a rift are stitched in
  // the simulation, so the world across the door stays alive while
  // the door stands. (Before EE 1023 a rift was a view-layer object
  // only; subspace now accommodates it.) Ends arrive in the view's
  // riftEnd shape; their scrolls are precomputed here.
  noteRiftLink(id, a, b) {
    this.riftLinks.set(id, {
      aRealm: a.realmId, asx: scrollOfBlock(a.landX), asy: scrollOfBlock(a.landZ),
      bRealm: b.realmId, bsx: scrollOfBlock(b.landX), bsy: scrollOfBlock(b.landZ),
    });
  }
  clearRiftLink(id) {
    this.riftLinks.delete(id);
  }

  // EE 1034 (item 5): the dragon flag. Beat 2's dragon, when it
  // dies, sets this. EE 1338: flight's gate no longer reads it —
  // purchase unlocks flight; the flag keeps its other meanings
  // (the dial's range gate still reads it). Nothing in this
  // build calls it in normal play; that absence is correct (the
  // dragon is Christmas), and the setter is wal-logged like
  // every world fact.
  setDragonKilled(v) {
    this.dragonKilled = !!v;
    if (v) this.log("dragon", "the chart",
      "the dragon is dead");
  }

  // EE 1034 (item 1): adopt the chart's resolved standing wormholes.
  // Returns the keys whose presence or shape changed, so the view
  // can rebuild exactly the chunks those tunnels touch.
  applyTunnels(tunnels) {
    const before = this.tunnels;
    this.tunnels = new Map((tunnels || []).map((t) => [t.key, t]));
    const changed = [];
    for (const [k, t] of this.tunnels) {
      if (!before.has(k) || before.get(k).ts !== t.ts) changed.push(k);
    }
    for (const k of before.keys()) if (!this.tunnels.has(k)) changed.push(k);
    return changed;
  }

  // P-1: adopt the chart's resolved geometry record (the mirror of
  // applyTunnels). Returns the "realm|x,y,z" keys whose standing
  // block changed, so the view can rebuild exactly the chunks those
  // cells touch.
  applyGeometry(resolved) {
    const before = this.geo;
    this.geo = resolved || new Map();
    const changed = [];
    for (const [realmId, m] of this.geo) {
      const bm = before.get(realmId);
      for (const [k, v] of m) {
        if (!bm || bm.get(k) !== v) changed.push(`${realmId}|${k}`);
      }
    }
    for (const [realmId, bm] of before) {
      const m = this.geo.get(realmId);
      for (const k of bm.keys()) {
        if (!m || !m.has(k)) changed.push(`${realmId}|${k}`);
      }
    }
    return changed;
  }

  chiselBlock(realmId, x, y, z) {
    const b = baseBlockAt(this, realmId, x, y, z);
    // v5 (feedback #11): a refusal now NAMES itself. There is no
    // depth limit and never was — three different things refuse,
    // and the view can finally say which one it was.
    if (b === BLOCK.BEDROCK) return { ok: false, level: 0, broke: false, reason: "bedrock" };
    if (b === BLOCK.DEEPSTONE) return { ok: false, level: 0, broke: false, reason: "deepstone" };
    if (b === BLOCK.AIR) return { ok: false, level: 0, broke: false, reason: "air" };
    if (this.getOverride(realmId, x, y, z) === BLOCK.AIR) {
      return { ok: false, level: 3, broke: true, reason: "gone" };
    }
    // EE 1023 (item 8): single click to carve. One stroke now does
    // what three did — the block breaks through, and the break is
    // the inscription, exactly as the third stroke's was. (The
    // degrees remain in the mesh for marks the older world already
    // carries; a fresh stroke finishes any degree it finds.)
    if (!this.chisel.has(realmId)) this.chisel.set(realmId, new Map());
    const m = this.chisel.get(realmId);
    m.delete(`${x},${y},${z}`);
    this.setOverride(realmId, x, y, z, BLOCK.AIR);
    this.log("break", `${realmById(realmId).name} ${x},${y},${z}`,
      "carved through in a single stroke — the mark stays");
    return { ok: true, level: 3, broke: true };
  }

  // --- the quest ----------------------------------------------------------------


  // Returns true exactly once: the moment the player first reaches
  // the deep stone. The prize is an inscription — a hat, granted in
  // the log, worn in the view.
  checkQuest(bx, by, bz) {
    if (this.questDone) return false;
    const d = DUNGEON.deepStone;
    const near =
      Math.abs(bx - d.x) <= 2 && Math.abs(bz - d.z) <= 2 && Math.abs(by - d.y) <= 3;
    if (!near) return false;
    this.questDone = true;
    this.hatGranted = true;
    this.log("quest", "the Deep Stone",
      "the deep stone is reached — the chart itself bows");
    this.log("grant", "the Deep Stone",
      "a hat is granted, and written down: it stays");
    return true;
  }
}

// ---------- gravity on the shared chart (demo10) --------------------------
// Will's ruling (2026-11-26): gravity is stored in subspace on a
// per-realm basis — a real change, not a local flag — and a player
// may shift a realm's gravity at most once per day per realm. The
// store is one append-only scroll on the shared chart phext (the
// gravity scroll): every shift is one line, and the realm's current
// down is its LATEST line — the scroll is the realm's memory, held
// in common by every fox. The shift lines double as the rate-limit
// ledger: a line naming this realm, this player, this day is the
// spent shift. Pure record logic lives here so the headless tests
// exercise exactly what the game decides with.
//
// Line shape: grav|<realmId>|<dir>|<player>|<day>|<ts>
//   dir: 1 (down is down) or -1 (down is up); day: YYYY-MM-DD local.

export function gravityShiftLine(realmId, dir, player, day, ts) {
  return `grav|${realmId}|${dir < 0 ? -1 : 1}|${player}|${day}|${ts}`;
}

export function parseGravityScroll(text) {
  if (!text) return [];
  const out = [];
  for (const ln of String(text).split("\n")) {
    const parts = ln.split("|");
    if (parts.length !== 6 || parts[0] !== "grav") continue;
    const [, realmId, dirRaw, player, day, tsRaw] = parts;
    const dir = Number(dirRaw), ts = Number(tsRaw);
    if (!realmId || !player || !/^\d{4}-\d{2}-\d{2}$/.test(day)) continue;
    if (dir !== 1 && dir !== -1) continue;
    if (!Number.isFinite(ts)) continue;
    out.push({ realmId, dir, player, day, ts });
  }
  return out;
}

// The realm's current down, per the records: the last record for a
// realm (in the order given) is its truth. Callers who merge
// read-back rows with still-queued local records order the array
// so the newest act stands last.
export function latestGravityByRealm(records) {
  const by = new Map();
  for (const r of records || []) by.set(r.realmId, r);
  return by;
}

// One shift per player per realm per day, judged against the
// records — read-back and queued alike, so a shift still in the
// outbox already counts as spent.
export function gravityShiftAllowed(records, realmId, player, day) {
  for (const r of records || []) {
    if (r.realmId === realmId && r.player === player && r.day === day) return false;
  }
  return true;
}

// F-2 (Libby playtest, EE 1129): the correction window. Will's
// standing rule — "the world still needs to still be playable
// after the inversion" — outranks the no-free-reversal shape of
// the daily rule where the two collide: a fox who flips into a
// landing that strands them (the Hall's ceiling, a pit's
// underside) had NO legal way back until tomorrow, because the
// flip itself spent the day. So: flipping back to the direction
// that stood before your own shift, within the window below, is
// a CORRECTION of that shift, not a new one. Judged purely from
// the records: the realm's latest line must be yours, from
// today, inside the window, and it must be your ONLY line in
// this realm today — after a correction the day is spent either
// way, so no toggle loop exists. Because direction is binary
// and yours is the realm's latest line, the correction
// necessarily restores the pre-shift direction. Returns the
// record being corrected, or null.
export const GRAVITY_CORRECTION_MS = 120000;
export function gravityCorrection(records, realmId, player, day, now) {
  let latest = null;
  let mineToday = 0;
  for (const r of records || []) {
    if (!r || r.realmId !== realmId) continue;
    if (r.dir !== 1 && r.dir !== -1) continue;
    if (!latest || r.ts >= latest.ts) latest = r;
    if (r.player === player && r.day === day) mineToday++;
  }
  if (!latest) return null;
  if (latest.player !== player || latest.day !== day) return null;
  if (mineToday !== 1) return null;
  if (now - latest.ts > GRAVITY_CORRECTION_MS) return null;
  return latest;
}

// A2-GRAV (F-2, the fall itself): the physics-time arrest for a
// gravity fall that has passed the plane where its landing surface
// must exist. The vault is generation: baseBlockAt lays it at
// CEIL_Y/CEIL_Y+1 over every column of an inverted realm, but the
// view's collision reads generated chunk data, and a chunk generated
// before the flip carries no vault until it is regenerated — and
// regeneration after a flip is local (the flip's own scroll is
// dirtied) and gradual (the signature sweep reaches only the first
// few loaded chunks), so a fox walking the vault can step into a
// still-stale chunk and fall UP through the open top of the world,
// into the Nothing, until the fall-out catch far above WORLD_H
// teleports it back. The correction window above cannot cover that
// fall: it only re-opens the shift gate, for the shifter alone, for
// 120 s — a fall minutes later, or under another fox's shift (whose
// record is the latest, so no correction is ever offered), has no
// correction at all. So the fall itself is arrested, at fall time,
// on the world's own rule: inverted, the vault plane is the ground,
// and a fall that has risen past the vault's underside without
// landing lands there — the same feet plane surfaceStandY names in
// the view (CEIL_Y - 0.01). The bedrock plane is the mirror bound
// under normal gravity: feet can never lawfully stand below the
// bedrock's top face (y = 1). Flight is exempt — flight holds the
// gravity term's place and answers to its own controls. Returns
// the feet y to land on, or null when the fall is lawful.
export function gravityFallArrest(gravDir, y, velY, flying) {
  if (flying) return null;
  if (gravDir < 0 && velY > 0 && y > CEIL_Y - 0.01) return CEIL_Y - 0.01;
  if (gravDir > 0 && velY < 0 && y < 1) return 1 + 1e-4;
  return null;
}

// ---------- wormhole tunnels (EE 1034, item 1) --------------------------------
// Will (EE 1034): the tunnel mechanism was the right transit; it
// "just lacked integration with the world's geometry" — and
// (00:55) "the warp tunnel you build is permanent" — and (00:58)
// "wormholes you craft are shared across all players - but if you
// form a new wormhole between the same two realms, your old one
// disappears."
//
// So a wormhole is a STRUCTURE and a RECORD. The record lives on
// the shared chart (scroll 1.1.1/1.1.8/1.1.1, append-only, gravity's
// discipline): craft lines and retirement lines, resolved on
// read-back into the standing set — per crafter, per unordered
// realm-pair, at most one stands; a new craft on the pair retires
// the crafter's old one. The structure is a bore in the world
// itself: genChunk stamps it (below) wherever a standing tunnel's
// end runs — real blocks, cut through rises, floored over dips,
// lined half in the home realm's stone and half in the far realm's,
// with a crystal course every five blocks. The bore is straight
// and axis-aligned: the block world is axis-aligned, and a curved
// bore would need non-block geometry — the fakery this replaces.
//
// Line shapes:
//   tun|<crafter>|<ts>|<endA>|<endB>
//     an end: <realmId>,<mx>,<mz>,<dx>,<dz>,<floorY>,<gdir>
//     (mx, mz): the mouth block; (dx, dz): the bore's unit axis,
//     pointing INTO the tunnel; floorY: the gravity surface's top
//     block at the mouth; gdir: down there (1 or -1).
//   tunx|<crafter>|<realmA>|<realmB>|<ts>   (pair sorted)

export const TUNNEL_LEN = 15; // blocks of bore from the mouth plane
const TUNNEL_BLOCKS = {
  // A2-CARVE (EE 1245): every realm lines its half of the bore in its
  // OWN block — one distinct substance per band, all eleven realms —
  // so the kaleido blend in tunnelBlockAt can actually show the two
  // realities meeting in the carved walls.
  nova: BLOCK.STONE, ashfall: BLOCK.BASALT, trust: BLOCK.SCAR,
  logos: BLOCK.SANDSTONE, willow: BLOCK.MOSS, elven: BLOCK.WOOD,
  delta: BLOCK.SHALE, halycon: BLOCK.VAULT,
  "ni-knight": BLOCK.BRICK, orchid: BLOCK.DEEPSTONE, plain: BLOCK.BEDROCK,
  workshop: BLOCK.CRYSTAL, // EE ~1395: the Workshop lines its bore in crystal — a twelfth distinct lining for a twelfth realm
  "blade-guide": BLOCK.EMBER, // F-GAME-52: the Blade Guide lines its bore in ember — a thirteenth distinct lining for a thirteenth realm
  "jenny-codex": BLOCK.REDROCK, // F-GAME-52: the Jenny Codex lines its bore in redrock — a fourteenth distinct lining for a fourteenth realm
};
export function tunnelBlockFor(realmId) {
  return TUNNEL_BLOCKS[realmId] ?? BLOCK.STONE;
}
export function tunnelKey(crafter, realmA, realmB) {
  const [a, b] = [realmA, realmB].sort();
  return `${crafter}|${a}|${b}`;
}
export function makeTunnel(crafter, endA, endB, ts) {
  return { key: tunnelKey(crafter, endA.realmId, endB.realmId),
    crafter, ends: { a: endA, b: endB }, ts };
}
export function tunnelEndAt(tunnel, realmId) {
  if (tunnel.ends.a.realmId === realmId) return tunnel.ends.a;
  if (tunnel.ends.b.realmId === realmId) return tunnel.ends.b;
  return null;
}
export function tunnelOtherRealm(tunnel, realmId) {
  return tunnel.ends.a.realmId === realmId
    ? tunnel.ends.b.realmId : tunnel.ends.a.realmId;
}
// Does this wormhole serve a ring planted at (x, z) in realmId,
// bound for otherRealm? The mouth within two blocks, the pair right.
export function tunnelServes(tunnel, realmId, otherRealm, x, z) {
  const e = tunnelEndAt(tunnel, realmId);
  if (!e || tunnelOtherRealm(tunnel, realmId) !== otherRealm) return false;
  const dx = e.mx + 0.5 - x, dz = e.mz + 0.5 - z;
  return dx * dx + dz * dz <= 4.0001;
}
// Does this wormhole serve a LINK between its two ends (a and b,
// each { realmId, x, z })? BOTH ends must match within two blocks
// — a single-end match is not enough (EE 1119): the slope link's
// Ashfall end coincides with the earlier Arrival tunnel's Ashfall
// mouth, so an either-end rule served the slope link a tunnel
// whose Nova end was the Arrival mouth, not the slope ring, and
// transit read along ~-21 and instantly unmade itself.
export function tunnelServesLink(tunnel, a, b) {
  return tunnelServes(tunnel, a.realmId, b.realmId, a.x, a.z) &&
    tunnelServes(tunnel, b.realmId, a.realmId, b.x, b.z);
}
// A point's place in an end's bore: `along` blocks from the mouth
// plane (negative outside, at the fox's back), `lat` the signed
// offset from the centerline.
export function tunnelProgress(end, x, z) {
  const rx = x - (end.mx + 0.5), rz = z - (end.mz + 0.5);
  return { along: rx * end.dx + rz * end.dz,
    lat: rx * end.dz - rz * end.dx };
}

// F-GAME-120 (EE 1721): a point's place along the APPROACH line —
// the land -> ring vector the fox actually walked, as a unit
// vector { x, z } captured when the transit began. `along` blocks
// from the mouth plane measured along that line (negative at the
// fox's back, the way he came), `lat` the signed offset from it.
// The bore is axis-snapped (tunnelEndSpec), so an exactly diagonal
// approach reads along/lat 1:1 in the bore's frame and a walk on
// the approach line strayed out of the bore frame long before it
// could complete; in its own frame the same walk is straight.
export function approachProgress(end, approach, x, z) {
  if (!approach) return null;
  const rx = x - (end.mx + 0.5), rz = z - (end.mz + 0.5);
  return { along: rx * approach.x + rz * approach.z,
    lat: rx * approach.z - rz * approach.x };
}
// The block a wormhole stamps at (x, y, z) — or null where it does
// not reach. Interior is AIR; floor, cap, walls and the far end
// wall are lining; a crystal course rings the bore every 5 blocks.
export function tunnelBlockAt(tunnel, realmId, x, y, z) {
  const end = tunnelEndAt(tunnel, realmId);
  if (!end) return null;
  const rx = x - end.mx, rz = z - end.mz;
  const along = rx * end.dx + rz * end.dz;
  if (along < 0 || along > TUNNEL_LEN) return null;
  const lat = rx * end.dz - rz * end.dx;
  if (lat < -2 || lat > 2) return null;
  // Height against the gravity surface at the mouth: rel 0 is the
  // surface block itself, rel grows AWAY from the surface (up into
  // the air under normal gravity; down off the vault when inverted).
  const rel = end.gdir > 0 ? y - end.floorY : end.floorY + 1 - y;
  if (rel < 0 || rel > 5) return null;
  const shell = rel === 0 || rel === 5 || lat === -2 || lat === 2 ||
    along === TUNNEL_LEN;
  if (!shell) return BLOCK.AIR;
  if (along % 5 === 0) return BLOCK.CRYSTAL;
  // A2-CARVE (EE 1244/1245): the fun-house quality lives in the
  // carved walls' MATERIAL, not in any overlay. The lining is a
  // kaleidoscope in the world's own blocks: a checker mirrored
  // about the bore's midpoint (mirrorAlong) and about its
  // centerline (|lat|), whose majority realm swaps at the
  // midpoint — the entry realm's band flecked with the
  // destination's on the near half, the destination's band
  // flecked with the entry's on the far half. The two realities
  // blend along the bore, in the substance the fox walks past.
  const other = tunnelOtherRealm(tunnel, realmId);
  const mirrorAlong = Math.min(along, TUNNEL_LEN - along);
  const checker = (mirrorAlong + Math.abs(lat)) % 2 === 0;
  const homeward = along * 2 < TUNNEL_LEN;
  const majority = homeward ? realmId : other;
  const minority = homeward ? other : realmId;
  return tunnelBlockFor(checker ? majority : minority);
}

export function tunnelLine(t) {
  const e = (x) => [x.realmId, x.mx, x.mz, x.dx, x.dz, x.floorY, x.gdir].join(",");
  return `tun|${t.crafter}|${t.ts}|${e(t.ends.a)}|${e(t.ends.b)}`;
}
export function tunnelRetireLine(crafter, realmA, realmB, ts) {
  const [a, b] = [realmA, realmB].sort();
  return `tunx|${crafter}|${a}|${b}|${ts}`;
}
function parseTunnelEnd(text) {
  const p = String(text).split(",");
  if (p.length !== 7) return null;
  const [realmId, mx, mz, dx, dz, floorY, gdir] = p;
  if (!REALMS.some((r) => r.id === realmId)) return null;
  const n = [mx, mz, dx, dz, floorY, gdir].map(Number);
  if (n.some((v) => !Number.isFinite(v))) return null;
  const [imx, imz, idx, idz, ifloor, igdir] = n;
  if ((Math.abs(idx) === 1) === (Math.abs(idz) === 1)) return null; // one axis only
  if (igdir !== 1 && igdir !== -1) return null;
  if (ifloor < 0 || ifloor >= WORLD_H) return null;
  return { realmId, mx: Math.trunc(imx), mz: Math.trunc(imz),
    dx: idx, dz: idz, floorY: Math.trunc(ifloor), gdir: igdir };
}
export function parseTunnelScroll(text) {
  if (!text) return [];
  const out = [];
  for (const ln of String(text).split("\n")) {
    const parts = ln.split("|");
    if (parts[0] === "tun" && parts.length === 5) {
      const [, crafter, tsRaw, ea, eb] = parts;
      const ts = Number(tsRaw);
      const a = parseTunnelEnd(ea), b = parseTunnelEnd(eb);
      if (!crafter || !Number.isFinite(ts) || !a || !b) continue;
      if (a.realmId === b.realmId) continue;
      out.push({ kind: "tun", ts, tunnel: makeTunnel(crafter, a, b, ts) });
    } else if (parts[0] === "tunx" && parts.length === 5) {
      const [, crafter, ra, rb, tsRaw] = parts;
      const ts = Number(tsRaw);
      if (!crafter || !Number.isFinite(ts)) continue;
      if (!REALMS.some((r) => r.id === ra) || !REALMS.some((r) => r.id === rb)) continue;
      const [a, b] = [ra, rb].sort();
      out.push({ kind: "tunx", ts, crafter, a, b });
    }
  }
  return out;
}
// The standing set, resolved from the records in the order given
// (callers order by ts, read-back last on ties, as gravity does):
// a craft stands unless a LATER craft or retirement for the same
// (crafter, pair) follows it.
export function resolveTunnels(records) {
  const by = new Map();
  for (const r of records || []) {
    if (r.kind === "tun") by.set(r.tunnel.key, r.tunnel);
    else if (r.kind === "tunx") by.delete(`${r.crafter}|${r.a}|${r.b}`);
  }
  return [...by.values()];
}

// ---------- the brush: shaping at more than one size (feedback #4) --------
// The chisel used to speak to one block at a time. A brush is a
// small volume of blocks shaped together with one stroke: the four
// sizes Will named — a single block, then 2x2x3, 3x3x2, 4x4x2
// (width x height x depth). The volume hangs on the block you aim
// at: width and height spread across the face you are looking at,
// depth reaches INTO the material, away from you. Pure geometry —
// the view aims, this module lays out the volume, chiselBlock
// judges each block in it on its own merits.
// ---------- mutable subspace geometry (P-1, EE 1087 batch) ----------------
// Will (EE 1087): world geometry itself becomes a subspace record.
// Gravity keeps a realm's down on the chart (1.1.1/1.1.5/1.1.1);
// wormholes keep crafted tunnels there (1.1.1/1.1.8/1.1.1); the
// geometry scroll (1.1.1/1.1.9/1.1.1, allocated by the scroll
// registry) is the third sibling: every shaping of the world is one
// append-only line, every client renders base world + the replayed
// record, and the record is the truth — shared by all players,
// persistent across sessions. Pure record logic lives here so the
// headless tests exercise exactly what the game decides with.
//
// Line shape: geo|<realmId>|<x>,<y>,<z>|<block>|<crafter>|<ts>
//   <block> is the resulting BLOCK id: 0 (AIR) is a carve; a
//   non-zero id is a raise/place of that block type. One line per
//   cell changed; a brush stroke is one edit event whose lines
//   share crafter + ts — the stroke's region is that line set.
//
// Ratified defaults (EE 1088, Will: "use your best judgement, nova
// fox is how the wavefront expands"): (a) all players may edit;
// (b) no per-player daily cap beyond the gateway's insert budget
// discipline; (c) edits do not decay; (d) cross-player same-cell
// conflicts resolve by record order — the last record in the
// scroll is the cell's truth, the same latest-line-wins gravity
// already runs on. (a) also covers a crafter's own supersession:
// their later edit to a cell replaces their earlier one in replay.
export function geometryLine(realmId, x, y, z, block, crafter, ts) {
  return `geo|${realmId}|${x},${y},${z}|${block}|${crafter}|${ts}`;
}

export function parseGeometryScroll(text) {
  if (!text) return [];
  const out = [];
  const known = new Set(Object.values(BLOCK));
  for (const ln of String(text).split("\n")) {
    const parts = ln.split("|");
    if (parts.length !== 6 || parts[0] !== "geo") continue;
    const [, realmId, cellRaw, blockRaw, crafter, tsRaw] = parts;
    if (!REALMS.some((r) => r.id === realmId)) continue;
    const cell = String(cellRaw).split(",").map(Number);
    if (cell.length !== 3 || cell.some((v) => !Number.isFinite(v))) continue;
    const [x, y, z] = cell.map(Math.trunc);
    if (y < 0 || y >= WORLD_H) continue;
    const block = Number(blockRaw), ts = Number(tsRaw);
    if (!known.has(block)) continue;
    if (!crafter || !Number.isFinite(ts)) continue;
    out.push({ realmId, x, y, z, block, crafter, ts });
  }
  return out;
}

// The shaped world, resolved: per realm, cell -> standing block.
// Records apply in scroll order; the last record for a cell is its
// truth (ratified default (d)).
export function resolveGeometry(records) {
  const by = new Map();
  for (const r of records || []) {
    if (!by.has(r.realmId)) by.set(r.realmId, new Map());
    by.get(r.realmId).set(`${r.x},${r.y},${r.z}`, r.block);
  }
  return by;
}

// The chisel's yield judge (P-2): what you see break is what you
// carry. A stroke's yield is the block that STANDS at the cell.
// Where the geometry record speaks with a placed block, that block
// is what stands — whatever the base generation buried under it —
// so the break belongs to the record path and the yield is the
// placed type. Where the record is silent, or has carved the cell
// away, the base block judges, exactly as the chisel always did.
// (Named EE 1101 by the P-2 probe, build #8: the judge was
// base-only, so a placed block re-filling a carved ground cell
// yielded the buried base type and the placed type vanished —
// ashfall (68,22,64), placed 7, pack +1 of 6, +0 of 7.)
export function chiselYield(sub, realmId, x, y, z) {
  const gm = sub && sub.geo ? sub.geo.get(realmId) : undefined;
  const gb = gm ? gm.get(`${x},${y},${z}`) : undefined;
  if (gb !== undefined && gb !== BLOCK.AIR) return { block: gb, placed: true };
  return { block: baseBlockAt(sub, realmId, x, y, z), placed: false };
}

// The write-time playability check (gravity's precedent, Will
// 2026-11-26: "the world still needs to still be playable after
// the inversion"). Judged BEFORE an edit is carved or recorded; a
// refusal is a name, not a silent no — the view says which one it
// was, as chisel refusals already do (feedback #11). `block` is the
// edit's resulting block: AIR for a carve, solid for a raise/fill.
// Returns null when the edit may stand.
export function geoEditRefusal(realmId, x, y, z, block) {
  // The arrival pad, any realm: carving strands arrivals in a pit,
  // filling buries them. The surface block and the air above it.
  const a = ARRIVAL[realmId];
  if (a && Math.abs(x - a.x) <= 1 && Math.abs(z - a.z) <= 1) {
    const h = heightAt(realmId, x, z);
    if (y === h || y === h + 1) return "spawn";
  }
  if (realmId !== DUNGEON.realm) return null;
  const d = DUNGEON;
  // The Deep Stone and the pedestal it stands on: the goal is not
  // geometry.
  if (x === d.deepStone.x && z === d.deepStone.z &&
      (y === d.deepStone.y || y === d.deepStone.y - 1)) return "deepstone";
  // The Hall's volume — its built structure and its interior air.
  // The Hall is a built place, not terrain.
  if (x >= d.x0 && x <= d.x1 && z >= d.z0 && z <= d.z1 &&
      y >= d.floorY && y <= d.ceilY) return "hall";
  // The entrance shaft: a solid fill above the ceiling seals the
  // only route down. Carving the shaft's walls seals nothing.
  if (block !== BLOCK.AIR &&
      Math.abs(x - d.shaftX) <= 1 && Math.abs(z - d.shaftZ) <= 1 &&
      y > d.ceilY) return "sealed-route";
  return null;
}

// ---------- fight skills, tier 2: the world skills (EE 1087 batch, P-4) -----
// Tier 1 (demo35) drew on the fox; tier 2 draws each skill from a
// world system — the geometry record, the realm's declared gravity,
// the spectral flute. The pure arithmetic lives here, beside the
// systems themselves; the view (game3.js) holds the stamps and the
// verbs. Nothing in this section writes to any scroll: the feint is
// read-only by construction, the snare is a field on the monster,
// and the shaping strike writes through P-1's geometry path in the
// view, gated by the pure gate below.

// The shaping strike's combat rate limit: one block mid-fight can
// never out-dig the shaping tools. A chisel stroke at the grand
// brush writes 16 geometry lines at a click; the strike writes ONE
// line, at most once per SHAPE_STRIKE_CD_MS, and at most
// SHAPE_STRIKE_WINDOW_MAX times in any SHAPE_STRIKE_WINDOW_MS
// window — a small, named share of the gateway's ~115/min insert
// budget the whole chart shares. Pure gate; the view keeps the
// counters (lastMs, windowStartMs, windowCount).
export const SHAPE_STRIKE_CD_MS = 1200;
export const SHAPE_STRIKE_WINDOW_MS = 60000;
export const SHAPE_STRIKE_WINDOW_MAX = 30;
export function shapeStrikeAllowed(nowMs, lastMs, windowStartMs, windowCount) {
  if (nowMs - lastMs < SHAPE_STRIKE_CD_MS) return false;
  if (nowMs - windowStartMs < SHAPE_STRIKE_WINDOW_MS &&
      windowCount >= SHAPE_STRIKE_WINDOW_MAX) return false;
  return true;
}

// The gravity feint: for a breath, the fox's personal gravity
// tilts toward the dodge. feintAccel returns the acceleration the
// movement step integrates (blocks/s^2): standing gravity is
// -23 * gravDir on y (the game's gravity constant, the view's own
// term); feinting quarters that pull (FEINT_GRAV_SCALE — the fox
// hangs) and lends the sideways bias FEINT_BIAS along the dodge
// direction. The y term follows gravDir, so the feint hangs
// toward the ceiling in an inverted realm exactly as it hangs
// toward the floor in an honest one. It reads the realm's
// declared down; it writes nothing, anywhere.
export const FEINT_GRAV_SCALE = 0.25;
export const FEINT_BIAS = 30;
export function feintAccel(gravDir, dirX, dirZ, active) {
  if (!active) return { ax: 0, ay: -23 * gravDir, az: 0 };
  return {
    ax: dirX * FEINT_BIAS,
    ay: -23 * gravDir * FEINT_GRAV_SCALE,
    az: dirZ * FEINT_BIAS,
  };
}

// The flute snare: a thing of the dark that hears the spectral
// flute moves at SNARE_FACTOR for SNARE_TICKS physics ticks (the
// tick runs every 650 ms; 6 ticks is about 3.9 s from the last
// note). Monster movement is whole cell-steps per tick, so the
// halving is an accumulator carried on the monster: snaredSteps
// feeds the tick's step count through it, and the whole steps
// come out averaging exactly SNARE_FACTOR over any window
// (speed 1 alternates 0,1; speed 2 takes 1; speed 3 takes 1,2).
export const SNARE_TICKS = 6;
export const SNARE_FACTOR = 0.5;
export function snareStepSplit(acc, steps) {
  const total = (acc || 0) + steps * SNARE_FACTOR;
  const whole = Math.floor(total);
  return [whole, total - whole];
}
export function snaredSteps(m, steps) {
  const [whole, acc] = snareStepSplit(m._snareAcc, steps);
  m._snareAcc = acc;
  return whole;
}

// Item #6 (THE CINDER HUSK): the husk's own pace. It is slow by
// nature, not by status — the snare's step-split discipline above
// applied through its own accumulator (never the snare's field:
// the husk is deaf, and the two must never share a ledger). Over
// any window it takes exactly half the steps a glimmer takes.
export function huskSteps(m, steps) {
  const [whole, acc] = snareStepSplit(m._huskAcc, steps);
  m._huskAcc = acc;
  return whole;
}

// Item #6: whether an Ashfall scroll rises a husk instead of a
// surface thing — one in four, hashed on the scroll's own identity
// (the realm seed and its coordinates, the phase/role hash idiom),
// so every derivation of the same scroll agrees.
export function huskRises(seed, sx, sy) {
  return kernels.hash(`${seed}|husk|${sx},${sy}`) % 4 === 0;
}

// THE FLICKER: its fixed, readable beat — never randomized. It bursts
// for FLICKER_BURST_TICKS ticks, then PROWLS for FLICKER_PROWL_TICKS
// ticks. The flute snare lengthens the prowl (and the tick slows its
// burst pace to ordinary glimmer pace).
// WHISTLER-REWORK (EE 3044, Will's ruling: "'stillness' isn't something
// to aspire to - strike it from anything we do"): the beat's second half
// was a held stop; it is now the prowl — he shifts across the line to
// the fox at prowl pace, circles the fox at strike reach, works the
// search ring and patrols where he rose. Every target the prowl aims at
// moves or stands out of reach, so the arrival taper never brakes him to
// rest. The beat's LENGTH is unchanged (3 + 6, snared 3 + 10), so every
// rhythm that reads flickerCycleTicks keeps its period. All numbers below
// are DERIVED (DESIGN-WHISTLER-REWORK-ee3044 §2) and retunable.
export const FLICKER_BURST_TICKS = 3;
export const FLICKER_PROWL_TICKS = 6;
export const FLICKER_SNARED_PROWL_TICKS = 10;
export function flickerCycleTicks(snared) {
  return FLICKER_BURST_TICKS + (snared ? FLICKER_SNARED_PROWL_TICKS : FLICKER_PROWL_TICKS);
}
export const FLICKER_PROWL_FACTOR = 0.5;  // DERIVED: the prowl's pace, a share of the glimmer pace (a quarter of the dash)
export const FLICKER_SHIFT_CELLS = 2;     // DERIVED: how far to his side the shift aims, from where he stands
export const FLICKER_SHIFT_CLOSE = 0.5;   // DERIVED: how far toward the fox the shift aim leans — a shift with intent, never a retreat
export const FLICKER_PATROL_RADIUS = 2;   // DERIVED: the ring he walks around where he rose (the reaper reads it as home)
export function flickerProwlPace(speed, snared) {
  return speed * FLICKER_PROWL_FACTOR * (snared ? SNARE_FACTOR : 1);
}
export function flickerDashPace(speed, snared) {
  return snared ? speed : speed * 2;
}
// The side of the shift flips every beat: left on even beats, right on odd.
export function flickerShiftSide(clock, snared) {
  return Math.floor((clock || 0) / flickerCycleTicks(snared)) % 2 === 0 ? 1 : -1;
}
// The shift aim: FLICKER_SHIFT_CELLS to his side of the line to the fox
// and FLICKER_SHIFT_CLOSE toward it, measured from where he stands now —
// so the aim walks with him and is never reached.
export function flickerShiftAim(px, py, fx, fy, side) {
  const dx = fx - px, dy = fy - py;
  const d = Math.hypot(dx, dy);
  const ux = d > 1e-9 ? dx / d : 1, uy = d > 1e-9 ? dy / d : 0;
  const s = side < 0 ? -1 : 1;
  return { x: px - uy * FLICKER_SHIFT_CELLS * s + ux * FLICKER_SHIFT_CLOSE,
           y: py + ux * FLICKER_SHIFT_CELLS * s + uy * FLICKER_SHIFT_CLOSE };
}
// Eight points round a centre at radius r, in walking order — one step
// further round each tick (the circle at strike reach, r = 1, and the
// patrol, r = FLICKER_PATROL_RADIUS).
const FLICKER_RING8 = [[1, 0], [1, 1], [0, 1], [-1, 1], [-1, 0], [-1, -1], [0, -1], [1, -1]];
export function flickerRingPoint(cx, cy, r, k) {
  const o = FLICKER_RING8[(((k || 0) % 8) + 8) % 8];
  return { x: cx + o[0] * r, y: cy + o[1] * r };
}
export function flickerRises(seed, sx, sy) {
  return kernels.hash(`${seed}|flicker|${sx},${sy}`) % 5 === 0;
}

// THE WHISTLER (F-GAME-90 slice 1, EE 1589): the flicker redesigned
// per MONSTER-REDESIGN-UNCANNY §3.1 — the 1928 mouse (Steamboat Willie
// iteration, public domain 2024): round ears, long thin tail, button
// shorts, oversized shoes, BARE knuckled hands, subspace monochrome.
// The wrongness is measured, and the measures live here as named
// constants + pure helpers so the suite can pin them exactly. The
// kind id stays "flicker" — its phase behaviour, fight tables, accel
// entry (2.0) and F-GAME-44 gates are untouched; this is its body,
// face, timing and voice, rebuilt with care.
export const WHISTLER_HEAD_D = 0.704; // head diameter, local units
export const WHISTLER_TOTAL_H = 1.5488; // = WHISTLER_HEAD_D x 2.2 exactly // total standing height, local units
export const WHISTLER_HEAD_TO_BODY_RATIO = 2.2; // head : total = 1 : 2.2 (the model's sheet reads ~1:3)
export const WHISTLER_ARM_BASE = 0.7; // the proportional arm for this body, local units
export const WHISTLER_ARM_FACTOR = 1.12; // arms +12% long — the hands reach the knees
export function whistlerArmLength() { return WHISTLER_ARM_BASE * WHISTLER_ARM_FACTOR; }
export const WHISTLER_TAIL_BASE = 0.951; // the proportional tail for this body, local units
export const WHISTLER_TAIL_FACTOR = 1.3; // tail +30% long
export const WHISTLER_TAIL_SEGMENTS = 6; // the tail is its own articulated chain, not a line
export const WHISTLER_TAIL_LAG_MS = 400; // it moves against his turn — ~0.4 s of lag
export function whistlerTailLength() { return WHISTLER_TAIL_BASE * WHISTLER_TAIL_FACTOR; }
// The split blink: left eye, then the right 180–260 ms later, NEVER
// together; while he is out of phase the eyes stay open, unblinking.
export const WHISTLER_BLINK_CYCLE_MS = 3600;
export const WHISTLER_BLINK_CLOSE_MS = 140;
export const WHISTLER_BLINK_OFFSET_MS = 220; // inside the designed 180–260 ms band
export function whistlerBlinkState(tMs, outOfPhase) {
  if (outOfPhase) return { leftClosed: false, rightClosed: false };
  const t = ((tMs % WHISTLER_BLINK_CYCLE_MS) + WHISTLER_BLINK_CYCLE_MS) % WHISTLER_BLINK_CYCLE_MS;
  return {
    leftClosed: t < WHISTLER_BLINK_CLOSE_MS,
    rightClosed: t >= WHISTLER_BLINK_OFFSET_MS && t < WHISTLER_BLINK_OFFSET_MS + WHISTLER_BLINK_CLOSE_MS,
  };
}
// The grin: the 1928 grin widened 15%, held 2.5 s past disengage.
export const WHISTLER_GRIN_BASE_W = 0.3;
export const WHISTLER_GRIN_FACTOR = 1.15;
export const WHISTLER_GRIN_HOLD_MS = 2500;
export function whistlerGrinWidth() { return WHISTLER_GRIN_BASE_W * WHISTLER_GRIN_FACTOR; }
export function whistlerGrinActive(engaged, msSinceDisengage) {
  if (engaged) return true;
  return msSinceDisengage !== null && msSinceDisengage !== undefined && msSinceDisengage <= WHISTLER_GRIN_HOLD_MS;
}
// WHISTLER-REWORK (EE 3044): the pause bound. Stillness is struck; no
// run of still ticks (his position moving < WHISTLER_STILL_EPS_CELLS in
// a monster tick) may exceed WHISTLER_STILL_MAX_TICKS — one beat of the
// world, 650 ms. (Replaces the struck 4 s idle-stillness cap.)
export const WHISTLER_STILL_MAX_TICKS = 1;
export const WHISTLER_STILL_MAX_MS = WHISTLER_STILL_MAX_TICKS * 650; // one MONSTER_TICK_MS
export const WHISTLER_STILL_EPS_CELLS = 0.02;
// Re-entry: he materializes mid-stride, with ONE frame of slide before
// the accel curve catches him (the shipped accel model is unchanged).
export const WHISTLER_REENTRY_SLIDE_FRAMES = 1;
export const WHISTLER_REENTRY_SLIDE_CELLS = 0.3;
// The gesture clock: advances only while he moves, frozen whole in
// the stillness — so he resumes MID-gesture, never from a reset pose.
export function whistlerGesturePhase(phase, moving, dtS) {
  return moving ? phase + dtS * 7 : phase;
}
// The whistle: four notes of a familiar-feeling tune in tempo, the
// fifth a quarter-tone flat (-50 cents), then silence one beat too
// long (two beats where one is expected). Its volume does NOT fall
// off with distance the way other sounds do — whistleGainAt is a
// constant, and that constancy is the design.
export const WHISTLE_BASE_HZ = 784;
export const WHISTLE_SEMITONES = [0, 2, 4, 7, 9];
export const WHISTLE_FLAT_CENTS = -50;
export const WHISTLE_NOTE_MS = 240;
export const WHISTLE_TRAILING_SILENCE_MS = 480;
export const WHISTLE_GAIN = 0.16;
export function whistleNoteHz(i, stage = 0) {
  const semi = WHISTLE_SEMITONES[i] + (i === WHISTLE_SEMITONES.length - 1 ? whistleFlatCentsAt(stage) / 100 : 0);
  return WHISTLE_BASE_HZ * Math.pow(2, semi / 12);
}
export function whistleGainAt(distanceCells) { return WHISTLE_GAIN; }

// WHISTLER-KEEPING-WORLD-BEGIN
// THE KEEPING (EE 2870, the Whistler's temporal carrier; design of record
// ~/claude-work/whistler-carrier/DESIGN.md). The dark keeps him, and the
// keeping accrues: each Whistler carries one age (seconds since the fox
// first glimpsed him) that only rises, mapped to four stages. The stage is
// SHOWN only on the frame he turns visible after being out of view, so he
// is never seen changing, only found changed. The stage marks time on sound
// (the tune runs down), surface (pale rime settles) and light (the halo
// steps). Stage 0 is the shipped Whistler exactly. Nothing here touches his
// pose, his stillness, or the fight; every function is pure and a function
// of the age alone. All numbers are DERIVED in the design and retunable.
export const WHISTLER_STAGE_AGE_SEC = [0, 20, 50, 90];
const WHISTLER_STAGE_NOTE_MS = [WHISTLE_NOTE_MS, 262, 292, 336];
const WHISTLER_STAGE_CENTS = [WHISTLE_FLAT_CENTS, -62, -78, -100];
const WHISTLER_STAGE_HALO = [0.55, 0.60, 0.67, 0.76];
export const WHISTLER_RIME_COUNT = [0, 6, 14, 24];
const whistlerStageClamp = (s) => (s >= 1 ? (s >= 3 ? 3 : Math.floor(s)) : 0);
export function whistlerStageForAge(sec) {
  if (!(sec >= 0)) return 0;
  let st = 0;
  for (let i = 1; i < WHISTLER_STAGE_AGE_SEC.length; i++) if (sec >= WHISTLER_STAGE_AGE_SEC[i]) st = i;
  return st;
}
// The commit rule: the shown stage may change only on the frame he turns
// visible after being out of view; then it catches up to his age, never down.
export function whistlerStageCommit(committed, ageStage, wasVisible, visNow) {
  const c = whistlerStageClamp(committed);
  return wasVisible === false && visNow === true ? Math.max(c, whistlerStageClamp(ageStage)) : c;
}
export function whistleNoteMsAt(stage) { return WHISTLER_STAGE_NOTE_MS[whistlerStageClamp(stage)]; }
export function whistleFlatCentsAt(stage) { return WHISTLER_STAGE_CENTS[whistlerStageClamp(stage)]; }
export function whistleTrailingSilenceMsAt(stage) { return 2 * whistleNoteMsAt(stage); }
export function whistlerHaloAt(stage) { return WHISTLER_STAGE_HALO[whistlerStageClamp(stage)]; }
// One Whistler's keeping, as plain data: { started, ageSec, stage, wasVisible }.
// The clock starts at the first glimpse (not at spawn); the age rises with
// every frame after; visibility and dt are the only inputs.
export function whistlerKeepingStep(s, visNow, dtS) {
  const v = visNow === true;
  if (!s || !s.started) return v ? { started: true, ageSec: 0, stage: 0, wasVisible: true } : { started: false, ageSec: 0, stage: 0, wasVisible: false };
  const ageSec = s.ageSec + (dtS > 0 ? dtS : 0);
  return { started: true, ageSec, stage: whistlerStageCommit(s.stage, whistlerStageForAge(ageSec), s.wasVisible, v), wasVisible: v };
}
// The rime: 24 matte flecks that settle in stages (6, then 8, then 10).
// Each centre sits ON the surface of the part it settles on, so a fleck
// stands out of it by half its own size at most (<= 0.015). Positions are
// in the host part's local frame, read from the Whistler's own build.
export const WHISTLER_RIME_MATERIAL = { color: 0xe8ffff, emissive: 0x000000, emissiveIntensity: 0 };
const rimeOn = (c, r, d) => {
  const n = Math.hypot(d[0] / r[0], d[1] / r[1], d[2] / r[2]);
  return [c[0] + d[0] / n, c[1] + d[1] / n, c[2] + d[2] / n];
};
const RIME_HEAD = { type: "ellipsoid", c: [0, 0, 0], r: [WHISTLER_HEAD_D / 2, WHISTLER_HEAD_D / 2, WHISTLER_HEAD_D / 2] };
const RIME_TORSO = { type: "boxTop", c: [0, 0.8, 0], y: 0.97, hx: 0.23, hz: 0.22 };
const RIME_ELBOW = { type: "ellipsoid", c: [0, -whistlerArmLength() * 0.51, 0], r: [0.048, 0.048, 0.048] };
const RIME_KNUCKLE = { type: "ellipsoid", c: [0.01, -whistlerArmLength() - 0.1, -0.016], r: [0.022, 0.022, 0.022] };
const RIME_FOREARM = { type: "cylY", r: 0.0325 };
const RIME_EYE = { type: "ellipsoid", c: [0, 0, 0], r: [0.085 * 0.45, 0.085 * 1.25, 0.085 * 0.8] };
const rimeTail = (i) => ({ type: "cylX", r: 0.021 - i * 0.002, len: whistlerTailLength() / WHISTLER_TAIL_SEGMENTS });
const rimeFleck = (stage, part, index, host, pos, size) => ({ stage, part, index, host, pos, size });
export const WHISTLER_RIME_PLAN = [
  // stage 1 (6): the torso's top, where dust lands first, and the crown of the head
  rimeFleck(1, "body", 0, RIME_TORSO, [-0.12, 0.97, -0.15], 0.026),
  rimeFleck(1, "body", 0, RIME_TORSO, [-0.12, 0.97, 0.15], 0.026),
  rimeFleck(1, "body", 0, RIME_TORSO, [0.06, 0.97, -0.17], 0.026),
  rimeFleck(1, "body", 0, RIME_TORSO, [0.06, 0.97, 0.17], 0.026),
  rimeFleck(1, "head", 0, RIME_HEAD, rimeOn(RIME_HEAD.c, RIME_HEAD.r, [0.12, 0.98, 0.15]), 0.024),
  rimeFleck(1, "head", 0, RIME_HEAD, rimeOn(RIME_HEAD.c, RIME_HEAD.r, [-0.08, 0.985, -0.15]), 0.024),
  // stage 2 (8): the elbows, one knuckle each, a forearm each, and the tail
  rimeFleck(2, "arm", 0, RIME_ELBOW, rimeOn(RIME_ELBOW.c, RIME_ELBOW.r, [0, 0.25, -0.97]), 0.02),
  rimeFleck(2, "arm", 1, RIME_ELBOW, rimeOn(RIME_ELBOW.c, RIME_ELBOW.r, [0, 0.25, 0.97]), 0.02),
  rimeFleck(2, "arm", 0, RIME_KNUCKLE, rimeOn(RIME_KNUCKLE.c, RIME_KNUCKLE.r, [0, 1, 0]), 0.014),
  rimeFleck(2, "arm", 1, RIME_KNUCKLE, rimeOn(RIME_KNUCKLE.c, RIME_KNUCKLE.r, [0, 1, 0]), 0.014),
  rimeFleck(2, "arm", 0, RIME_FOREARM, [0.0325, -whistlerArmLength() * 0.755, 0], 0.018),
  rimeFleck(2, "arm", 1, RIME_FOREARM, [0.0325, -whistlerArmLength() * 0.755, 0], 0.018),
  rimeFleck(2, "tail", 5, rimeTail(5), [-whistlerTailLength() / WHISTLER_TAIL_SEGMENTS / 2, 0.021 - 5 * 0.002, 0], 0.018),
  rimeFleck(2, "tail", 3, rimeTail(3), [-whistlerTailLength() / WHISTLER_TAIL_SEGMENTS / 2, 0.021 - 3 * 0.002, 0], 0.018),
  // stage 3 (10): the lid of each eye (three a side), the head's far side, the torso's back
  rimeFleck(3, "eye", "left", RIME_EYE, rimeOn(RIME_EYE.c, RIME_EYE.r, [0, 1, 0]), 0.012),
  rimeFleck(3, "eye", "left", RIME_EYE, rimeOn(RIME_EYE.c, RIME_EYE.r, [0, 0.9, 0.4]), 0.012),
  rimeFleck(3, "eye", "left", RIME_EYE, rimeOn(RIME_EYE.c, RIME_EYE.r, [0, 0.9, -0.4]), 0.012),
  rimeFleck(3, "eye", "right", RIME_EYE, rimeOn(RIME_EYE.c, RIME_EYE.r, [0, 1, 0]), 0.012),
  rimeFleck(3, "eye", "right", RIME_EYE, rimeOn(RIME_EYE.c, RIME_EYE.r, [0, 0.9, 0.4]), 0.012),
  rimeFleck(3, "eye", "right", RIME_EYE, rimeOn(RIME_EYE.c, RIME_EYE.r, [0, 0.9, -0.4]), 0.012),
  rimeFleck(3, "head", 0, RIME_HEAD, rimeOn(RIME_HEAD.c, RIME_HEAD.r, [0.35, 0.86, -0.36]), 0.022),
  rimeFleck(3, "head", 0, RIME_HEAD, rimeOn(RIME_HEAD.c, RIME_HEAD.r, [-0.3, 0.88, 0.37]), 0.022),
  rimeFleck(3, "body", 0, RIME_TORSO, [-0.2, 0.97, 0], 0.024),
  rimeFleck(3, "body", 0, RIME_TORSO, [0.15, 0.97, 0], 0.024),
];
// WHISTLER-KEEPING-WORLD-END

// THE CAPTAIN (F-GAME-90 slice 2, EE 1689 design): the guardian
// redesigned per MONSTER-REDESIGN-UNCANNY §3.3 — Pete as depicted in
// the 1928 cartoons (Steamboat Willie iteration, public domain 2024):
// bulk, belly, peg leg, captain's posture, at guardian scale in the
// Unexpected Hall. The wrongness is measured, and the measures live
// here as named constants + pure helpers so the suite can pin them
// exactly. The kind id stays "guardian" — its phases (exact-thirds,
// F-GAME-61), bared Heart and its gate, slam with its shipped Y-gate,
// shadow-spit / roar repertoire, hp and fight tables are untouched;
// this is its body, gait, timing and voice, rebuilt with care.
// Teaching addition (§3.3): authority kept too long in the dark.
// --- Proportion: the head is 8% too SMALL for the bulk (the inverse
// of the Whistler's drift — the roster varies its direction).
export const CAPTAIN_HEAD_BASE_D = 0.68; // the proportional head diameter for this bulk, local units
export const CAPTAIN_HEAD_SCALE = 0.92; // head 8% too small: the stated drift
export function captainHeadD() { return CAPTAIN_HEAD_BASE_D * CAPTAIN_HEAD_SCALE; }
export const CAPTAIN_TOTAL_H = 1.9; // total standing height, local units (before the shipped 1.7 guardian scale)
// --- The limp: the peg leg is on the WRONG side from the 1928 frames
// (the mesh carries it on the side the frames do not), and the gait
// asymmetry is built into the accel model: accel on the whole-leg
// stride 100%, on the peg stride 62%. A stride is CAPTAIN_STRIDE_CELLS
// of distance the body actually travelled (captainAdvanceStride is
// fed _monsterMove's post-constraint moved distance), so the limp
// scales acceleration ONLY — it never writes a position, never
// changes a desired velocity's direction, and every displacement
// still passes _monsterMove's constraint pass (_monsterEnterable:
// the F-GAME-44 bubble plus _monsterPassable's guardian Hall bounds).
// Composition (F-GAME-114): per-stride accel composes multiplicatively
// inside monsterAccelFor, upstream of the desired-velocity ceiling
// clamp and the constraint pass — no movement source in this design
// displaces the body through walls.
export const CAPTAIN_STRIDE_CELLS = 1.0; // one stride = one cell of travelled distance
export const CAPTAIN_LIMP_WHOLE_FACTOR = 1.0; // accel on the whole-leg stride: 100%
export const CAPTAIN_LIMP_PEG_FACTOR = 0.62; // accel on the peg stride: 62%
export function captainStrideIsPeg(strideIndex) { return ((strideIndex || 0) % 2) === 1; } // strides alternate; the odd strides are the peg's
export function captainAccelFactor(strideIndex) {
  return captainStrideIsPeg(strideIndex) ? CAPTAIN_LIMP_PEG_FACTOR : CAPTAIN_LIMP_WHOLE_FACTOR;
}
export function captainAdvanceStride(m, movedCells) {
  if (!m || !(movedCells > 0)) return m ? (m._captainStride || 0) : 0;
  m._captainStrideAcc = (m._captainStrideAcc || 0) + movedCells;
  while (m._captainStrideAcc >= CAPTAIN_STRIDE_CELLS) {
    m._captainStrideAcc -= CAPTAIN_STRIDE_CELLS;
    m._captainStride = (m._captainStride || 0) + 1;
  }
  return m._captainStride || 0;
}
// --- He NEVER blinks (the roster's blink rule: only the Captain
// never blinks; the others blink wrong). No blink state exists for
// him at all — this helper is the pin: at every time, both eyes open.
export function captainBlinkState(tMs) { return { leftClosed: false, rightClosed: false }; }
// --- Head lag: the head is a half-second behind the body in every
// turn, then arrives ALL AT ONCE. While the body is turning, the
// head wears the heading from CAPTAIN_HEAD_LAG_MS ago; the moment
// the body stops turning, the head snaps to the body's heading.
export const CAPTAIN_HEAD_LAG_MS = 500; // a half-second, exactly as designed
export function captainHeadYaw(bodyYaw, laggedYaw, bodyTurning) {
  return bodyTurning ? laggedYaw : bodyYaw;
}
// --- The still phase: between phases he stands still a full 3 s,
// breathing audibly, doing nothing — while the grip closes on
// nothing, slowly. The clock is pure; the view (syncCaptain) starts
// it at each phase change (guardianPhase) and wears it.
export const CAPTAIN_STILL_MS = 3000; // a full 3 s, exactly as designed
export function captainStillActive(msSincePhaseChange) {
  return msSincePhaseChange !== null && msSincePhaseChange !== undefined
    && msSincePhaseChange >= 0 && msSincePhaseChange < CAPTAIN_STILL_MS;
}
// The Captain's own gesture clock (his legs swing on it; it freezes
// whole in the still phase). His own helper — the Whistler's gesture
// clock is the Whistler's, and none of his measures are reused here.
export function captainGesturePhase(phase, moving, dtS) {
  return moving ? phase + dtS * 7 : phase;
}
export function captainGripClose(msSincePhaseChange) {
  if (msSincePhaseChange === null || msSincePhaseChange === undefined || msSincePhaseChange <= 0) return 0;
  return Math.min(1, msSincePhaseChange / CAPTAIN_STILL_MS); // fully closed exactly as the still phase ends
}
// --- The face does not change at all when the Heart bares: one face
// descriptor for every heart state — no blink, no expression shift.
export function captainFaceFor(heartBared) {
  return { blink: false, expression: "unchanged", eyesTrackFox: true };
}
// --- The mouth opens ONLY for the roar: a pure window after a roar.
export const CAPTAIN_MOUTH_OPEN_MS = 700; // the roar's open window
export function captainMouthOpen(msSinceRoar) {
  if (msSinceRoar === null || msSinceRoar === undefined || msSinceRoar < 0) return 0;
  if (msSinceRoar >= CAPTAIN_MOUTH_OPEN_MS) return 0;
  return msSinceRoar < 120 ? msSinceRoar / 120 : 1; // opens over 120 ms, held, then shut
}
// --- Sound: no whistle — a low note, held, from nowhere in
// particular, a fifth BELOW the Whistler's first note. The Whistler's
// first note is whistleNoteHz(0) = WHISTLE_BASE_HZ (784 Hz); a
// perfect fifth below is -7 semitones: 784 x 2^(-7/12) = 523.25 Hz.
export const CAPTAIN_NOTE_INTERVAL_SEMITONES = -7; // a perfect fifth below
export const CAPTAIN_NOTE_HOLD_MS = 2600; // held, not phrased
export const CAPTAIN_NOTE_GAIN = 0.1;
export function captainNoteHz() { return whistleNoteHz(0) * Math.pow(2, CAPTAIN_NOTE_INTERVAL_SEMITONES / 12); }
// His peg strikes the floor a SIXTEENTH late against his step cycle.
export const CAPTAIN_STEP_CYCLE_MS = 1300; // two world ticks (650 ms) per full step cycle
export const CAPTAIN_PEG_LATE_FRACTION = 1 / 16; // a sixteenth late, exactly as designed
export function captainPegStrikeDelayMs(stepCycleMs) { return stepCycleMs * CAPTAIN_PEG_LATE_FRACTION; }
// The roar is pitched a quarter-tone under the Hall's own resonance.
// The Hall's resonance is a named design constant of this build (the
// low mode of the Hall's volume); a quarter-tone is -50 cents — the
// Captain's OWN constant, not the Whistler's flat-fifth constant.
export const CAPTAIN_HALL_RESONANCE_HZ = 98; // the Hall's own low resonance, Hz
export const CAPTAIN_ROAR_CENTS = -50; // a quarter-tone under
export function captainRoarHz() { return CAPTAIN_HALL_RESONANCE_HZ * Math.pow(2, CAPTAIN_ROAR_CENTS / 1200); }

// THE HONEYBEAR (F-GAME-90 slice 3, EE 1709 design): the glimmer
// redesigned per MONSTER-REDESIGN-UNCANNY §3.2 — Shepard's 1926 bear
// (Winnie-the-Pooh as drawn by E. H. Shepard, public domain 2022):
// round belly, small ears, dot-eyed, unclothed — the absence of the
// famous shirt is itself the first wrong note. The wrongness is
// measured, and the measures live here as named constants + pure
// helpers so the suite can pin them exactly. The kind id stays
// "surface" — its hp, stage ticks/names, action repertoire and
// tables, pack aggro, snare behaviour and phase discipline are
// untouched; this is its body, gait, timing and voice, rebuilt with
// care. Teaching addition (§3.2): not everything slow is safe, and
// not everything familiar is itself.
// --- Proportion: the head is a child's drawing of the bear — 10%
// too LARGE (the roster varies its drift: the Whistler's head is
// +20% relative, the Captain's 8% too small, his 10% too large).
export const HONEYBEAR_HEAD_BASE_D = 0.62; // the proportional head diameter for this body, local units
export const HONEYBEAR_HEAD_SCALE = 1.10; // head 10% too large: the stated drift
export function honeybearHeadD() { return HONEYBEAR_HEAD_BASE_D * HONEYBEAR_HEAD_SCALE; }
export const HONEYBEAR_TOTAL_H = 1.85; // total standing height, local units
// --- The tilt: the head is tilted 6 degrees and the tilt NEVER
// corrects — at every time, in every state, the same 6 degrees.
export const HONEYBEAR_HEAD_TILT_DEG = 6; // degrees, exactly as designed
export function honeybearHeadTiltRad() { return HONEYBEAR_HEAD_TILT_DEG * Math.PI / 180; }
export function honeybearHeadTiltAt(tMs) { return honeybearHeadTiltRad(); } // never corrects: time is not an input to the answer
// --- The walk: one frame short — a visible hitch every FOURTH
// step, built from the walk cycle itself (the hitch step's cycle
// carries one frame fewer), not a stutter effect laid over it. A
// step is HONEYBEAR_STEP_CELLS of distance the body actually
// travelled (honeybearAdvanceSteps is fed _monsterMove's
// post-constraint moved distance), so the hitch scales
// acceleration/presentation ONLY — it never writes a position,
// never changes a desired velocity's direction, and every
// displacement still passes _monsterMove's constraint pass
// (_monsterEnterable: the F-GAME-44 bubble plus _monsterPassable).
// Composition (F-GAME-51): per-step accel composes inside
// _monsterMove's integration, downstream of monsterAccelFor and
// upstream of the desired-velocity ceiling clamp and the
// constraint pass — no movement source in this design displaces
// the body through walls.
export const HONEYBEAR_STEP_CELLS = 0.6; // one step = 0.6 cells of travelled distance
export const HONEYBEAR_HITCH_EVERY = 4; // every fourth step hitches
export function honeybearStepIsHitch(stepIndex) { return (((stepIndex || 0) % HONEYBEAR_HITCH_EVERY) + HONEYBEAR_HITCH_EVERY) % HONEYBEAR_HITCH_EVERY === HONEYBEAR_HITCH_EVERY - 1; } // steps 3, 7, 11, ... are the hitch steps
export function honeybearWalkCycleFrames(stepIndex) { return honeybearStepIsHitch(stepIndex) ? 3 : 4; } // the hitch step's cycle is one frame short
export function honeybearAdvanceSteps(m, movedCells) {
  if (!m || !(movedCells > 0)) return m ? (m._honeybearStep || 0) : 0;
  m._honeybearStepAcc = (m._honeybearStepAcc || 0) + movedCells;
  while (m._honeybearStepAcc >= HONEYBEAR_STEP_CELLS) {
    m._honeybearStepAcc -= HONEYBEAR_STEP_CELLS;
    m._honeybearStep = (m._honeybearStep || 0) + 1;
  }
  return m._honeybearStep || 0;
}
// --- Honey-slow accel, heavy decel: he starts like wading and
// stops like a dropped weight. The accel factor scales the rate
// inside _monsterMove (0.55 plain, 0.30 on the hitch step); the
// decel factor multiplies his own rate at the backward clamp, so
// slowing is DECEL_FACTOR x faster than his own starting — the
// asymmetry is the feel, and both compose inside the shipped
// model: MONSTER_ACCEL.surface stays 1.0 and the ceilings stand.
export const HONEYBEAR_ACCEL_FACTOR = 0.55; // honey-slow: he starts like wading
export const HONEYBEAR_HITCH_ACCEL_FACTOR = 0.30; // the hitch step barely spools
export function honeybearAccelFactor(stepIndex) {
  return honeybearStepIsHitch(stepIndex) ? HONEYBEAR_HITCH_ACCEL_FACTOR : HONEYBEAR_ACCEL_FACTOR;
}
export const HONEYBEAR_DECEL_FACTOR = 2.4; // heavy decel: he stops like a dropped weight
// The Honeybear's own gesture clock: advances while he moves,
// except on a hitch step, when the walk cycle is one frame short
// and the gesture holds for that frame — his own helper; neither
// the Whistler's nor the Captain's clock is reused here.
export function honeybearGesturePhase(phase, moving, dtS, stepIndex) {
  return moving && !honeybearStepIsHitch(stepIndex) ? phase + dtS * 6 : phase;
}
// --- The gaze: when he looks at the fox he looks slightly PAST
// him — a constant offset of ~4 degrees, always.
export const HONEYBEAR_GAZE_OFFSET_DEG = 4; // ~4 degrees past the fox, exactly as designed
export function honeybearGazeOffsetRad() { return HONEYBEAR_GAZE_OFFSET_DEG * Math.PI / 180; }
export function honeybearGazeYaw(heading) { return (heading || 0) + honeybearGazeOffsetRad(); }
// --- The solid head: where the glimmer shimmers, his outline
// shimmers EXCEPT the head — the head stays solid while the body
// goes faint. The shipped phase-visibility stands (this helper
// decides no visibility); it is the presentation split, head vs
// body: any body presence at all carries a fully solid head.
export function honeybearHeadOpacity(bodyOpacity) { return bodyOpacity > 0 ? 1 : 0; }
// --- Breath: it moves the BELLY, not the head — a slow swell the
// view applies to the belly mesh only; the head group is never
// scaled or bobbed by it.
export const HONEYBEAR_BREATH_MS = 3600; // one slow breath
export function honeybearBreathScale(tMs) { return 1 + 0.045 * Math.sin((tMs || 0) * Math.PI * 2 / HONEYBEAR_BREATH_MS); }
// --- Sound: a hum in the bear's register — the right tune family,
// the notes arriving in the right order but with the gaps wrong:
// the rests are where the notes should be, ONCE per phrase. The
// phrase is five slots; exactly one slot (HONEYBEAR_HUM_REST_INDEX)
// is a rest where a note should be, and the remaining notes keep
// their order and pitch.
export const HONEYBEAR_HUM_BASE_HZ = 196; // the bear's register (G3)
export const HONEYBEAR_HUM_SEMITONES = [0, 4, 7, 4, 0]; // the phrase's notes, in order
export const HONEYBEAR_HUM_REST_INDEX = 2; // the third slot rests where a note should be
export const HONEYBEAR_HUM_NOTE_MS = 340;
export const HONEYBEAR_HUM_GAIN = 0.12;
export function honeybearHumPhrase() {
  return HONEYBEAR_HUM_SEMITONES.map((semi, i) => i === HONEYBEAR_HUM_REST_INDEX ? null : semi);
}
export function honeybearHumNoteHz(slotIndex) {
  const phrase = honeybearHumPhrase();
  if (slotIndex < 0 || slotIndex >= phrase.length || phrase[slotIndex] === null) return null;
  return HONEYBEAR_HUM_BASE_HZ * Math.pow(2, phrase[slotIndex] / 12);
}

// THE LONG-EARS (F-GAME-90 slice 4, EE 1731 design): the pillar
// redesigned per MONSTER-REDESIGN-UNCANNY §3.4 — Oswald, the Lucky
// Rabbit of the 1927–1928 cartoons (public domain): long ears at
// pillar height, a white face, a monument's body. Ni-Knight's
// pillar is a rabbit who stood still too long. The wrongness is
// measured, and the measures live here as named constants + pure
// helpers so the suite can pin them exactly. The kind id stays
// "pillar" — its hp 3, FIGHT_STAGE_TICKS [10, 20], stage names
// [Flagged, Posted, Pillared], MONSTER_ACTIONS [guard, lunge,
// spit], FIGHT_ACTION_BASE_TICKS 6, spit range 11, pillarRises
// 1-in-4 before the bracehold branch, phase!=2 visibility,
// carriable, cap-counted, scar-only drops are untouched; this is
// its body, ears, eyes, motion and voice, rebuilt with care.
// Teaching addition (§3.4): stillness is a posture, not an absence.
// --- The ears move INDEPENDENTLY: one tracks the fox, one tracks
// BEHIND the fox, each with its own lag (0.3 s / 0.9 s). The view
// samples the two target yaws every frame; each ear wears the yaw
// its target had lagMs ago (longearsLaggedYaw).
export const LONGEARS_EAR_FOX_LAG_MS = 300; // 0.3 s, exactly as designed
export const LONGEARS_EAR_BEHIND_LAG_MS = 900; // 0.9 s, exactly as designed
export function longearsEarLagMs(ear) { return ear === "behind" ? LONGEARS_EAR_BEHIND_LAG_MS : LONGEARS_EAR_FOX_LAG_MS; }
export function longearsEarTarget(ear) { return ear === "behind" ? "behind" : "fox"; } // the target discipline: one ear on the fox, one behind him
export const LONGEARS_BEHIND_CELLS = 3; // the behind ear's mark: 3 cells behind the fox, on his facing line
export function longearsBehindPoint(fox, fwd, dist) {
  return { x: fox.x - fwd.x * dist, z: fox.z - fwd.z * dist };
}
export function longearsLaggedYaw(samples, nowMs, lagMs) {
  if (!samples || !samples.length) return null;
  const t = (nowMs || 0) - (lagMs || 0);
  let yaw = samples[0].yaw;
  for (const sm of samples) { if (sm.t <= t) yaw = sm.yaw; else break; }
  return yaw;
}
// --- Face/eyes: the white 1928 face, eyes as two vertical ovals.
// The eyes close TOP-DOWN on the left, BOTTOM-UP on the right —
// the directions are named constants the mesh's lids are built
// from and the sync wears. The close itself is one slow blink on
// its own cycle (both eyes close together in time; only the
// DIRECTION differs — the asymmetry is the wrongness).
export const LONGEARS_FACE_D = 0.62; // the white face's diameter, local units
export const LONGEARS_LEFT_EYE_CLOSE_DIR = "top-down"; // the left eye closes top-down
export const LONGEARS_RIGHT_EYE_CLOSE_DIR = "bottom-up"; // the right eye closes bottom-up
export const LONGEARS_BLINK_CYCLE_MS = 4700; // one slow blink cycle
export const LONGEARS_BLINK_CLOSE_MS = 280; // the close's own window inside the cycle
export function longearsEyeClose(tMs) {
  const ph = (((tMs || 0) % LONGEARS_BLINK_CYCLE_MS) + LONGEARS_BLINK_CYCLE_MS) % LONGEARS_BLINK_CYCLE_MS;
  const f = ph < LONGEARS_BLINK_CLOSE_MS ? Math.sin(ph / LONGEARS_BLINK_CLOSE_MS * Math.PI) : 0;
  return { left: f, right: f, leftDir: LONGEARS_LEFT_EYE_CLOSE_DIR, rightDir: LONGEARS_RIGHT_EYE_CLOSE_DIR };
}
// The face is lit as if by a source that is not in the realm: its
// materials stand outside the glimpse fade's list (the view builds
// them directly), and this helper is the presentation split — any
// body presence at all carries a fully lit face.
export function longearsFaceOpacity(bodyOpacity) { return bodyOpacity > 0 ? 1 : 0; }
// --- Motion: BINARY — accel 0 or ceiling, nothing between. The
// body is pillar-still for minutes; only the ears and eyes move.
// When he finally moves, the whole body translates at ceiling for
// exactly one stride, then stillness again. Composition inside
// the shipped accel model (F-GAME-51): the gate in _monsterMove
// requantizes the rate and the desired velocity on the pillar's
// NON-HUNT gaits only, downstream of monsterAccelFor (which still
// reads the shipped default 1.0 for this kind — no MONSTER_ACCEL
// entry is added) and upstream of the desired-velocity ceiling
// clamp's own discipline (the stride desired IS the active
// ceiling, so no ceiling can be exceeded) and the constraint
// pass, which still decides every cell the body enters. The hunt
// — the fight's own movement, the lunge and the post — spools
// exactly as shipped: fight timing pins are unaltered.
export const LONGEARS_REST_TICKS = 6; // the stillness between strides, in world ticks
export function longearsBinaryAccel(striding) { return striding ? MONSTER_SPEED_CEILING : 0; } // 0 or the ceiling rate — nothing between
export function longearsStrideVelocity(dx, dy) {
  const mag = Math.hypot(dx, dy);
  if (!(mag > 1e-12)) return { x: 0, y: 0 };
  return { x: dx / mag * MONSTER_SPEED_CEILING, y: dy / mag * MONSTER_SPEED_CEILING }; // at ceiling, in the asked direction
}
// --- Sound: nothing at range. Inside 6 cells, a very quiet
// ticking — TWO ticks, never three, at the ears' lag interval:
// the tick offsets ARE the two ear lags.
export const LONGEARS_TICK_RANGE_CELLS = 6; // inside 6 cells, and only inside
export const LONGEARS_TICK_COUNT = 2; // two ticks, never three
export const LONGEARS_TICK_HZ = 2100; // a small dry tick
export const LONGEARS_TICK_GAIN = 0.05; // very quiet
export const LONGEARS_TICK_CYCLE_MS = 3600; // the ticking's own slow cycle
export function longearsTickOffsetsMs() { return [LONGEARS_EAR_FOX_LAG_MS, LONGEARS_EAR_BEHIND_LAG_MS]; } // exactly two offsets: the ears' lag interval
export function longearsTickAudible(distCells) {
  return distCells !== null && distCells !== undefined && isFinite(distCells) && distCells <= LONGEARS_TICK_RANGE_CELLS;
}
// --- The ears' build measure: two black columns at pillar height.
export const LONGEARS_EAR_H = 1.15; // each ear column's height above the head, local units


// THE PRINCE (F-GAME-90 slice 5, EE 1760 design): the mesa redesigned
// per MONSTER-REDESIGN-UNCANNY §3.5 — Salten's Prince of the Forest:
// a great stag on the Mesa's high flat ground who does not flee.
// The kind id stays "mesa" — hp 2, FIGHT_STAGE_TICKS [8, 18], stage
// names [Sanded, Stepped, Tabled], MONSTER_ACTIONS [guard, lunge,
// spit], FIGHT_ACTION_BASE_TICKS 6, spit range 9, mesaRises 1-in-4
// in Logos only placed before the bracehold branch, hunter only,
// solitary, carriable, cap-counted, scar-only drops, visibility
// phase 0 only, and NO MONSTER_ACCEL entry are all untouched; this
// is body, head, shadow, motion discipline and voice only.
// Teaching addition (§3.5): some things are not hunting you. They
// are watching you, which is different, and worse.
// --- Antlers: one point too many on the LEFT — an odd count,
// visibly, if the player looks. The counts are named so the mesh
// builds exactly them and the suite can pin them exactly.
export const PRINCE_ANTLER_POINTS_LEFT = 7; // odd, exactly as designed
export const PRINCE_ANTLER_POINTS_RIGHT = 6; // exactly one fewer than the left
export function princeAntlerPoints(side) { return side === "left" ? PRINCE_ANTLER_POINTS_LEFT : PRINCE_ANTLER_POINTS_RIGHT; }
// --- Head: turns to face the fox at a CONSTANT 12 degrees per
// second regardless of distance — a turret's rate, not a neck's.
// princeHeadYaw steps the current yaw toward the target by at most
// the rate times dt, along the shortest arc, never overshooting.
export const PRINCE_HEAD_TURN_DEG_PER_S = 12; // 12 degrees per second, exactly as designed
export function princeHeadTurnRadPerS() { return PRINCE_HEAD_TURN_DEG_PER_S * Math.PI / 180; }
export function princeHeadYaw(currentYaw, targetYaw, dtS) {
  const cur = currentYaw || 0, tgt = targetYaw || 0;
  let diff = tgt - cur;
  while (diff > Math.PI) diff -= Math.PI * 2;
  while (diff < -Math.PI) diff += Math.PI * 2;
  const step = princeHeadTurnRadPerS() * Math.max(0, dtS || 0);
  if (Math.abs(diff) <= step) return tgt;
  return cur + Math.sign(diff) * step;
}
// --- Eyes: deer eyes with the shine DOUBLED — two specular points
// per eye, so the eyes read lit from a place the player is not.
export const PRINCE_SPECULAR_PER_EYE = 2; // two specular points per eye, exactly as designed
export function princeSpecularCount(eyes) { return (eyes || 2) * PRINCE_SPECULAR_PER_EYE; }
// --- Shadow: cast as if the sun were 10 degrees from where the
// realm's sun is. princeShadowAzimuthDeg offsets the realm sun's
// own azimuth (sunDirFor) by the named offset, wrapped to 0..360.
export const PRINCE_SHADOW_SUN_OFFSET_DEG = 10; // 10 degrees off the realm sun, exactly as designed
export function princeShadowAzimuthDeg(realmId) {
  return (sunDirFor(realmId).azimuthDeg + PRINCE_SHADOW_SUN_OFFSET_DEG) % 360;
}
// --- Repositioning: he does not approach; he REPOSITIONS. When
// the fox crosses a distance ring, the stag is simply at the new
// vantage on the player's next look — movement happens in the
// fox's blind intervals (the behind-the-fox discipline from
// F-GAME-44, used here as a feature). Composition, stated
// explicitly: this discipline is a DECISION, never a displacement.
// No helper here writes a position. A caller may move the body
// only to a candidate this decision admits, and that movement
// still integrates through _monsterMove's shipped constraint pass
// (_monsterEnterable: the F-GAME-44 bubble plus _monsterPassable),
// exactly like every other motion — so a reposition can never
// displace the body through walls or occupied ground. The shipped
// hunter movement stands untouched: the hunt path (the fight's own
// stalk, post and lunge, opts.hunt) is never repositioned, gated or
// re-timed by this layer, and MONSTER_ACCEL gains no mesa entry
// (monsterAccelFor still reads the shipped default 1.0), so the
// F-GAME-33/51/96/97 fight, pursuit, recoil and stance pins — which
// measure the shipped hunt spool on this kind — are unaltered.
export const PRINCE_RING_WIDTH_CELLS = 4; // the distance rings are 4 cells wide
export function princeRingIndex(distCells) {
  if (distCells === null || distCells === undefined || !isFinite(distCells) || distCells < 0) return -1;
  return Math.floor(distCells / PRINCE_RING_WIDTH_CELLS);
}
export function princeRingCrossed(prevDistCells, nextDistCells) {
  const a = princeRingIndex(prevDistCells), b = princeRingIndex(nextDistCells);
  return a >= 0 && b >= 0 && a !== b;
}
// The fox can watch a candidate only when it stands in his front
// half-plane (within 90 degrees of his heading). Behind that line
// is a blind interval: the fox cannot watch it happen there.
export const PRINCE_WATCH_HALF_ANGLE_DEG = 90; // the front half-plane the fox can watch
export function princeFoxCanWatch(fox, foxHeadingRad, cand) {
  if (!fox || !cand) return true; // unknown geometry reads as watchable: no reposition on doubt
  const dx = cand.x - fox.x, dy = cand.y - fox.y;
  if (Math.hypot(dx, dy) < 1e-9) return true; // the fox's own ground is always watchable
  let diff = Math.atan2(dy, dx) - (foxHeadingRad || 0);
  while (diff > Math.PI) diff -= Math.PI * 2;
  while (diff < -Math.PI) diff += Math.PI * 2;
  return Math.abs(diff) <= PRINCE_WATCH_HALF_ANGLE_DEG * Math.PI / 180 + 1e-9;
}
export function princeRepositionAllowed(args) {
  const a = args || {};
  if (!princeRingCrossed(a.prevDistCells, a.nextDistCells)) return false; // only on a ring crossing
  if (princeFoxCanWatch(a.fox, a.foxHeadingRad, a.candidate)) return false; // only inside a blind interval
  if (!a.candidate) return false;
  if (a.fox && a.candidate.x === a.fox.x && a.candidate.y === a.fox.y) return false; // never onto the fox
  if (typeof a.passable === "function" && !a.passable(a.candidate.x, a.candidate.y)) return false; // never through walls / refused ground (F-GAME-44 pass)
  if (Array.isArray(a.occupied) && a.occupied.some((o) => o && o.x === a.candidate.x && o.y === a.candidate.y)) return false; // never onto occupied ground
  return true;
}
// --- Sound: a single branch-snap, ONCE, from the wrong direction —
// the audio pan disagrees with his position by ~40 degrees. The
// once-only flag lives on the monster (m._princeSnapFired); this
// helper is its only reader in world terms.
export const PRINCE_BRANCH_SNAP_PAN_OFFSET_DEG = 40; // ~40 degrees off his true position, exactly as designed
export const PRINCE_BRANCH_SNAP_HZ = 1800; // a dry snap
export const PRINCE_BRANCH_SNAP_GAIN = 0.14;
export function princeBranchSnapPanDeg(trueBearingDeg) { return (trueBearingDeg || 0) + PRINCE_BRANCH_SNAP_PAN_OFFSET_DEG; }
export function princeBranchSnapShouldFire(m) { return !!m && !m._princeSnapFired; }
export function princeMarkBranchSnapFired(m) { if (m) m._princeSnapFired = true; return !!m; }
// --- Ears: ear flicks that arrive a HALF-SECOND after the sound
// that caused them.
export const PRINCE_EAR_FLICK_DELAY_MS = 500; // 0.5 s after the causing sound, exactly as designed
export function princeEarFlickAt(soundAtMs) { return (soundAtMs || 0) + PRINCE_EAR_FLICK_DELAY_MS; }
export function princeEarFlickDue(soundAtMs, nowMs) {
  if (soundAtMs === null || soundAtMs === undefined) return false;
  return (nowMs || 0) >= princeEarFlickAt(soundAtMs);
}
// --- Breath: visible in COLD realms only, timed to a resting
// deer's rate — 20% slower than it should be (0.8x resting). The
// cold list names the realms whose air shows breath; Logos Prime,
// his native ground, is not among them — his breath shows only
// when he is carried abroad into the cold.
export const PRINCE_BREATH_RATE_FACTOR = 0.8; // 0.8x resting, exactly as designed
export const PRINCE_RESTING_BREATH_MS = 3000; // a resting deer's breath period
export const PRINCE_COLD_REALMS = ["ashfall", "ni-knight", "halycon", "trust"]; // the cold realms
export function princeBreathPeriodMs() { return PRINCE_RESTING_BREATH_MS / PRINCE_BREATH_RATE_FACTOR; }
export function princeBreathVisible(realmId) { return PRINCE_COLD_REALMS.includes(realmId); }
export function princeBreathScale(realmId, tMs) {
  if (!princeBreathVisible(realmId)) return 1; // no visible breath outside the cold realms
  return 1 + 0.04 * Math.sin((tMs || 0) * Math.PI * 2 / princeBreathPeriodMs());
}

// THE BOUNCER (F-GAME-90 §4 item 4, EE 1782 design): a NEW KIND —
// §3.6's subspace figure maps to no shipped kind (the five redesign
// slices took flicker/surface/guardian/pillar/mesa, and no other
// kind bounces), so he is authored whole in the new-kind idiom:
// kind id "bouncer", hp 2, FIGHT_STAGE_TICKS [6, 18], stage names
// [Crouched, Sprung, Loose], MONSTER_ACTIONS [lunge, spit, guard],
// FIGHT_ACTION_BASE_TICKS 5, hunter, solitary, carriable,
// cap-counted, visibility default (phase 0 only), NO MONSTER_ACCEL
// entry (default 1.0), scar-only on death. Native to Nova Prime:
// bouncerRises 1-in-4, placed in the rise chain AFTER flickerRises.
// His wrongness is motion, stripes and sound alone (§3.6 pins no
// face measure and none is invented): he hangs at the apex 350 ms
// too long, lands without compression, bounces on a prime count of
// frames, his stripe spacing drifts 2% per bounce, and the spring
// of him sounds BEFORE the landing it belongs to. Monsters have no
// native Y, so the bounce is a MESH-ONLY arc (the wisp-bob /
// cuteMotion-hop / F-GAME-95 precedents): the helpers below are
// pure reads of a bounce clock — no movement, velocity, accel,
// position or fight code reads them, ever; no new physics.
export const BOUNCER_APEX_HANG_MS = 350; // +0.35 s at the top of every bounce, exactly as designed
export const BOUNCER_BOUNCE_FRAMES = 47; // a prime count of frames per full bounce cycle, exactly as designed
export const BOUNCER_FRAME_MS = 1000 / 60; // the realm's frame quantum the cycle count is counted in
export const BOUNCER_STRIPE_COUNT = 9; // the stripe count — constant; it is the SPACING that drifts (below)
export const BOUNCER_STRIPE_BASE_SPACING = 0.11; // local units between stripe centres at bounce zero
export const BOUNCER_STRIPE_DRIFT = 1.02; // spacing x1.02 per bounce, accumulating over the encounter, exactly as designed
export const BOUNCER_SPRING_LEAD_MS = 180; // the spring sounds 180 ms BEFORE the landing it belongs to, exactly as designed
export const BOUNCER_SPRING_HZ = 560; // a dry spring twang
export const BOUNCER_SPRING_GAIN = 0.09;
export const BOUNCER_BOUNCE_HEIGHT = 0.85; // the mesh arc's height, local units — view only
export const BOUNCER_LANDING_COMPRESSION = 0; // he lands without compression: no squash, no settle, ever
export function bouncerCycleMs() { return BOUNCER_BOUNCE_FRAMES * BOUNCER_FRAME_MS; }
export function bouncerCycleIndexAt(elapsedMs) { return Math.floor(Math.max(0, elapsedMs || 0) / bouncerCycleMs()); }
export function bouncerPhaseMsAt(elapsedMs) { const c = bouncerCycleMs(); return ((Math.max(0, elapsedMs || 0) % c) + c) % c; }
// The arc: rise, HANG at the apex for BOUNCER_APEX_HANG_MS, fall.
// Rise and fall split what the hang leaves, evenly.
export function bouncerArcAt(elapsedMs) {
  const cycle = bouncerCycleMs();
  const phase = bouncerPhaseMsAt(elapsedMs);
  const hang = BOUNCER_APEX_HANG_MS;
  const leg = Math.max(1, (cycle - hang) / 2);
  const hanging = phase >= leg && phase < leg + hang;
  let h;
  if (phase < leg) h = phase / leg;
  else if (hanging) h = 1;
  else h = Math.max(0, 1 - (phase - leg - hang) / leg);
  return { cycle: bouncerCycleIndexAt(elapsedMs), phaseMs: phase, height: h, hanging, apex: h >= 1 };
}
export function bouncerMeshYOffsetAt(elapsedMs) { return bouncerArcAt(elapsedMs).height * BOUNCER_BOUNCE_HEIGHT; }
export function bouncerCompressionAt(elapsedMs) { return BOUNCER_LANDING_COMPRESSION; } // always 0: the spring never shortens
export function bouncerStripeCount() { return BOUNCER_STRIPE_COUNT; }
export function bouncerStripeSpacingAt(bounceCount) {
  const n = Math.max(0, Math.floor(bounceCount || 0));
  return BOUNCER_STRIPE_BASE_SPACING * Math.pow(BOUNCER_STRIPE_DRIFT, n);
}
export function bouncerStripeOffsetAt(index, bounceCount) {
  const i = Math.max(0, Math.min(BOUNCER_STRIPE_COUNT - 1, Math.floor(index || 0)));
  return (i - (BOUNCER_STRIPE_COUNT - 1) / 2) * bouncerStripeSpacingAt(bounceCount);
}
// Landings fall on cycle boundaries; the spring belongs to the
// NEXT landing and sounds BOUNCER_SPRING_LEAD_MS before it.
export function bouncerNextLandingMs(elapsedMs) { return (bouncerCycleIndexAt(elapsedMs) + 1) * bouncerCycleMs(); }
export function bouncerSpringAtMs(elapsedMs) { return bouncerNextLandingMs(elapsedMs) - BOUNCER_SPRING_LEAD_MS; }
export function bouncerSpringDue(elapsedMs, lastCycle) {
  const c = bouncerCycleIndexAt(elapsedMs);
  return c !== (lastCycle === undefined ? -1 : lastCycle) && (elapsedMs || 0) >= bouncerSpringAtMs(elapsedMs) ? c : -1;
}

// THE SMALL ONE (F-GAME-90 §4 item 4, EE 1795-1796 design): a NEW
// KIND — §3.6's second subspace figure maps to no shipped kind (no
// kind is very small, the two fast kinds are taken or pinned, and
// his non-threat teaching contradicts the hunter/stalker roles),
// so he is authored whole in the new-kind idiom: kind id
// "smallone", hp 2, FIGHT_STAGE_TICKS [5, 15], stage names
// [Huddled, Startled, Scattered], MONSTER_ACTIONS [lunge, spit,
// guard], FIGHT_ACTION_BASE_TICKS 5, MONSTER_ACCEL 2.0, role =
// the kind-name FALLBACK (no role-chain entry: he never hunts,
// stalks, or aggros on sight — he enters a fight only when
// struck, by strikeMonster's universal aggro, and then answers
// with his repertoire), carriable, cap-counted, visibility
// default (phase 0 only), scar-only on death — with one
// distinction no kind has: killed at home, his scar line names
// him ("the Small One was struck out of the world; the book
// remembers"); every other kind's generic line stands. Native to
// Nova Prime: smallOneRises 1-in-4, placed in the rise chain
// AFTER bouncerRises — effective (4/5)x(3/4)x(1/4) = 3/20.
// His wrongness is kindness (§3.6): he FLINCHES from the fox — a
// full-body startle 120 ms before the fox's own action lands, as
// if he heard it first. The -120 ms is a fiction of perception,
// not of the clock (the EE 1795-1796 route (a) pin): the fox's
// strike lands synchronously, so the startle is keyed to the
// swing's start (the view writes a per-kind timestamp at the
// showSwing() moment) and posed mesh-only by syncSmallOne across
// SMALLONE_FLINCH_LEAD_MS while the swing arc travels — damage
// still applies synchronously, exactly as shipped for every
// kind, and no movement, velocity, accel, position or fight code
// reads the pose, ever; no strike is gated, bonused or refused
// by it. His ears are +25% (§3.6 pins the number) and never move
// — no flick, no lag is imported (the Prince's ear-flick and
// Long-Ears' lags stay theirs); the flinch is his only motion.
// §3.6 pins no face measure and none is invented. No new physics.
export const SMALLONE_FLINCH_LEAD_MS = 120; // the startle's window: he flinches 120 ms before the fox's action lands, exactly as designed
export const SMALLONE_EAR_SCALE = 1.25; // his ears at +25% over the mesh's base ear size, exactly as designed
export const SMALLONE_BODY_SCALE = 0.6; // "very small": the mesh group's scale — below the cast's smallest shipped group scale, the undercut's 0.95
export const SMALLONE_VOICE_HZ = 880; // the voice-shaped noise: a first formant-like blip, rising as if a word were starting...
export const SMALLONE_VOICE_HZ2 = 1170; // ...and a second that stops before it resolves into one
export const SMALLONE_VOICE_GAIN = 0.1;
export const SMALLONE_VOICE_MS = 90; // the whole phrase is shorter than the flinch window — it never finishes becoming a word
export function smallOneEarScale() { return SMALLONE_EAR_SCALE; }
export function smallOneBodyScale() { return SMALLONE_BODY_SCALE; }
// The startle's shape across the swing window: nothing before the
// swing, a full-body crouch-lean peaking mid-window, gone at the
// window's end (the perceived landing). Pure — the view poses it.
// THE SCATTER (EE 2012, F-GAME-126; EE 1840 ruling, EE 2011 design
// SS2(b)): the Small One's dodge — ONE roll per swing, partitioned
// 30/30/40. [0, 0.30) he scatters and the swing deals 0; [0.30, 0.60)
// he scatters wrong and the swing deals its normal total + 1 HP;
// [0.60, 1.00) the swing lands plain. Per-swing, never per-hit-point;
// rolls independent across swings, no state. Pure — the view rolls.
export const SMALLONE_DODGE_THRESHOLD = 0.30; // r < this: dodge
export const SMALLONE_EXTRA_THRESHOLD = 0.60; // r < this (and >= dodge): extra; else normal
export function smallOneDodgeOutcome(r) {
  if (r < SMALLONE_DODGE_THRESHOLD) return "dodge";
  if (r < SMALLONE_EXTRA_THRESHOLD) return "extra";
  return "normal";
}

export function smallOneFlinchPoseAt(elapsedMs) {
  const e = elapsedMs || 0;
  if (e < 0 || e >= SMALLONE_FLINCH_LEAD_MS) return { active: false, k: 0 };
  return { active: true, k: Math.sin((e / SMALLONE_FLINCH_LEAD_MS) * Math.PI) };
}

// CX5-2 (EE 2404, DERIVED D5): the startle window, named. A strike
// whose time falls inside the Small One's startle pose — the
// SMALLONE_FLINCH_LEAD_MS after a previous swing's flinch start —
// finds him already startled: he cannot scatter from it (the view's
// seam reads this; thresholds and the out-of-window Scatter stand
// exactly as shipped at EE 2012). Pure — a read of the pose's own
// window, nothing else.
export function smallOneStartleWindowAt(flinchStartMs, strikeMs) {
  if (flinchStartMs === undefined || flinchStartMs === null) return false;
  return smallOneFlinchPoseAt((strikeMs || 0) - flinchStartMs).active;
}

// THE BRACEHOLD: its own pace — slow by nature, like the husk's,
// but through its own accumulator (the husk's ledger is the husk's;
// the snare's is the snare's, and this thing hears the flute, so a
// snare splits its already-split steps again in the hunt). Over
// any window it takes exactly half the steps a glimmer takes.
export function braceholdSteps(m, steps) {
  const [whole, acc] = snareStepSplit(m._braceAcc, steps);
  m._braceAcc = acc;
  return whole;
}

// THE BRACEHOLD: whether a Ni-Knight or Logos Prime scroll rises a
// bracehold instead of a surface thing — one in four, hashed on the
// scroll's own identity, exactly the huskRises idiom.
export function braceholdRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bracehold|${sx},${sy}`) % 4 === 0;
}

// THE UNDERCUT: whether a Delta Wood scroll rises an undercut
// instead of a surface thing — one in four, hashed on the scroll's
// own identity, exactly the huskRises idiom.
export function undercutRises(seed, sx, sy) {
  return kernels.hash(`${seed}|undercut|${sx},${sy}`) % 4 === 0;
}

// THE STRATUM: whether a Trust Fall scroll rises a stratum instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function stratumRises(seed, sx, sy) {
  return kernels.hash(`${seed}|stratum|${sx},${sy}`) % 4 === 0;
}

// THE THICKET: whether an Elven Path scroll rises a thicket instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function thicketRises(seed, sx, sy) {
  return kernels.hash(`${seed}|thicket|${sx},${sy}`) % 4 === 0;
}

// THE WITHE: whether a Best Willow scroll rises a withe instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function witheRises(seed, sx, sy) {
  return kernels.hash(`${seed}|withe|${sx},${sy}`) % 4 === 0;
}

// THE BLOOM: whether an Orchid Flow scroll rises a bloom instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function bloomRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bloom|${sx},${sy}`) % 4 === 0;
}

// THE REACH: whether a Plain View scroll rises a reach instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function reachRises(seed, sx, sy) {
  return kernels.hash(`${seed}|reach|${sx},${sy}`) % 4 === 0;
}

// THE PALE: whether a Halycon Vector scroll rises a pale instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function paleRises(seed, sx, sy) {
  return kernels.hash(`${seed}|pale|${sx},${sy}`) % 4 === 0;
}

// THE PILLAR: whether a Ni-Knight scroll rises a pillar instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function pillarRises(seed, sx, sy) {
  return kernels.hash(`${seed}|pillar|${sx},${sy}`) % 4 === 0;
}

// THE MESA: whether a Logos Prime scroll rises a mesa instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function mesaRises(seed, sx, sy) {
  return kernels.hash(`${seed}|mesa|${sx},${sy}`) % 4 === 0;
}

// THE MOSS: whether an Elven Path scroll rises a moss instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function mossRises(seed, sx, sy) {
  return kernels.hash(`${seed}|moss|${sx},${sy}`) % 4 === 0;
}

// THE BOUNCER: whether a Nova Prime scroll rises a bouncer instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom (his own salt: |bouncer|).
export function bouncerRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bouncer|${sx},${sy}`) % 4 === 0;
}

// THE SMALL ONE: whether a Nova Prime scroll rises a small one
// instead of a surface thing — one in four, hashed on the scroll's
// own identity, exactly the huskRises idiom (his own salt:
// |smallone|).
export function smallOneRises(seed, sx, sy) {
  return kernels.hash(`${seed}|smallone|${sx},${sy}`) % 4 === 0;
}

export const BRUSHES = [
  { id: "one", label: "single block", dims: [1, 1, 1] },
  { id: "flat", label: "2 by 2 by 3", dims: [2, 2, 3] },
  { id: "wide", label: "3 by 3 by 2", dims: [3, 3, 2] },
  { id: "grand", label: "4 by 4 by 2", dims: [4, 4, 2] },
];
export function brushBlocks(brush, x, y, z, dir) {
  const [w, h, d] = brush.dims;
  // The face axis: the aim's dominant component. The face normal
  // points back toward the player; depth runs the other way.
  const ax = Math.abs(dir.x), ay = Math.abs(dir.y), az = Math.abs(dir.z);
  const axis = ax >= ay && ax >= az ? 0 : ay >= az ? 1 : 2;
  const into = [0, 0, 0];
  into[axis] = (axis === 0 ? dir.x : axis === 1 ? dir.y : dir.z) > 0 ? 1 : -1;
  const tangents = [0, 1, 2].filter((a) => a !== axis);
  // Centered offsets: odd sizes straddle the target evenly; even
  // sizes lean one step toward the positive tangent.
  const off = (n) => {
    const s = -Math.floor((n - 1) / 2);
    return Array.from({ length: n }, (_, i) => s + i);
  };
  const wo = off(w), ho = off(h);
  const cells = [];
  const base = [x, y, z];
  for (let depth = 0; depth < d; depth++) {
    for (const a of wo) {
      for (const b of ho) {
        const p = [...base];
        p[axis] += into[axis] * depth;
        p[tangents[0]] += a;
        p[tangents[1]] += b;
        cells.push(p);
      }
    }
  }
  return cells;
}

// ---------- chords: the instrument is the teleport -------------------------

// Given the player's realm, the realm-scroll they stand in, and a
// played chord (3 distinct note numbers, any order), where does the
// tune take them? Pure and deterministic.
//   -> {type:'realm', realmId}          the bridge tune, realm-crossing
//   -> {type:'pocket', realmId, sx, sy} a page of the same realm
//   -> {type:'stay'}                    the tune of the page you are on
export function chordTarget(sub, realmId, sx, sy, chord, currentChord) {
  const sorted = [...chord].sort((a, b) => a - b);
  const isBridge =
    sorted.length === BRIDGE_CHORD.length &&
    sorted.every((n, i) => n === BRIDGE_CHORD[i]);
  if (isBridge) {
    if (realmId === "nova") return { type: "realm", realmId: "ashfall" };
    if (realmId === "ashfall") return { type: "realm", realmId: "nova" };
  }
  const h = kernels.hash(`${realmId}|chord|${sorted.join(",")}`);
  let dx = (h % 5) - 2;
  let dy = ((h >> 3) % 5) - 2;
  if (dx === 0 && dy === 0) dx = 1;
  // Portal codes (EE 1339; routing F-GAME-52): the pre-check
  // stands ahead of BOTH the stay replay and the hash pocket-hop,
  // so a code routes to its destination even from the pocket it
  // last opened. Every portal kind now returns the workshop-shaped
  // target (the EE ~1395 shape, generalized): the DESTINATION
  // realm named, at its home scroll (0,0) — no hash offset for any
  // portal code (the dx/dy offset above still serves generic
  // pockets, below). blade-guide names the Blade Guide realm;
  // call and weave name the Jenny Codex realm (one scroll, one
  // coordinate, one destination — two tunes to the same ground);
  // round names the fox's CURRENT realm as its destination (the
  // loop, stated in the target, not implied by a scroll offset);
  // workshop names the Workshop realm, unchanged. game3's
  // portalDestInfo resolves each to its destination realm's
  // Arrival, and doCross runs it as a realm crossing through the
  // standing rift — both ends planted, not a one-way trip. From
  // inside a destination realm the same target names its own
  // Arrival, so a tune can never strand the fox.
  const portal = portalCodeFor(sorted);
  if (portal) {
    if (portal.kind === "workshop") {
      return { type: "portal", code: portal.code, kind: portal.kind,
        realmId: "workshop", sx: 0, sy: 0, chord: sorted };
    }
    if (portal.kind === "blade-guide") {
      return { type: "portal", code: portal.code, kind: portal.kind,
        realmId: "blade-guide", sx: 0, sy: 0, chord: sorted };
    }
    if (portal.kind === "call" || portal.kind === "weave") {
      return { type: "portal", code: portal.code, kind: portal.kind,
        realmId: "jenny-codex", sx: 0, sy: 0, chord: sorted };
    }
    // round: the origin realm named as the destination.
    return { type: "portal", code: portal.code, kind: portal.kind,
      realmId, sx: 0, sy: 0, chord: sorted };
  }
  if (currentChord &&
      sorted.length === currentChord.length &&
      sorted.every((n, i) => n === currentChord[i])) {
    return { type: "stay" };
  }
  return { type: "pocket", realmId, sx: sx + dx, sy: sy + dy, chord: sorted };
}

// ---------- realmgen: the world's character, recorded (P-5) -----------------
// Feature 5's record: each realm's generation parameters (REALM_GEN
// above) stated on the shared chart, on the realmgen scroll
// (1.1.1/1.1.10/1.1.1, allocated by the scroll registry). The grammar
// mirrors the geometry scroll's discipline: one append-only line
// per realm, a defensive parse, last line per realm wins on resolve.
//
// Generation NEVER reads this scroll. A realm's shape derives from
// its identity (realmGenParams) — that derivation is why every
// client generates the same realm, downloaded or hosted, online or
// off. The scroll is the world's public statement of its own
// character: any client can read it back and check it against the
// derived record (realmGenAgrees), and the game's reconcile queues
// the derived line for any realm whose standing line is missing or
// disagrees — the record heals itself at boot, in identical bytes
// from every fox. A forged line can dirty the record's agreement;
// it can never move a hill.

const GEN_MODES = new Set(["roll", "ridge", "terrace", "channel"]);
const GEN_CANOPY_FORMS = new Set(["oak", "willow", "pillar", "none"]);
// The canonical parameter string a realmgen line carries — the
// record's comparable form (density in thousandths, the meadow
// thresholds in hundredths, so the line is all integers and names).
export function realmGenKey(p) {
  return [p.mode, p.base, p.amp, p.amp2,
    Math.round((p.density || 0) * 1000),
    Math.round((p.lushT || 0) * 100),
    Math.round((p.dryT || 0) * 100),
    p.strataPeriod || 0, p.canopy].join("|");
}
export function realmGenLine(realmId, crafter, ts) {
  return `rgen|${realmId}|${realmGenKey(realmGenParams(realmId))}|${crafter}|${ts}`;
}
export function parseRealmGenScroll(text) {
  const out = [];
  for (const raw of String(text || "").split("\n")) {
    const line = raw.trim();
    if (!line.startsWith("rgen|")) continue;
    const f = line.split("|");
    if (f.length !== 13) continue;
    const realmId = f[1], mode = f[2], canopy = f[10];
    const crafter = f[11];
    if (!realmById(realmId) || !GEN_MODES.has(mode) ||
        !GEN_CANOPY_FORMS.has(canopy) || !crafter) continue;
    const nums = [f[3], f[4], f[5], f[6], f[7], f[8], f[9], f[12]].map(Number);
    if (nums.some((n) => !Number.isFinite(n))) continue;
    out.push({
      realmId,
      key: [mode, nums[0], nums[1], nums[2], nums[3], nums[4], nums[5], nums[6], canopy].join("|"),
      crafter, ts: nums[7],
    });
  }
  return out;
}
export function resolveRealmGen(records) {
  const byRealm = new Map();
  for (const r of records || []) byRealm.set(r.realmId, r);
  return byRealm;
}
// Does the record, as resolved, state every realm's character
// exactly as derived? The verification the probe runs in public.
export function realmGenAgrees(records) {
  const resolved = resolveRealmGen(records);
  for (const r of REALMS) {
    const line = resolved.get(r.id);
    if (!line || line.key !== realmGenKey(realmGenParams(r.id))) return false;
  }
  return true;
}

// A realm's fingerprint: over its home scroll, the hash of the
// height stream and of the surface stream, with the surface mix —
// a pure function of the realm's identity, computed against a
// fresh Subspace. Two clients that agree on a fingerprint generate
// the same realm; the suite pins the fingerprints so a realm's
// character can never drift silently. (The surface stream reads
// baseBlockAt raw — the dungeon's CARVE sentinel included, exactly
// as generated; genChunk renders it as air.)
function fnv1a(str) {
  let h = 0x811c9dc5;
  for (let i = 0; i < str.length; i++) {
    h ^= str.charCodeAt(i);
    h = Math.imul(h, 0x01000193) >>> 0;
  }
  return h.toString(16).padStart(8, "0");
}
export function realmFingerprint(realmId) {
  const sub = new Subspace();
  let hs = "", ss = "";
  const mix = {};
  for (let z = 0; z < SCROLL; z++) {
    for (let x = 0; x < SCROLL; x++) {
      const h = heightAt(realmId, x, z);
      hs += h + ",";
      const b = baseBlockAt(sub, realmId, x, h, z, h);
      ss += b + ",";
      mix[b] = (mix[b] || 0) + 1;
    }
  }
  return { heights: fnv1a(hs), surface: fnv1a(ss), mix };
}

// The playability proof, per realm (P-5): the arrival stands on
// solid ground with air to breathe; an on-foot walk (climb at most
// 1, fall at most 4, over the heightfield) reaches the realm's
// anchor — Ashfall's swift charm, open country at Chebyshev
// distance 56 for the rest. Nova's anchor is stated as the terrain
// itself dictates (measured, EE 1099: the least step up across the
// barrow's ring is 6 — there is NO walk-up route onto the hill):
// the walk reaches the barrow's apron, the ring's cliff face is
// shapeable material the whole way round (the ascent is made by
// shaping, as the game teaches), and a 3D air route runs from the
// shaft mouth down the shaft and through the hall to the Deep
// Stone's neighbour cell. Pure, against a fresh Subspace: this is
// a claim about the GENERATED world, the same one every client
// builds.
export function realmRouteCheck(realmId) {
  const a = ARRIVAL[realmId] || ARRIVAL.nova;
  const sub = new Subspace();
  const hA = heightAt(realmId, a.x, a.z);
  const stand = isSolid(baseBlockAt(sub, realmId, a.x, hA, a.z, hA)) &&
    baseBlockAt(sub, realmId, a.x, hA + 1, a.z) === BLOCK.AIR &&
    baseBlockAt(sub, realmId, a.x, hA + 2, a.z) === BLOCK.AIR;
  const target = realmId === "ashfall"
    ? { x: ITEM_SPOTS.swift.bx, z: ITEM_SPOTS.swift.bz } : null;
  // Nova's reach test: a column of the barrow's apron — inside the
  // apron box, outside the raised rect itself.
  const inApron = (x, z) => realmId === "nova" &&
    x >= DUNGEON.x0 - 5 && x <= DUNGEON.x1 + 5 &&
    z >= DUNGEON.z0 - 5 && z <= DUNGEON.z1 + 5 &&
    !(x >= DUNGEON.x0 - 2 && x <= DUNGEON.x1 + 2 &&
      z >= DUNGEON.z0 - 2 && z <= DUNGEON.z1 + 2);
  const seen = new Set([`${a.x},${a.z}`]);
  const queue = [[a.x, a.z]];
  let reached = false;
  while (queue.length) {
    const [x, z] = queue.shift();
    if (target) {
      if (x === target.x && z === target.z) { reached = true; break; }
    } else if (realmId === "nova") {
      if (inApron(x, z)) { reached = true; break; }
    } else if (Math.max(Math.abs(x - a.x), Math.abs(z - a.z)) >= 56) {
      reached = true; break;
    }
    const h = heightAt(realmId, x, z);
    for (const [dx, dz] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const nx = x + dx, nz = z + dz, key = `${nx},${nz}`;
      if (seen.has(key)) continue;
      if (nx < a.x - 88 || nx > a.x + 88 || nz < a.z - 88 || nz > a.z + 88) continue;
      const nh = heightAt(realmId, nx, nz);
      if (nh - h > 1 || h - nh > 4) continue;
      seen.add(key);
      queue.push([nx, nz]);
    }
  }
  let hall = null;
  if (realmId === DUNGEON.realm) {
    const sx = DUNGEON.shaftX + 1, sz = DUNGEON.shaftZ + 1;
    const start = [sx, heightAt(realmId, sx, sz) + 1, sz];
    const goal = [DUNGEON.deepStone.x - 2, DUNGEON.deepStone.y, DUNGEON.deepStone.z];
    const airAt = (x, y, z) => {
      const b = baseBlockAt(sub, realmId, x, y, z);
      return b === BLOCK.AIR || b === CARVE;
    };
    const seen3 = new Set([start.join(",")]);
    const q3 = [start];
    hall = false;
    while (q3.length) {
      const [x, y, z] = q3.shift();
      if (x === goal[0] && y === goal[1] && z === goal[2]) { hall = true; break; }
      for (const [dx, dy, dz] of [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]]) {
        const nx = x + dx, ny = y + dy, nz = z + dz, key = `${nx},${ny},${nz}`;
        if (seen3.has(key)) continue;
        if (nx < 36 || nx >= 64 || ny < 0 || ny >= 30 || nz < 22 || nz >= 48) continue;
        if (!airAt(nx, ny, nz)) continue;
        seen3.add(key);
        q3.push([nx, ny, nz]);
      }
    }
  }
  // Nova's cliff face (the ascent by shaping): sampled round the
  // ring, every face cell between the apron's ground and the
  // hill's top must be a shapeable block — dirt and stone, never
  // bedrock, vault or brick.
  let face = null;
  if (realmId === "nova") {
    const SHAPEABLE = new Set([BLOCK.GRASS, BLOCK.DIRT, BLOCK.STONE,
      BLOCK.MOSS, BLOCK.SANDSTONE]);
    face = true;
    const ring = [];
    for (let x = DUNGEON.x0 - 2; x <= DUNGEON.x1 + 2; x += 4) {
      ring.push([x, DUNGEON.z0 - 2, 0, -1], [x, DUNGEON.z1 + 2, 0, 1]);
    }
    for (let z = DUNGEON.z0 - 2; z <= DUNGEON.z1 + 2; z += 4) {
      ring.push([DUNGEON.x0 - 2, z, -1, 0], [DUNGEON.x1 + 2, z, 1, 0]);
    }
    for (const [x, z, ox, oz] of ring) {
      const hIn = heightAt(realmId, x, z);
      const hOut = heightAt(realmId, x + ox, z + oz);
      for (let y = hOut + 1; y <= hIn && face; y++) {
        if (!SHAPEABLE.has(baseBlockAt(sub, realmId, x, y, z, hIn))) face = false;
      }
    }
  }
  return { stand, reached, hall, face, ok: stand && reached && hall !== false && face !== false };
}

// ---------- generation: subspace state -> voxel chunks ----------------------

// Block at a world position from the BASE generation only (terrain +
// dungeon + vault), without Life features or overrides. Used by the
// generator itself and by view-layer collision fallback. Callers
// generating whole columns pass the column height `h` in — heightAt
// is the expensive call and must run once per column, not per block.
export function baseBlockAt(sub, realmId, x, y, z, h = heightAt(realmId, x, z)) {
  if (y < 0 || y >= WORLD_H) return BLOCK.AIR;
  if (y === 0) return BLOCK.BEDROCK;
  // The vault caps every column alike when down is up — the dungeon
  // shaft included (IP-3, 2026-11-26): the shaft's carve below would
  // otherwise punch a hole through the vault exactly over the shaft,
  // and a fox walking the vault would fall out of the world there.
  // Under normal gravity this is inert — no vault exists to cap with.
  if ((y === CEIL_Y || y === CEIL_Y + 1) && y > h &&
      sub.gravityOf(realmId, scrollOfBlock(x), scrollOfBlock(z)) < 0) {
    return BLOCK.VAULT;
  }
  // The Workshop (EE ~1395): one block material throughout — the
  // floor and everything under it are the one block; above the
  // floor, air. (The inverted-gravity vault cap above still caps
  // it, as it caps every realm.)
  if (realmId === "workshop") {
    return y > h ? BLOCK.AIR : BLOCK.STONE;
  }
  // The dungeon is carved into Nova Prime's hill country.
  if (realmId === DUNGEON.realm && inDungeon(x, z)) {
    const db = dungeonBlockAt(x, y, z, h);
    if (db !== null) return db;
  }
  // EE 2448 worldgen caves: the carve overlay, consulted in the
  // dungeon's idiom — AIR for gallery interior, null for no opinion
  // (existing rock stands). It never fires at y=0 (bedrock returned
  // above), never in the Workshop (its flat return stands above),
  // and its band discipline lives in caveBlockAt itself.
  const cb = caveBlockAt(realmId, x, y, z, h);
  if (cb !== null) return cb;
  // P-5: the realm's recorded generation character (REALM_GEN) —
  // the strata, surface and subsurface reads below all speak it.
  const g = realmGenParams(realmId);
  if (y > h) {
    // The riftstone vault: generated only where the place's gravity
    // is turned — the ceiling exists because subspace says down is up.
    const sx = scrollOfBlock(x), sy = scrollOfBlock(z);
    if (sub.gravityOf(realmId, sx, sy) < 0 && (y === CEIL_Y || y === CEIL_Y + 1)) {
      return BLOCK.VAULT;
    }
    return BLOCK.AIR;
  }
  if (realmId === "ashfall") {
    if (y === h) return BLOCK.ASH;
    if (y >= h - 2) return BLOCK.REDROCK;
    // v5 (feedback #10): shale bands cut the strata, so a cliff
    // face reads as geology, not wallpaper. P-5: the bands are the
    // realm's recorded character now (strataBand) — Ashfall's are
    // its historical period 11, rows 4–5, exactly as before.
    if (strataBand(realmId, y)) return BLOCK.SHALE;
    return y % 7 < 3 ? BLOCK.BASALT : BLOCK.STONE;
  }
  // Trust Fall wears the strata form in its own red (item 3) —
  // and, since P-5, its own bands: period 9, seed-derived phase,
  // no longer Ashfall's geology copied verbatim. The REDROCK cap
  // and the two layers under it are untouched, so Trust's surface
  // and near-surface columns stand exactly as they did.
  if (realmId === "trust") {
    if (y === h) return BLOCK.REDROCK;
    if (y >= h - 2) return BLOCK.REDROCK;
    if (strataBand(realmId, y)) return BLOCK.SHALE;
    return y % 7 < 3 ? BLOCK.BASALT : BLOCK.STONE;
  }
  if (y === h) {
    // v5 (feedback #10, #16): the meadow has character now — lush
    // patches wear moss, dry flats wear sandstone, and the two
    // noises disagree enough that the patches wander organically.
    // EE 995 (item 3): the thresholds and caps are per-realm —
    // Ni-Knight is stone-flagged, Logos wears sandstone (gold
    // mesas), Delta's river bed is sandstone, Elven shade is
    // moss-dominant. P-5: the caps and thresholds are the realm's
    // recorded mix (REALM_GEN) — the same values, one record —
    // and the meadow reads are clustered by the patch field.
    const seed = realmById(realmId).seed;
    if (g.mix === "flags") {
      return (x + z) % 17 === 0 ? BLOCK.BRICK : BLOCK.STONE;
    }
    if (g.mix === "sand") return BLOCK.SANDSTONE;
    if (g.mix === "pale") {
      // Halycon's pale flats: sandstone dusted with shale where
      // the patch field rides high. (EE 995 left Halycon's surface
      // byte-identical to Logos'; P-5 parts the mixes measurably.)
      return patchField(realmId, x, z) > 0.55
        ? BLOCK.SHALE : BLOCK.SANDSTONE;
    }
    if (realmId === "delta" && deltaRiver(realmId, x, z) > 0) return BLOCK.SANDSTONE;
    // The worn path (nova): the walk from the arrival pad to the
    // Hall's shaft, worn into the dress. Surface only.
    if (realmId === "nova" && hallPathWear(x, z)) return BLOCK.DIRT;
    // The meadow mix, clustered (P-5): the slow patch field
    // (cell 26) breathes on both thresholds, so moss gathers
    // into meadows and dry sandstone into flats — no two
    // stretches alike, and none of it static.
    const patch = patchField(realmId, x, z) - 0.5;
    const lush = vnoise(`${seed}|lush`, x, z, 9);
    if (lush > g.lushT + patch * 0.3) return BLOCK.MOSS;
    const dry = vnoise(`${seed}|dry`, x, z, 14);
    if (dry > g.dryT - patch * 0.3) return BLOCK.SANDSTONE;
    return BLOCK.GRASS;
  }
  if (y >= h - 3) {
    if (g.mix === "flags") return BLOCK.STONE;
    if (g.mix === "sand" || g.mix === "pale") return BLOCK.SANDSTONE;
    return BLOCK.DIRT;
  }
  return BLOCK.STONE;
}

// The dungeon overlay. Returns a block, or null for "carve air here"
// handled by the caller via the CARVE sentinel: we return -1 for air
// that must override terrain.
const CARVE = -1;
function dungeonBlockAt(x, y, z, surfaceH) {
  const D = DUNGEON;
  const inShaft =
    x >= D.shaftX && x < D.shaftX + 3 && z >= D.shaftZ && z < D.shaftZ + 3;
  const inHall = x > D.x0 && x < D.x1 && z > D.z0 && z < D.z1;
  if (inShaft && y > D.floorY) {
    // The way down: open air, with one foothold brick per level
    // walking the shaft's perimeter — a spiral you can climb back up,
    // one jump at a time. The center stays open for the drop.
    // F-GAME-60: the spiral runs the shaft's whole span, from the
    // first level above the hall floor (y = floorY + 1, stand at
    // floorY + 2 — one rise from the hall floor's stand) up to the
    // surface. Above the ceiling alone it started 7 levels over the
    // hall floor with no intermediate stand, and the climb could
    // not start. Inside the shaft footprint this rule governs the
    // interior span too (open air + spiral), as it already did
    // above the ceiling — the hall pillar rule never steps here.
    // Each level's brick is pegged in the same rotation (pi from
    // href, the shaft center's heightAt), advancing in rotation
    // order to the next perimeter column whose own surface still
    // covers the level (surfaceH > y): pegged to a column the
    // per-column carve would take, the top steps never existed.
    // One brick per level wherever a covering column exists; a
    // level no perimeter column covers gets no brick.
    const href = heightAt(DUNGEON.realm, D.shaftX + 1, D.shaftZ + 1);
    const PERIM = [[0, 0], [1, 0], [2, 0], [2, 1], [2, 2], [1, 2], [0, 2], [0, 1]];
    // The rotation's raw peg at a level, before the covering
    // advance: PERIM[(href - level) mod 8].
    const rawPegAt = (level) => PERIM[(((href - level) % 8) + 8) % 8];
    const pi0 = (((href - y) % 8) + 8) % 8;
    let peg = null;
    for (let k = 0; k < PERIM.length; k++) {
      const [cx, cz] = PERIM[(pi0 + k) % PERIM.length];
      if (heightAt(DUNGEON.realm, D.shaftX + cx, D.shaftZ + cz) <= y) continue;
      // Headroom guard: a brick in the same column as the raw peg
      // two levels below would seal that foothold's stand (its
      // head cell is this level). The advance at the shaft top
      // otherwise repeats a column at distance 2 and the climb
      // breaks one step from the surface — so the advance keeps
      // walking the rotation to the next covering column.
      if (y - 2 > D.floorY) {
        const [bx, bz] = rawPegAt(y - 2);
        if (cx === bx && cz === bz) continue;
      }
      peg = [cx, cz];
      break;
    }
    if (peg && x - D.shaftX === peg[0] && z - D.shaftZ === peg[1])
      return BLOCK.BRICK;
    return CARVE;
  }
  if (x === D.x0 || x === D.x1 || z === D.z0 || z === D.z1) {
    if (y > D.floorY && y <= D.ceilY + 1) return BLOCK.BRICK; // hall walls
    return null;
  }
  if (inHall) {
    if (y === D.floorY) return BLOCK.BRICK; // hall floor
    if (y === D.ceilY + 1) return BLOCK.BRICK; // hall ceiling (rock above)
    if (y > D.floorY && y <= D.ceilY) {
      // The deep stone on its pedestal.
      if (x === D.deepStone.x && z === D.deepStone.z) {
        if (y === D.deepStone.y - 1) return BLOCK.STONE;
        if (y === D.deepStone.y) return BLOCK.DEEPSTONE;
      }
      // A few pillars, deterministic.
      if ((x - D.x0) % 8 === 4 && (z - D.z0) % 9 === 5) return BLOCK.BRICK;
      return CARVE;
    }
  }
  return null;
}

// How hard the neighbor across the nearest border is pressing in:
// the alive fraction of the neighbor scroll's edge line adjacent to
// this cell's scroll, when the cell is within 2 cells of that border.
const _edgeCol = (scroll, col) => {
  let n = 0;
  for (let i = 0; i < LIFE_N; i++) n += scroll.grid[i * LIFE_N + col];
  return n / LIFE_N;
};
const _edgeRow = (scroll, row) => {
  let n = 0;
  for (let i = 0; i < LIFE_N; i++) n += scroll.grid[row * LIFE_N + i];
  return n / LIFE_N;
};
export function borderPressure(sub, realmId, gx, gy, cache) {
  const sx = Math.floor(gx / LIFE_N), sy = Math.floor(gy / LIFE_N);
  const lx = gx - sx * LIFE_N, ly = gy - sy * LIFE_N;
  let pressure = 0;
  const get = (nsx, nsy, side, fn) => {
    const key = `${nsx},${nsy},${side}`;
    if (cache && cache.has(key)) return cache.get(key);
    const nb = sub.getScroll(realmId, nsx, nsy, false);
    const v = nb ? fn(nb) : 0;
    if (cache) cache.set(key, v);
    return v;
  };
  if (lx <= 1) pressure = Math.max(pressure, get(sx - 1, sy, "e", (s) => _edgeCol(s, LIFE_N - 1)));
  if (lx >= LIFE_N - 2) pressure = Math.max(pressure, get(sx + 1, sy, "w", (s) => _edgeCol(s, 0)));
  if (ly <= 1) pressure = Math.max(pressure, get(sx, sy - 1, "s", (s) => _edgeRow(s, LIFE_N - 1)));
  if (ly >= LIFE_N - 2) pressure = Math.max(pressure, get(sx, sy + 1, "n", (s) => _edgeRow(s, 0)));
  return pressure;
}

// Full chunk generation: base + Life-grown features + inscribed
// overrides. Pure in (subspace state, chunk coords): the same state
// always generates the same chunk, byte for byte.
export function genChunk(sub, realmId, cx, cz) {
  const data = new Uint8Array(CHUNK * CHUNK * WORLD_H);
  const pressureCache = new Map();
  const idx = (lx, y, lz) => (y * CHUNK + lz) * CHUNK + lx;
  const put = (lx, y, lz, b) => {
    if (lx < 0 || lz < 0 || lx >= CHUNK || lz >= CHUNK || y < 0 || y >= WORLD_H) return;
    data[idx(lx, y, lz)] = b;
  };
  const x0 = cx * CHUNK, z0 = cz * CHUNK;

  // The wormhole's pocket (EE 995, items 5+6): while a transit
  // pocket is set on a realm's reserved scroll, that scroll
  // generates as the passage alone — a straight vault corridor in
  // empty dark, the tube the fox walks through a rift inside of.
  // Nothing in play reaches the reserved scroll.
  const tp = sub.transitPocket;
  if (tp && realmId === tp.realmId &&
      Math.floor((cx * CHUNK) / SCROLL) === tp.sx &&
      Math.floor((cz * CHUNK) / SCROLL) === tp.sy) {
    for (let lz = 0; lz < CHUNK; lz++) {
      for (let lx = 0; lx < CHUNK; lx++) {
        const x = x0 + lx, z = z0 + lz;
        if (x < tp.x0 || x > tp.x1 || z < tp.z0 - 1 || z > tp.z1 + 1) continue;
        for (let y = tp.floorY; y <= tp.ceilY; y++) {
          const wall = z === tp.z0 - 1 || z === tp.z1 + 1 || x === tp.x0 || x === tp.x1;
          if (y === tp.floorY || y === tp.ceilY || wall) put(lx, y, lz, BLOCK.VAULT);
        }
      }
    }
  } else {
  for (let lz = 0; lz < CHUNK; lz++) {
    for (let lx = 0; lx < CHUNK; lx++) {
      const x = x0 + lx, z = z0 + lz;
      const h = heightAt(realmId, x, z);
      for (let y = 0; y < WORLD_H; y++) {
        let b = baseBlockAt(sub, realmId, x, y, z, h);
        if (b === CARVE) b = BLOCK.AIR;
        if (b !== BLOCK.AIR) put(lx, y, lz, b);
      }
      // Life-grown features, v3: generation reads the cell's GROWTH
      // LEVEL — a value the physics tick ramps gradually toward what
      // density and neighbor pressure would support (feedback #6).
      // A young growth is a single bloom block; a mature one is a
      // crystal spine. Because the level moves a few percent per
      // tick, features creep in over many ticks and ebb the same
      // way. Density and pressure near a border are still fed by the
      // NEIGHBOR scroll's cells — the non-local effect, now gradual.
      const gx = cellOfBlock(x), gy = cellOfBlock(z);
      const isCellCenter = x % 2 === 0 && z % 2 === 0;
      if (isCellCenter && realmId !== "workshop" && !(realmId === DUNGEON.realm && inDungeon(x, z))) {
        const level = sub.growthAt(realmId, gx, gy);
        if (level > 0.45 && h + 1 < CEIL_Y - 1) {
          const grow = 1 + Math.floor((level - 0.45) * 5); // 1..3 blocks
          for (let i = 0; i < grow; i++) put(lx, h + 1 + i, lz, BLOCK.CRYSTAL);
        } else if (level > (realmId === "orchid" ? 0.18 : 0.25) && h + 1 < CEIL_Y - 1 &&
                   kernels.hash(`${realmId}|bloom|${x},${z}`) % (realmId === "orchid" ? 3 : 4) === 0) {
          put(lx, h + 1, lz, realmId === "ashfall" ? BLOCK.EMBER : BLOCK.CRYSTAL);
        }
      }
    }
  }

  // Trees (Nova Prime) / dead snags (Ashfall): placed per column from
  // the seed hash, with a 2-block margin pass so canopies cross chunk
  // borders seamlessly. v5 (feedback #16): the density breathes with
  // a slow grove noise — woods gather into groves, clearings open
  // between them, and a realm stops reading as one even scatter.
  // EE 995 (item 3): a realm's trees wear its own form — Elven
  // shade stands dense and tall, willows droop wide, Ni-Knight
  // raises stone pillars instead of trees, Halycon stands bare.
  // P-5: the styles are REALM_GEN's density + form, derived here
  // so the record and the generator can never disagree.
  const TREE_STYLES = Object.fromEntries(REALMS.map((r) => {
    const gg = realmGenParams(r.id);
    return [r.id, { p: gg.density, trunk: gg.trunk, canopy: gg.canopy }];
  }));
  const tstyle = TREE_STYLES[realmId] || TREE_STYLES.nova;
  const treeP = tstyle.p;
  for (let z = z0 - 2; z < z0 + CHUNK + 2; z++) {
    for (let x = x0 - 2; x < x0 + CHUNK + 2; x++) {
      if (realmId === DUNGEON.realm && inDungeon(x, z)) continue;
      const r = realmById(realmId);
      const roll = kernels.hash(`${r.seed}|tree|${x},${z}`) % 1000 / 1000;
      const grove = vnoise(`${r.seed}|grove`, x, z, groveCell(realmId)); // wg8: cell keyed to c3 (§3.2)
      if (roll >= treeP * (0.25 + grove * 1.75)) continue;
      const h = heightAt(realmId, x, z);
      // No trees on steep ground.
      if (Math.abs(heightAt(realmId, x + 1, z) - h) > 1) continue;
      if (tstyle.canopy === "pillar") {
        const ph = 4 + (kernels.hash(`${r.seed}|ph|${x},${z}`) % 4);
        for (let i = 1; i <= ph; i++) put(x - x0, h + i, z - z0, BLOCK.STONE);
        put(x - x0, h + ph + 1, z - z0, BLOCK.BRICK);
        continue;
      }
      const crystalline = isCrystallineTree(realmId, x, z); // wg9: 1-in-6 by the tree hash, canopy realms only
      const trunk = tstyle.trunk + (kernels.hash(`${r.seed}|th|${x},${z}`) % 3);
      for (let i = 1; i <= trunk; i++) {
        put(x - x0, h + i, z - z0, crystalline ? BLOCK.CRYSTAL : BLOCK.WOOD);
      }
      if (tstyle.canopy === "oak" || tstyle.canopy === "willow") {
        const wil = tstyle.canopy === "willow";
        const R = wil ? 2 : 1;
        for (let dy = wil ? -2 : -1; dy <= 1; dy++)
          for (let dx = -R; dx <= R; dx++)
            for (let dz = -R; dz <= R; dz++) {
              if (Math.abs(dx) + Math.abs(dy) + Math.abs(dz) > (wil ? 3 : 2)) continue;
              const px = x + dx, py = h + trunk + dy, pz = z + dz;
              if (baseBlockAt(sub, realmId, px, py, pz) === BLOCK.AIR) {
                put(px - x0, py, pz - z0, crystalline ? BLOCK.CRYSTAL : BLOCK.LEAF);
              }
            }
      }
    }
  }

  // v5 (feedback #16): scatter with a memory of place — boulders
  // dropped where the hash drops them, and one standing stone per
  // scroll at most, so a realm has landmarks to navigate by instead
  // of one more stretch of the same hill. Everything yields to
  // what's already standing (trees, growth, the dungeon, the
  // placed things) and to Arrival's clearing.
  const clearOfArrival = (x, z) =>
    !(realmId === "nova" && x >= 2 && x <= 14 && z >= 2 && z <= 14);
  const clearOfItems = (x, z) =>
    !Object.values(ITEM_SPOTS).some((s) =>
      s.realmId === realmId && Math.abs(s.bx - x) <= 1 && Math.abs(s.bz - z) <= 1);
  for (let lz = 0; lz < CHUNK; lz++) {
    for (let lx = 0; lx < CHUNK; lx++) {
      const x = x0 + lx, z = z0 + lz;
      if (realmId === DUNGEON.realm && inDungeon(x, z)) continue;
      if (realmId === "workshop") continue; // EE ~1395: no rocks in the Workshop
      if (!clearOfArrival(x, z) || !clearOfItems(x, z)) continue;
      const roll = kernels.hash(`${realmById(realmId).seed}|rock|${x},${z}`) % 1000;
      if (roll >= 7) continue;
      // P-5: boulders gather — the same roll, gated by the realm's
      // cluster field, so the rocks clump along the field's ridges
      // and clearings open between them (a uniform scatter reads
      // as noise; a clustered one reads as a place).
      if (clusterField(realmId, x, z) <= boulderClusterGate(realmId)) continue; // wg8: gate keyed to c5 (§3.2)
      const h = heightAt(realmId, x, z);
      if (data[idx(lx, h + 1, lz)] !== BLOCK.AIR) continue;
      const rock = realmId === "ashfall" ? BLOCK.SHALE : BLOCK.STONE;
      put(lx, h + 1, lz, rock);
      if (roll % 3 === 0 && data[idx(lx, h + 2, lz)] === BLOCK.AIR) {
        put(lx, h + 2, lz, rock);
      }
    }
  }
  {
    // The standing stone: one per scroll, where the scroll's own
    // hash puts it — a deliberate-feeling marker in open country.
    const sxFrom = Math.floor(x0 / SCROLL), sxTo = Math.floor((x0 + CHUNK - 1) / SCROLL);
    const syFrom = Math.floor(z0 / SCROLL), syTo = Math.floor((z0 + CHUNK - 1) / SCROLL);
    for (let ssx = sxFrom; ssx <= sxTo; ssx++) {
      for (let ssy = syFrom; ssy <= syTo; ssy++) {
        const r = realmById(realmId);
        const sh = kernels.hash(`${r.seed}|stone|${ssx},${ssy}`);
        if (sh % 100 >= 55 || realmId === "workshop") continue; // EE ~1395: no standing stone in the Workshop
        const gx = ssx * SCROLL + 8 + (sh % 40), gz = ssy * SCROLL + 8 + ((sh >> 5) % 40);
        const lx = gx - x0, lz = gz - z0;
        if (lx < 0 || lz < 0 || lx >= CHUNK || lz >= CHUNK) continue;
        if (realmId === DUNGEON.realm && inDungeon(gx, gz)) continue;
        if (!clearOfArrival(gx, gz) || !clearOfItems(gx, gz)) continue;
        const h = heightAt(realmId, gx, gz);
        let clear = true;
        for (let i = 1; i <= 4; i++) {
          if (data[idx(lx, h + i, lz)] !== BLOCK.AIR) { clear = false; break; }
        }
        if (!clear) continue;
        for (let i = 1; i <= 3; i++) put(lx, h + i, lz, BLOCK.STONE);
        put(lx, h + 4, lz, BLOCK.SANDSTONE);
      }
    }
  }

  // wg9: starstuff muffins are placed ITEMS (see MUFFIN_DEF), not
  // blocks \u2014 genChunk's part of their placement is to keep each
  // muffin's ground cell clear in the generated chunk, so the item
  // form stands on open ground (layered heightAt) exactly where
  // the placement table puts it.
  for (const spot of muffinSpotsInChunk(realmId, cx, cz)) {
    const h = heightAt(realmId, spot.bx, spot.bz);
    put(spot.bx - x0, h + 1, spot.bz - z0, BLOCK.AIR);
    put(spot.bx - x0, h + 2, spot.bz - z0, BLOCK.AIR);
  }

  // Crafting tables (EE ~1395): the Workshop's only placed things,
  // stamped on the generation path from the spot table — one wood
  // block standing on the flat floor at each spot in this chunk.
  // craftingTableSpotsFor is empty for every other realm, so no
  // other realm's generation moves.
  for (const spot of craftingTableSpotsFor(realmId)) {
    if (Math.floor(spot.bx / CHUNK) !== cx || Math.floor(spot.bz / CHUNK) !== cz) continue;
    const h = heightAt(realmId, spot.bx, spot.bz);
    put(spot.bx - x0, h + 1, spot.bz - z0, BLOCK.WOOD);
  }

  }

  // EE 1034 (item 1): standing wormholes stamp their bores into
  // the chunk — after base generation and Life features, before
  // inscribed overrides (a carve inside a tunnel still wins: it
  // was written later, by a hand).
  if (sub.tunnels && sub.tunnels.size) {
    for (const t of sub.tunnels.values()) {
      const end = tunnelEndAt(t, realmId);
      if (!end) continue;
      // The bore's block footprint, generously bounded.
      const bx1 = end.mx + end.dx * TUNNEL_LEN, bz1 = end.mz + end.dz * TUNNEL_LEN;
      const minx = Math.min(end.mx, bx1) - 2, maxx = Math.max(end.mx, bx1) + 2;
      const minz = Math.min(end.mz, bz1) - 2, maxz = Math.max(end.mz, bz1) + 2;
      if (x0 + CHUNK - 1 < minx || x0 > maxx || z0 + CHUNK - 1 < minz || z0 > maxz) continue;
      const y0 = end.gdir > 0 ? end.floorY : end.floorY - 5;
      for (let lz = 0; lz < CHUNK; lz++) {
        for (let lx = 0; lx < CHUNK; lx++) {
          const x = x0 + lx, z = z0 + lz;
          if (x < minx || x > maxx || z < minz || z > maxz) continue;
          for (let y = y0; y <= y0 + 5; y++) {
            const b = tunnelBlockAt(t, realmId, x, y, z);
            if (b !== null) put(lx, y, lz, b);
          }
        }
      }
    }
  }

  // P-1: the shared geometry record — the shaped world every
  // player has written into subspace, resolved. After the tunnels
  // (a geometry carve through a bore's lining is a later, shared
  // fact and wins over the bore), before local overrides (a
  // player's own scar still wins on their own client).
  const geo = sub.geo ? sub.geo.get(realmId) : null;
  if (geo) {
    for (const [key, b] of geo) {
      const [x, y, z] = key.split(",").map(Number);
      const lx = x - x0, lz = z - z0;
      if (lx >= 0 && lz >= 0 && lx < CHUNK && lz < CHUNK && y >= 0 && y < WORLD_H) {
        data[idx(lx, y, lz)] = b;
      }
    }
  }

  // Inscribed overrides last: what was written, stays.
  const ov = sub.overrides.get(realmId);
  if (ov) {
    for (const [key, b] of ov) {
      const [x, y, z] = key.split(",").map(Number);
      const lx = x - x0, lz = z - z0;
      if (lx >= 0 && lz >= 0 && lx < CHUNK && lz < CHUNK && y >= 0 && y < WORLD_H) {
        data[idx(lx, y, lz)] = b;
      }
    }
  }

  // BORE-BEGIN (EE 4041)
  // BORE-INTERIOR RE-ASSERTION (EE 4041): a standing tunnel's passage
  // itself is guaranteed open. An inscribed override stamped after
  // the bore carve (e.g. a monster-death SCAR, world.js scar writer)
  // could re-seal the bore interior and wedge transit (the Row 60
  // straight-probe wedge, live-dump-row60-wedge-ee4039). After the
  // geo and inscribed-override passes, re-assert ONLY the bore-
  // interior AIR cells of standing tunnels (cells where
  // tunnelBlockAt === BLOCK.AIR). Shell/lining cells are untouched,
  // so hand carves through the lining and geo carves still stand.
  // This narrows the standing "overrides last" rule for bore
  // interiors only.
  if (sub.tunnels && sub.tunnels.size) {
    for (const t of sub.tunnels.values()) {
      const end = tunnelEndAt(t, realmId);
      if (!end) continue;
      const bx1 = end.mx + end.dx * TUNNEL_LEN, bz1 = end.mz + end.dz * TUNNEL_LEN;
      const minx = Math.min(end.mx, bx1) - 2, maxx = Math.max(end.mx, bx1) + 2;
      const minz = Math.min(end.mz, bz1) - 2, maxz = Math.max(end.mz, bz1) + 2;
      if (x0 + CHUNK - 1 < minx || x0 > maxx || z0 + CHUNK - 1 < minz || z0 > maxz) continue;
      const y0 = end.gdir > 0 ? end.floorY : end.floorY - 5;
      for (let lz = 0; lz < CHUNK; lz++) {
        for (let lx = 0; lx < CHUNK; lx++) {
          const x = x0 + lx, z = z0 + lz;
          if (x < minx || x > maxx || z < minz || z > maxz) continue;
          for (let y = y0; y <= y0 + 5; y++) {
            if (tunnelBlockAt(t, realmId, x, y, z) === BLOCK.AIR) put(lx, y, lz, BLOCK.AIR);
          }
        }
      }
    }
  }
  // BORE-END
  return data;
}

export function chunkBlock(data, lx, y, lz) {
  if (lx < 0 || lz < 0 || lx >= CHUNK || lz >= CHUNK || y < 0 || y >= WORLD_H) {
    return BLOCK.AIR;
  }
  return data[(y * CHUNK + lz) * CHUNK + lx];
}

// ---------- scoring: the leaderboard's arithmetic -----------------------
// One rule, stated in PLAN.md and applied identically everywhere:
// the board counts what the inscription log can prove.
//   cross (a realm crossing) ......... 100
//   tune to a pocket page ............  25
//   scar (a thing struck out) ........  50
//   pickup (weapon or charm taken) ...  40
//   break (a block shaped through) ...  10
//   daily pocket reached ............. 300
//   quest (the Deep Stone reached) ... 500
//   grant (the hat, written down) .... 250
//   giver (a quest giver's task done) .  75 (tuning, EE 1576: the
//        single giver-completion inscription, 50-100 band, below
//        the Heart piece's 750 — F-GAME-84 slice S1 decides this
//        op name + weight ONCE for all givers)
export const SCORE_WEIGHTS = {
  cross: 100, tune: 25, scar: 50, pickup: 40, break: 10,
  daily: 300, quest: 500, grant: 250, giver: 75,
};
export function computeScore(sub) {
  let score = 0;
  const counts = {};
  for (const seg of sub.wal) {
    // 'tune' segments are logged for every chord; only pocket-bound
    // tunes score (the detail names the landing as a far page).
    if (seg.op === "tune") continue;
    const w = SCORE_WEIGHTS[seg.op];
    if (w) { score += w; counts[seg.op] = (counts[seg.op] || 0) + 1; }
  }
  // Pocket tunes: a 'tune' followed by arrival on a far page is
  // visible in the log as the pocket scroll opening after it; count
  // distinct pocket scrolls opened instead — simpler and provable.
  return { score, counts };
}
export function pocketScore(sub) {
  // Distinct pocket pages visited (scroll opens beyond the home 3x3
  // of each realm), 25 each — folded into the headline score by the
  // view so computeScore stays a pure read of the log's own ops.
  const seen = new Set();
  for (const seg of sub.wal) {
    if (seg.op !== "scroll") continue;
    const m = /^(-?\d+),(-?\d+)$/.exec(seg.where.split(" ").pop() || "");
    if (!m) continue;
    const sx = Number(m[1]), sy = Number(m[2]);
    if (Math.abs(sx) > 1 || Math.abs(sy) > 1) seen.add(seg.where);
  }
  return seen.size * 25;
}
export function totalScore(sub) {
  return computeScore(sub).score + pocketScore(sub);
}

// ---------- the daily pocket (DESIGN.md's daily cycle) ------------------
// One pocket per day, the same for everyone: the date seeds a chord
// and a page, phorge-style. Reaching the page is the day's feat; the
// daily board ranks it. Date is the player's local YYYY-MM-DD.
export function dailyPocket(dateStr) {
  const h = kernels.hash(`nova-phox|daily|${dateStr}`) >>> 0;
  const notes = new Set();
  let k = h;
  while (notes.size < 3) {
    notes.add(((k >>> 0) % 11) + 1);
    k = (k >>> 3) + 7;
  }
  const chord = [...notes].sort((a, b) => a - b);
  const dx = (h % 5) - 2 || 1;
  const dy = ((h >>> 4) % 5) - 2 || -1;
  return { date: dateStr, chord, sx: dx, sy: dy, realmId: "nova" };
}
// Call when the player stands in a scroll: claims the daily feat
// exactly once per date, inscribed like everything else.
export function checkDaily(sub, realmId, sx, sy, dateStr) {
  const d = dailyPocket(dateStr);
  if (realmId !== d.realmId || sx !== d.sx || sy !== d.sy) return false;
  if (sub.dailyClaimed.has(dateStr)) return false;
  sub.dailyClaimed.add(dateStr);
  sub.log("daily", `${realmById(realmId).name} ${sx},${sy}`,
    `the day's page (${dateStr}) is reached — tune ${d.chord.join("+")}`);
  return true;
}

// ---------- the loading trail -------------------------------------------
// While the world loads, the load panel carries a quiet trail of
// words. The trail is not a canned list: it consumes the words of
// the reads the boot itself performs — the shared chart's scrolls as
// the gateway answers them, and the local subspace's own inscription
// log as generation writes it — tokenized as they arrive, so the
// loading IS the reading and the trail shows its words. Between the
// read words, classic loading-flavor phrases are woven in so the
// whole stream reads as whimsical loading chatter. Nothing on any
// player surface names or explains the trail; it is set dressing.
// The feed is capped: when reads arrive faster than the trail can
// show them, words are dropped, never queued — the trail must never
// slow a load down.
export const TRAIL_FLAVOR = [
  "reticulating splines",
  "charging batteries",
  "greasing the gears",
  "polishing the portals",
  "counting backwards from infinity",
  "untangling the cables",
  "feeding the hamsters",
  "sharpening the pencils",
  "inflating the tires",
  "brewing the coffee",
  "sorting the mail",
  "winding the clockwork",
  "dusting the shelves",
  "aligning the stars",
  "tuning the instruments",
  "oiling the hinges",
  "stacking the crates",
  "herding the electrons",
  "shuffling the deck",
  "tightening the bolts",
  "waxing the moon",
  "folding the laundry",
  "priming the pump",
  "sweeping the hangar",
  "labeling the boxes",
  "testing the echoes",
  "raising the periscope",
  "calibrating the compass",
];
// Words out of a read: split on anything that is not a word
// character, keep words of two or more, clip the very long (hashes
// and keys ride the chart too) at a readable length.
export function trailWordsFrom(text) {
  if (!text) return [];
  const out = [];
  for (const raw of String(text).split(/[^A-Za-z0-9'’-]+/)) {
    if (raw.length < 2) continue;
    out.push(raw.length > 24 ? raw.slice(0, 24) : raw);
  }
  return out;
}
export class TrailFeed {
  constructor(cap = 220) {
    this.q = []; // words waiting to be shown, oldest first
    this.cap = cap;
    this.live = true; // feeds land only while the load is live
    this.fed = 0; // words taken in
    this.dropped = 0; // words let go because the cap was full
    this._sinceFlavor = 0; // read words shown since the last phrase
    this._flavorIdx = 0; // phrases cycle, never in a short loop
    this._gap = 6; // read words between phrases (wanders 5..9)
  }
  // Take in the words of one real read. Returns how many landed.
  feedText(text) {
    if (!this.live) return 0;
    let n = 0;
    for (const w of trailWordsFrom(text)) {
      if (this.q.length >= this.cap) { this.dropped++; continue; }
      this.q.push(w);
      n++;
    }
    this.fed += n;
    return n;
  }
  stop() { this.live = false; }
  get pending() { return this.q.length; }
  // The next thing the trail shows: a read word, or — every handful
  // of read words — one flavor phrase, whole. Null when no read
  // words are waiting: the trail never invents a stream of its own.
  next() {
    if (!this.q.length) return null;
    if (this._sinceFlavor >= this._gap) {
      this._sinceFlavor = 0;
      const i = this._flavorIdx++;
      this._gap = 5 + ((i * 7) % 5); // 5..9, wandering
      return TRAIL_FLAVOR[i % TRAIL_FLAVOR.length];
    }
    this._sinceFlavor++;
    return this.q.shift();
  }
}
// ---------- the world, written out: a .phext copy (2026-11-26) -----
// The Esc menu's "Save the world to .phext": the whole local world —
// every opened scroll's living grid, the player's marks, the placed
// things and the monsters, and the inscription log itself — as a
// real phext document. The serializer is the estate's own implode
// (the same state machine as build_artifacts_phext.py and its
// siblings): coordinates are 9 components, 1-indexed; scrolls are
// visited in sorted coordinate order; advancing a component emits
// that level's byte and resets every deeper component to 1.
export const PHEXT_LEVEL_BYTES =
  [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]; // library..scroll

export function phextImplode(scrolls) {
  const entries = (scrolls instanceof Map
    ? [...scrolls.entries()] : Object.entries(scrolls))
    .map(([k, v]) => [k.replace(/\//g, ".").split(".").map(Number), v])
    .sort((a, b) => {
      for (let i = 0; i < 9; i++) if (a[0][i] !== b[0][i]) return a[0][i] - b[0][i];
      return 0;
    });
  const state = [1, 1, 1, 1, 1, 1, 1, 1, 1];
  let out = "";
  for (const [target, text] of entries) {
    for (let lvl = 0; lvl < 9; lvl++) {
      while (state[lvl] < target[lvl]) {
        out += String.fromCharCode(PHEXT_LEVEL_BYTES[lvl]);
        state[lvl]++;
        for (let j = lvl + 1; j < 9; j++) state[j] = 1;
      }
    }
    out += text;
  }
  return out;
}

// The coordinate scheme (documented in the export's home scroll):
// 1.1.1/1.1.1/1.1.1 is the home scroll, 1.1.1/1.1.1/1.1.2 the
// inscription log. Realm i (in REALMS order) stands at book i+2:
// its realm scroll at 1.1.(i+2)/1.1.1/1.1.1, its marks at
// .../1.1.2/1.1.1, its monsters and placed things at .../1.1.3/
// 1.1.1, and each opened page at .../1.2.1/1.(sx+4097).(sy+4097)
// (the +4097 keeps every component >= 1 for pages west/north of
// the origin). Returns { text, scrolls, bytes, coords }.
export function worldToPhext(sub, meta = {}) {
  const scrolls = new Map();
  const key = (a) => `${a[0]}.${a[1]}.${a[2]}/${a[3]}.${a[4]}.${a[5]}/${a[6]}.${a[7]}.${a[8]}`;
  let markCount = 0;
  for (const m of sub.overrides.values()) markCount += m.size;
  for (const m of sub.chisel.values()) markCount += m.size;
  scrolls.set(key([1, 1, 1, 1, 1, 1, 1, 1, 1]), [
    "# Nova Fox — a world, written out",
    "",
    `Player: ${meta.player || "unknown"}`,
    `Exported: ${meta.exportedAt || ""}`,
    ...(meta.score !== undefined ? [`Score: ${meta.score}`] : []),
    `Opened pages: ${sub.scrolls.size} · Marks: ${markCount} · Inscriptions: ${sub.wal.length}`,
    "",
    "The coordinate map: 1.1.1/1.1.1/1.1.1 is this scroll;",
    "1.1.1/1.1.1/1.1.2 is the inscription log — every mark the",
    "world has taken, in order. Each realm stands at book",
    "(its place in the game's realm list) + 2: its first scroll",
    "is the realm itself, 1.1.2 its marks, 1.1.3 its monsters",
    "and placed things, and its opened pages stand at 1.2.1",
    "with the page's own coordinates, shifted by 4097 so no",
    "component falls below 1.",
    "",
  ].join("\n"));
  const logLines = [
    "# The inscription log",
    "",
    `Quest done: ${sub.questDone ? "yes" : "no"} · Deep Stone Hat granted: ${sub.hatGranted ? "yes" : "no"}`,
    `Days claimed: ${[...sub.dailyClaimed].join(", ") || "none"}`,
    "",
  ];
  for (const seg of sub.wal) logLines.push(`#${seg.seq} ${seg.op} @ ${seg.where} — ${seg.detail}`);
  logLines.push("");
  scrolls.set(key([1, 1, 1, 1, 1, 1, 1, 1, 2]), logLines.join("\n"));
  REALMS.forEach((r, i) => {
    const book = i + 2;
    const pages = [...sub.scrolls.values()].filter((s) => s.realmId === r.id);
    const overrides = sub.overrides.get(r.id);
    const chisel = sub.chisel.get(r.id);
    const monsters = sub.monsters.filter((m) => m.realmId === r.id);
    const items = sub.items.filter((it) => it.realmId === r.id);
    if (!pages.length && !monsters.length && !items.length &&
        !(overrides && overrides.size) && !(chisel && chisel.size)) return;
    const grav = sub.realmGravity.get(r.id);
    scrolls.set(key([1, 1, book, 1, 1, 1, 1, 1, 1]), [
      `# ${r.name}`,
      "",
      `Realm: ${r.id}`,
      `Subspace coordinate: ${realmCoord(r.id).join(".")}`,
      `Down: ${grav === -1 ? "up (flipped, and remembered)" : "down"}`,
      `Opened pages: ${pages.length} · Monsters: ${monsters.length} · Placed things: ${items.length}`,
      "",
    ].join("\n"));
    if ((overrides && overrides.size) || (chisel && chisel.size)) {
      const lines = [`# Marks in ${r.name}`, ""];
      if (overrides) for (const [k, v] of [...overrides.entries()].sort()) {
        lines.push(`${k} block ${v}`);
      }
      if (chisel) for (const [k, v] of [...chisel.entries()].sort()) {
        lines.push(`${k} chisel ${v}`);
      }
      lines.push("");
      scrolls.set(key([1, 1, book, 1, 1, 2, 1, 1, 1]), lines.join("\n"));
    }
    if (monsters.length || items.length) {
      const lines = [`# Monsters and placed things in ${r.name}`, ""];
      for (const m of monsters) {
        lines.push(`monster #${m.id} ${m.kind} at cell ${m.gx},${m.gy} — ${m.alive ? `alive, ${m.hp} hp` : "struck down"}`);
      }
      for (const it of items) {
        lines.push(`thing ${it.kind} at ${it.bx},${it.bz} — ${it.taken ? "taken up" : "waiting"}`);
      }
      lines.push("");
      scrolls.set(key([1, 1, book, 1, 1, 3, 1, 1, 1]), lines.join("\n"));
    }
    for (const s of pages) {
      const lines = [
        `# ${r.name} — page ${s.sx},${s.sy}`,
        "",
        `Seed: ${s.seed} · Down: ${s.gravDir === -1 ? "up" : "down"} · Living cells: ${sub.lifeOf(s)}`,
        "",
      ];
      for (let gy = 0; gy < LIFE_N; gy++) {
        let row = "";
        for (let gx = 0; gx < LIFE_N; gx++) row += s.grid[gy * LIFE_N + gx] ? "#" : ".";
        lines.push(row);
      }
      lines.push("");
      scrolls.set(key([1, 1, book, 1, 2, 1, 1, s.sx + 4097, s.sy + 4097]),
        lines.join("\n"));
    }
  });
  const text = phextImplode(scrolls);
  return {
    text,
    scrolls: scrolls.size,
    bytes: new TextEncoder().encode(text).length,
    coords: [...scrolls.keys()],
  };
}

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

export function mixHex(a, b, t) {
  const x = Math.max(0, Math.min(1, t));
  const ar = (a >> 16) & 255, ag = (a >> 8) & 255, ab = a & 255;
  const br = (b >> 16) & 255, bg = (b >> 8) & 255, bb = b & 255;
  return ((Math.round(ar + (br - ar) * x) << 16)
    | (Math.round(ag + (bg - ag) * x) << 8)
    | Math.round(ab + (bb - ab) * x)) >>> 0;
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
// subspace from that realm's position. The galaxies are structures
// IN subspace, at authored subspace positions; a realm sees them
// from where it sits, by projection. The stars' source changed at
// EE 2175 (book 6, Will EE ~1710): they are the realm's own
// terrain read upward (skyGeometryStars, below) — the viewpoint
// doctrine here is unchanged, and the projection still composes
// with it. Realm colour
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

// The starfield IN subspace — RETIRED as the star source at
// EE 2175 (book 6, first slice; design ch. 19, Will EE ~1710:
// "the stars and galaxies above render from the world geometry
// below"). This was SKY_STAR_COUNT points in a ball of radius
// SUBSPACE_STAR_RADIUS about the subspace origin, from a fixed
// seed — the same stars for every realm, seen from different
// viewpoints. Book 6's stars now come from skyGeometryStars (the
// realm's own terrain, read as global state); subspaceStars
// survives only as the record of the backdrop it replaced —
// starField no longer reads it. The seed itself still serves
// galaxy disc generation, per galaxy (galaxy-internal texture,
// not backdrop).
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
// ---------- book 6: the sky from the ground (EE 2175) ----------------
// Will (EE ~1710): the stars and galaxies above render from the
// world geometry below, book 6 holds them. Will (EE ~1711): the
// sky is global state reflected back to the player, a map, but
// twisted and warped by internal chemistry; the player sees
// subspace; the sky shows reality. First slice — mechanism
// DERIVED (design-ee2145-graphics3 §3, for Will's correction):
// the star set is a reading of the realm's OWN terrain taken
// whole (the corrected D-AT-20: global state, not the ground
// under one standpoint), and the warp takes D-B6-3's third seat
// — the world's chemistry as a whole, at realm scope (DERIVED,
// flagged). Book 6 v1 stores nothing: the derivation is
// recomputed wherever read (D-B6-1's derived shape), so the sky
// cannot drift from the ground it shows.
export const SKY_GEO_PLAN_SCALE = 3.2; // grid plan units -> subspace units
export const SKY_GEO_HEIGHT_SPAN = 120; // the realm's relief, normalized to this subspace elevation span
const _geoStarsCache = new Map();
// The realm's stars, from its terrain: heightAt sampled on the
// same fixed 64x64 grid terrainFingerprint uses (x,z in
// [320, 384)); the top SKY_STAR_COUNT cells by height are the
// stars — the terrain's high places burn in its sky. A cell's
// plan position becomes the star's subspace plan position; its
// height above the realm mean becomes the star's elevation;
// brightness follows height (peaks brightest). Deterministic:
// grid order breaks height ties. Unknown ids read Nova's ground.
export function skyGeometryStars(realmId = "nova") {
  const r = realmById(realmId) || realmById("nova");
  const id = r.id;
  if (_geoStarsCache.has(id)) return _geoStarsCache.get(id);
  const cells = [];
  let sum = 0, minH = Infinity, maxH = -Infinity;
  for (let z = 320; z < 384; z++) {
    for (let x = 320; x < 384; x++) {
      const h = heightAt(id, x, z);
      cells.push({ x, z, h, idx: (z - 320) * 64 + (x - 320) });
      sum += h;
      if (h < minH) minH = h;
      if (h > maxH) maxH = h;
    }
  }
  const meanH = sum / cells.length;
  const span = (maxH - minH) || 1;
  // Elevation scale (BUILD's choice, recorded): a constant scale
  // cannot span the ball — measured relief (max height above the
  // mean) runs 0..10.2 across realms while viewpoint heights run
  // to 44, so a flat scale leaves most realms' skies entirely
  // below their horizon. The realm's relief is therefore
  // normalized: height above the mean, scaled so the realm's
  // largest relief spans SKY_GEO_HEIGHT_SPAN. Monotonic in height
  // above the mean, zero at the mean — the design's mapping, with
  // its ball-spanning requirement made achievable.
  const maxAbsDev = Math.max(maxH - meanH, meanH - minH);
  const elevScale = maxAbsDev > 0 ? SKY_GEO_HEIGHT_SPAN / maxAbsDev : 0;
  cells.sort((a, b) => (b.h - a.h) || (a.idx - b.idx));
  const out = cells.slice(0, SKY_STAR_COUNT).map((c, i) => ({
    pos: [(c.x - 352) * SKY_GEO_PLAN_SCALE, (c.h - meanH) * elevScale, (c.z - 352) * SKY_GEO_PLAN_SCALE],
    bright: 0.35 + 0.65 * ((c.h - minH) / span),
    size: i < SKY_STAR_COUNT * 0.08 ? 2 : 1,
  }));
  _geoStarsCache.set(id, out);
  return out;
}
const _skyWarpCache = new Map();
// The chemistry warp (DERIVED; spends D-B6-3's "world's chemistry
// as a whole" seat, flagged for Will's correction): one bounded
// rigid warp per realm, from the realm-aggregate of sandGrainHash
// bytes over the same 64x64 grid — per D-CH-2 the grain hash is
// the surface projection of the realm's internal structure, the
// one chemistry-continuous derivation in the tree. This is NOT
// the internal vector I(v) (D-CH-3, unbuilt) and not a field read
// (D-CH-11, unbuilt). Rigid + bounded is what keeps the warp a
// lens, not a falsification: every star moves with every other,
// distances and patterns survive, the map stays true. tintMix is
// the record's tint-bias channel, exposed for readers (the
// atmoState probe); v1 does not alter atmosphereFor's bytes.
export function skyWarpFor(realmId = "nova") {
  const r = realmById(realmId) || realmById("nova");
  const id = r.id;
  if (_skyWarpCache.has(id)) return _skyWarpCache.get(id);
  let b0 = 0, b1 = 0, b2 = 0;
  for (let z = 320; z < 384; z++) {
    for (let x = 320; x < 384; x++) {
      const h = sandGrainHash(id, x, Math.round(heightAt(id, x, z)), z);
      b0 += (h & 255) / 255;
      b1 += ((h >> 8) & 255) / 255;
      b2 += ((h >> 16) & 255) / 255;
    }
  }
  const n = 64 * 64;
  const out = {
    azimuthRad: ((b0 / n) - 0.5) * 2 * 0.06,
    liftRad: ((b1 / n) - 0.5) * 2 * 0.03,
    tintMix: b2 / n,
  };
  _skyWarpCache.set(id, out);
  return out;
}
// The realm's sky of stars: its geometry stars (book 6) projected
// onto its dome from its subspace viewpoint, under its chemistry
// warp — a rigid rotation about the dome Y axis (azimuth) then a
// rigid tilt about the X axis (lift), applied at projection time
// (realm entry), never per frame. starField() with no realm is
// Nova Prime's sky.
export function starField(realmId = "nova") {
  const vp = subspaceViewpoint(realmId) || subspaceViewpoint("nova");
  const w = skyWarpFor(realmId);
  const ca = Math.cos(w.azimuthRad), sa = Math.sin(w.azimuthRad);
  const cl = Math.cos(w.liftRad), sl = Math.sin(w.liftRad);
  return skyGeometryStars(realmId).map((s) => {
    const p = projectToDome(vp, s.pos);
    const x = p.x * ca + p.z * sa, z = -p.x * sa + p.z * ca;
    const y = p.y * cl - z * sl, z2 = p.y * sl + z * cl;
    return { x, y, z: z2, bright: s.bright, size: s.size };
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
// ---------- galaxy drift (F-GAME-70) -----------------------------------------
// Will (EE 1522 playtest, verbatim): "galaxies should move at
// singularity rates". The per-realm projection above is the static
// geography; the drift is a rigid rotation of that projection about
// the dome's Y axis by elapsed time, at GALAXY_DRIFT_RAD_PER_SEC —
// F-GAME-128 (Will EE 2018 playtest: "galaxies move too rapidly")
// supersedes that rate while preserving the mechanism: a full turn
// in 3600 s (0.1 deg/s) — the slow turning of a sky. The rotation is
// rigid and realm-independent in rate, so each realm's view remains
// its own view of the same subspace geography, just moving: distance,
// zenith offset, elevation, and angular size are all preserved; only
// azimuth (and the dome centre it implies) advances.
export const GALAXY_DRIFT_RAD_PER_SEC = Math.PI * 2 / 3600; // F-GAME-128: one full turn per 3600 s (0.1 deg/s)
export function galaxyDriftAngle(tSeconds) {
  return (tSeconds || 0) * GALAXY_DRIFT_RAD_PER_SEC;
}
// One galaxy as seen from one realm at time tSeconds: galaxyView
// with its direction rotated about Y by the drift angle.
export function galaxyViewAt(g, realmId = "nova", tSeconds = 0) {
  const v = galaxyView(g, realmId);
  const a = galaxyDriftAngle(tSeconds);
  if (!a) return v;
  const c = Math.cos(a), s = Math.sin(a);
  const dx = v.direction[0] * c + v.direction[2] * s;
  const dz = -v.direction[0] * s + v.direction[2] * c;
  const dir = [dx, v.direction[1], dz];
  return {
    ...v,
    direction: dir,
    azimuth: Math.atan2(dir[2], dir[0]),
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


// F-GAME-87 (EE 1555, Will EE ~1580): Joy's procedural hum — pure core.
// She hums along in reaction to Fox's movements/actions, generated on
// the fly, coupled by TIME DELTA: his recent inter-action intervals
// set her phrase timing. No recorded hum asset, no canned loop.
export const HUM_ROOT_HZ = 293.66; // D4 — Joy's root is D
export const HUM_SCALE_SEMITONES = [0, 2, 4, 7, 9]; // D major pentatonic: D E F# A B
export const HUM_DELTA_MIN_MS = 180;
export const HUM_DELTA_MAX_MS = 900;
export const HUM_DANCE_ACTIONS = 8;
export const DANCE_CUE_CAP = 2;
export function humNoteHz(step) {
  const i = ((step % 10) + 10) % 10;
  const semi = HUM_SCALE_SEMITONES[i % 5] + 12 * Math.floor(i / 5);
  return HUM_ROOT_HZ * Math.pow(2, semi / 12);
}
export function humMedianDeltaMs(timestamps) {
  if (!timestamps || timestamps.length < 2) return 450;
  const deltas = [];
  for (let i = 1; i < timestamps.length; i++) deltas.push(timestamps[i] - timestamps[i - 1]);
  const recent = deltas.slice(-5).sort((a, b) => a - b);
  const mid = recent[Math.floor(recent.length / 2)];
  return Math.min(HUM_DELTA_MAX_MS, Math.max(HUM_DELTA_MIN_MS, mid));
}
export function humPhraseStep(timestamps, nowMs) {
  if (!timestamps || timestamps.length === 0) return { active: false, spacingMs: 450, settleMs: 900, nextNoteAtMs: 0, noteLengthMs: 360, phraseLength: 0 };
  const spacingMs = humMedianDeltaMs(timestamps);
  const settleMs = spacingMs * 2;
  const last = timestamps[timestamps.length - 1];
  const active = nowMs - last <= settleMs;
  return { active, spacingMs, settleMs, nextNoteAtMs: last + spacingMs, noteLengthMs: Math.round(spacingMs * 0.8), phraseLength: Math.min(8, Math.max(3, Math.round(2400 / spacingMs))) };
}
export function humGateAllowed(g) {
  return !!(g && g.live && g.started && !g.dead && !g.speaking && g.lastActionAtMs > 0 && (g.nowMs - g.lastActionAtMs) <= g.settleMs);
}
export function danceCueAllowed(g) {
  return !!(g && g.episodeActions >= HUM_DANCE_ACTIONS && !g.firedThisEpisode && g.sessionShown < DANCE_CUE_CAP);
}
// F-GAME-92 (EE 1611): the hum is BOUNDED. A phrase is one episode of
// accompanied action: after HUM_EPISODE_NOTE_CAP notes Joy rests for
// the rest of that episode instead of laddering on while the fox
// acts. Across a session she sings at most HUM_SESSION_NOTE_CAP
// notes in total, then rests for the session. 16 notes is a full
// ten-step ladder and half again — a normal stretch of accompanied
// play (the Hall exit, a surface roam) still hums end to end; what
// ends is the endless repeat. Session-scoped, never persisted —
// the DANCE_CUE_CAP discipline, applied to the hum itself.
export const HUM_EPISODE_NOTE_CAP = 16;
export const HUM_SESSION_NOTE_CAP = 48;
export function humBudgetAllowed(g) {
  return !!(g && !g.silenced && g.episodeNotes < HUM_EPISODE_NOTE_CAP && g.sessionNotes < HUM_SESSION_NOTE_CAP);
}
