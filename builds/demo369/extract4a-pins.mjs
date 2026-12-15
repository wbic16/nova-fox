// EXTRACT-4A (EE 4880): realms -> data tables. Engine extraction item 4,
// split 4A (realms) / 4B (roster) at design time (Will, 2026-12-15). The
// realm definitions leave world.js / game3.js as literals and live in
// realms.json, read through world.js's one seam (REALMS-LOAD) and baked by
// build3.py — the EXTRACT-1 sense-vocab / EXTRACT-3 tuning model.
// Tables moved: REALMS, ARRIVAL, HOME_PALETTE, REALM_PALETTES, SUN_TARGET,
// WEATHER_TARGET, WEATHER_ORDER, REALM_GEN, SEA_REALMS (+ isSeaRealm's
// parallel === chain, now read from SEA_REALMS) (world.js) and
// PORTAL_ORDER (game3.js). The roster tables (GUMMY_REALMS,
// PRINCE_COLD_REALMS, quest givers) are 4B's and are not touched.
//
// extract4aPins(treeUrl) runs against any tree: this tree passes
// PIN-EX4A-1..5; demo368 (literals) FAILS them by name; the guard
// PIN-EX4A-G (the realm facts the game meets, on any tree) passes on both.
//
// restoreRealms(file, text) is the named re-pin for the standing "nothing
// else moved" guards and the source reads of PORTAL_ORDER (the
// restorePartTable idiom): it puts the replaced literals back byte for
// byte. PIN-EX4A-2 proves the data equals those literals, key order
// included, so the restore cannot hide a realm change.
import { existsSync, readFileSync } from "node:fs";

export const REALMS_RESTORE = {
 "world.js": [
  [
   "// REALMS-LOAD-BEGIN (EXTRACT-4A, EE 4880): the realm definitions are\n// DATA in realms.json — the realm records, arrivals, the non-colour\n// palette magnitudes, sun targets, weather targets and order, the\n// generation records, the sea list and the realm map's portal order —\n// read through this one seam (the EXTRACT-1 / EXTRACT-3 model). Node\n// loads the file as a JSON module; build3.py bakes the same file in\n// place of the import line. Behaviour-preserving: every table below is\n// the literal that stood, value for value, key order kept. The design\n// notes that stood beside the literals ride in realms.json's notes.\nimport NF_REALMS_DATA from \"./realms.json\" with { type: \"json\" };\n// The loader fails closed: every realm is a record with a string id,\n// name and seed, a boolean open and a 9-component numeric coord; ids\n// are unique; every keyed table and every list names only realms that\n// exist. A missing table throws — no partial world is presented.\nexport function realmsLoad(data) {\n  const d = data && typeof data === \"object\" ? data : null;\n  if (!d || !Array.isArray(d.realms) || !d.realms.length) throw new Error(\"realms.json: no realms\");\n  const ids = new Set();\n  for (const r of d.realms) {\n    if (!r || typeof r.id !== \"string\" || typeof r.name !== \"string\" || typeof r.seed !== \"string\" || typeof r.open !== \"boolean\" ||\n        !Array.isArray(r.coord) || r.coord.length !== 9 || !r.coord.every((v) => Number.isFinite(v))) throw new Error(\"realms.json: a malformed realm record\");\n    if (ids.has(r.id)) throw new Error(\"realms.json: duplicate realm \" + r.id);\n    ids.add(r.id);\n  }\n  for (const t of [\"arrival\", \"palettes\", \"sunTarget\", \"weather\", \"gen\"]) {\n    if (!d[t] || typeof d[t] !== \"object\" || Array.isArray(d[t])) throw new Error(\"realms.json: the \" + t + \" table is missing\");\n    for (const k of Object.keys(d[t])) if (!ids.has(k)) throw new Error(\"realms.json: \" + t + \" names an unknown realm \" + k);\n  }\n  for (const t of [\"weatherOrder\", \"seaRealms\", \"portalOrder\"]) {\n    if (!Array.isArray(d[t])) throw new Error(\"realms.json: the \" + t + \" list is missing\");\n    for (const k of d[t]) if (!ids.has(k)) throw new Error(\"realms.json: \" + t + \" names an unknown realm \" + k);\n  }\n  if (!d.homePalette || typeof d.homePalette !== \"object\") throw new Error(\"realms.json: no homePalette\");\n  return d;\n}\nexport const NF_REALMS = realmsLoad(NF_REALMS_DATA);\n// REALMS-LOAD-END\nexport const REALMS = NF_REALMS.realms;\n",
   "export const REALMS = [\n  { id: \"nova\", name: \"Nova Prime\", seed: \"nova-prime\", open: true, coord: [1, 1, 1, 1, 1, 1, 1, 1, 1] },\n  { id: \"ashfall\", name: \"Ashfall Haven\", seed: \"ashfall-haven\", open: true, coord: [10, 10, 1, 1, 1, 1, 1, 10, 10] },\n  { id: \"ni-knight\", name: \"Ni-Knight\", seed: \"ni-knight\", open: true, coord: [10, 10, 2, 1, 1, 1, 1, 10, 10] },\n  { id: \"logos\", name: \"Logos Prime\", seed: \"logos-prime\", open: true, coord: [10, 10, 3, 1, 1, 1, 1, 10, 10] },\n  { id: \"elven\", name: \"Elven Path\", seed: \"elven-path\", open: true, coord: [10, 1, 1, 1, 2, 1, 1, 10, 1] },\n  { id: \"orchid\", name: \"Orchid Flow\", seed: \"orchid-flow\", open: true, coord: [1, 10, 1, 1, 2, 1, 1, 10, 1] },\n  { id: \"halycon\", name: \"Halycon Vector\", seed: \"halycon-vector\", open: true, coord: [2, 10, 1, 1, 2, 1, 1, 10, 1] },\n  { id: \"delta\", name: \"Delta Wood\", seed: \"delta-wood\", open: true, coord: [3, 10, 1, 1, 2, 1, 1, 10, 1] },\n  { id: \"willow\", name: \"Best Willow\", seed: \"best-willow\", open: true, coord: [90, 1, 1, 1, 1, 1, 1, 1, 1] },\n  { id: \"plain\", name: \"Plain View\", seed: \"plain-view\", open: true, coord: [3, 1, 1, 1, 1, 1, 7, 7, 7] },\n  { id: \"trust\", name: \"Trust Fall\", seed: \"trust-fall\", open: true, coord: [7, 1, 1, 1, 1, 1, 1, 1, 1] },\n  // The Workshop (EE ~1395): a realm of its own, named only by the\n  // 168 portal tune — it stands in REALMS so every enumeration that\n  // iterates the realms (route checks, the realmgen record) meets a\n  // defined realm, but it is NOT one of the eleven the realm map\n  // offers (game3's PORTAL_ORDER never names it) and it carries\n  // open: true like every realm here (the map's list, not this\n  // flag, is the map's mechanism). Its coordinate repeats its code\n  // (the Blade Guide precedent: a code's destination coordinate\n  // repeats the code); its colors do NOT derive from it — see\n  // workshopPalette, the ruled exception below.\n  { id: \"workshop\", name: \"The Workshop\", seed: \"the-workshop\", open: true, coord: [168, 168, 168, 168, 168, 168, 168, 168, 168] },\n  // The Blade Guide (F-GAME-52): a realm of its own, named only by\n  // its tune (666) — it stands in REALMS so every enumeration that\n  // iterates the realms meets a defined realm, but it is NOT one of\n  // the eleven the realm map offers (game3's PORTAL_ORDER never\n  // names it). Its coordinate repeats its code (the Workshop's own\n  // precedent, above).\n  { id: \"blade-guide\", name: \"The Blade Guide\", seed: \"blade-guide\", open: true, coord: [666, 666, 666, 666, 666, 666, 666, 666, 666] },\n  // The Jenny Codex (F-GAME-52): a realm of its own, named only by\n  // its tunes — the Call (867) and the Weave (539), the two tunes to\n  // the same ground. NOT one of the eleven the realm map offers\n  // (PORTAL_ORDER never names it). Its coordinate is the Codex\n  // scroll's own, 8.6.7/5.3.9/7.3.6, read as the realm's\n  // 9-component coordinate.\n  { id: \"jenny-codex\", name: \"The Jenny Codex\", seed: \"jenny-codex\", open: true, coord: [8, 6, 7, 5, 3, 9, 7, 3, 6] },\n];\n"
  ],
  [
   "export const ARRIVAL = NF_REALMS.arrival; // EXTRACT-4A: realms.json arrival\n",
   "export const ARRIVAL = {\n  nova: { x: 8, z: 8 }, ashfall: { x: 8, z: 8 }, \"ni-knight\": { x: 8, z: 8 },\n  logos: { x: 8, z: 8 }, elven: { x: 8, z: 8 }, orchid: { x: 8, z: 8 },\n  halycon: { x: 8, z: 8 }, delta: { x: 8, z: 8 }, willow: { x: 8, z: 8 },\n  plain: { x: 8, z: 8 }, trust: { x: 8, z: 8 }, workshop: { x: 8, z: 8 },\n  \"blade-guide\": { x: 8, z: 8 }, \"jenny-codex\": { x: 8, z: 8 },\n};\n"
  ],
  [
   "export const HOME_PALETTE = NF_REALMS.homePalette; // EXTRACT-4A: realms.json homePalette\nexport const REALM_PALETTES = NF_REALMS.palettes; // EXTRACT-4A: realms.json palettes (non-colour magnitudes)\n",
   "export const HOME_PALETTE = {\n  fogNear: 34, fogFar: 110, hemiI: 0.95, sunI: 1.6,\n};\nexport const REALM_PALETTES = {\n  ashfall: { fogNear: 26, fogFar: 88, hemiI: 0.7, sunI: 1.25 },\n  \"ni-knight\": { fogNear: 30, fogFar: 100, hemiI: 0.8, sunI: 1.35 },\n  logos: { fogNear: 32, fogFar: 105, hemiI: 0.85, sunI: 1.55 },\n  elven: { fogNear: 30, fogFar: 100, hemiI: 0.8, sunI: 1.3 },\n  orchid: { fogNear: 30, fogFar: 98, hemiI: 0.8, sunI: 1.35 },\n  halycon: { fogNear: 36, fogFar: 120, hemiI: 1.1, sunI: 1.7 },\n  delta: { fogNear: 30, fogFar: 102, hemiI: 0.85, sunI: 1.4 },\n  willow: { fogNear: 30, fogFar: 100, hemiI: 0.85, sunI: 1.45 },\n  plain: { fogNear: 32, fogFar: 108, hemiI: 0.95, sunI: 1.7 },\n  trust: { fogNear: 28, fogFar: 92, hemiI: 0.75, sunI: 1.3 },\n};\n"
  ],
  [
   "export const SUN_TARGET = NF_REALMS.sunTarget; // EXTRACT-4A: realms.json sunTarget\n",
   "export const SUN_TARGET = {\n  nova: [265, 26], ashfall: [205, 58], \"ni-knight\": [312, 38],\n  logos: [359, 55], elven: [110, 57], orchid: [165, 56],\n  halycon: [20, 26], delta: [235, 33], willow: [342, 57],\n  plain: [140, 37], trust: [75, 31],\n};\n"
  ],
  [
   "export const WEATHER_TARGET = NF_REALMS.weather; // EXTRACT-4A: realms.json weather\nconst WEATHER_ORDER = NF_REALMS.weatherOrder; // EXTRACT-4A: realms.json weatherOrder\n",
   "export const WEATHER_TARGET = {\n  nova:        { name: \"Arrival Calm\", prevailingAzDeg: 250, veerDeg: 20, strengthBase: 0.30, strengthAmp: 0.15, gustAt: 0.90, airKind: \"dust\",   airRate: 0.7, airFall: -1.0, airSize: 0.14, airOpacity: 0.75, fogDrift: 0, waterFlow: 0, waterCalm: 1 },\n  ashfall:     { name: \"Cinder Drift\", prevailingAzDeg: 205, veerDeg: 35, strengthBase: 0.62, strengthAmp: 0.28, gustAt: 0.80, airKind: \"cinder\", airRate: 1.5, airFall: -1.2, airSize: 0.16, airOpacity: 0.80, fogDrift: 3, waterFlow: 0, waterCalm: 1 },\n  \"ni-knight\": { name: \"Iron Still\",   prevailingAzDeg: 312, veerDeg: 10, strengthBase: 0.22, strengthAmp: 0.10, gustAt: 0.95, airKind: \"shard\",  airRate: 0.5, airFall: -1.8, airSize: 0.12, airOpacity: 0.70, fogDrift: 0, waterFlow: 0, waterCalm: 1 },\n  logos:       { name: \"High Clear\",   prevailingAzDeg: 0,   veerDeg: 15, strengthBase: 0.40, strengthAmp: 0.18, gustAt: 0.88, airKind: \"dust\",   airRate: 0.9, airFall: -1.0, airSize: 0.14, airOpacity: 0.70, fogDrift: 1, waterFlow: 0, waterCalm: 1 },\n  elven:       { name: \"Pollen Fall\",  prevailingAzDeg: 110, veerDeg: 25, strengthBase: 0.35, strengthAmp: 0.20, gustAt: 0.90, airKind: \"pollen\", airRate: 0.8, airFall: 0,    airSize: 0.18, airOpacity: 0.80, fogDrift: 2, waterFlow: 0, waterCalm: 1 },\n  orchid:      { name: \"Spore Mist\",   prevailingAzDeg: 165, veerDeg: 20, strengthBase: 0.28, strengthAmp: 0.14, gustAt: 0.92, airKind: \"spore\",  airRate: 0.6, airFall: 0,    airSize: 0.20, airOpacity: 0.85, fogDrift: 5, waterFlow: 0, waterCalm: 1 },\n  halycon:     { name: \"Vector Gale\",  prevailingAzDeg: 35,  veerDeg: 30, strengthBase: 0.70, strengthAmp: 0.25, gustAt: 0.82, airKind: \"dust\",   airRate: 1.8, airFall: -1.0, airSize: 0.14, airOpacity: 0.75, fogDrift: 2, waterFlow: 0, waterCalm: 1 },\n  delta:       { name: \"River Wind\",   prevailingAzDeg: 235, veerDeg: 25, strengthBase: 0.48, strengthAmp: 0.22, gustAt: 0.85, airKind: \"leaf\",   airRate: 1.0, airFall: -0.7, airSize: 0.17, airOpacity: 0.80, fogDrift: 3, waterFlow: 1.0, waterCalm: 0.5 },\n  willow:      { name: \"Willow Breath\", prevailingAzDeg: 342, veerDeg: 40, strengthBase: 0.38, strengthAmp: 0.24, gustAt: 0.87, airKind: \"leaf\",  airRate: 0.9, airFall: 0,    airSize: 0.17, airOpacity: 0.80, fogDrift: 2, waterFlow: 0, waterCalm: 1 },\n  plain:       { name: \"Plain Dust\",   prevailingAzDeg: 140, veerDeg: 30, strengthBase: 0.55, strengthAmp: 0.25, gustAt: 0.84, airKind: \"dust\",   airRate: 1.3, airFall: -1.0, airSize: 0.15, airOpacity: 0.75, fogDrift: 1, waterFlow: 0, waterCalm: 1 },\n  trust:       { name: \"Red Still\",    prevailingAzDeg: 75,  veerDeg: 12, strengthBase: 0.25, strengthAmp: 0.12, gustAt: 0.93, airKind: \"dust\",   airRate: 0.6, airFall: -0.6, airSize: 0.13, airOpacity: 0.70, fogDrift: 0, waterFlow: 0, waterCalm: 1 },\n};\nconst WEATHER_ORDER = [\"nova\", \"ashfall\", \"ni-knight\", \"logos\", \"elven\", \"orchid\", \"halycon\", \"delta\", \"willow\", \"plain\", \"trust\"];\n"
  ],
  [
   "export const REALM_GEN = NF_REALMS.gen; // EXTRACT-4A: realms.json gen (P-5 records; notes in the file)\n",
   "export const REALM_GEN = {\n  nova:      { mode: \"roll\",    base: 11, amp: 7,   amp2: 2.5, s1: 18, s2: 5, density: 0.011, trunk: 3, canopy: \"oak\",    mix: \"meadow\", lushT: 0.62, dryT: 0.66 },\n  ashfall:   { mode: \"ridge\",   base: 9,  amp: 13,  amp2: 3,   s1: 18, s2: 5, density: 0.004, trunk: 3, canopy: \"none\",   mix: \"strata\", strataPeriod: 11 },\n  \"ni-knight\": { mode: \"terrace\", base: 12, amp: 9, amp2: 2,   s1: 22, s2: 6, step: 3, density: 0.006, trunk: 0, canopy: \"pillar\", mix: \"flags\" },\n  logos:     { mode: \"terrace\", base: 11, amp: 8,  amp2: 2,   s1: 30, s2: 8, step: 2, density: 0.004, trunk: 3, canopy: \"none\", mix: \"sand\" },\n  elven:     { mode: \"roll\",    base: 11, amp: 6,  amp2: 2.5, s1: 16, s2: 5, density: 0.02,  trunk: 4, canopy: \"oak\",    mix: \"meadow\", lushT: 0.45, dryT: 0.66 },\n  orchid:    { mode: \"roll\",    base: 11, amp: 3,  amp2: 1.5, s1: 20, s2: 6, density: 0.005, trunk: 3, canopy: \"oak\",    mix: \"meadow\", lushT: 0.75, dryT: 0.66 },\n  halycon:   { mode: \"roll\",    base: 12, amp: 2,  amp2: 1,   s1: 34, s2: 10, density: 0,     trunk: 3, canopy: \"none\",   mix: \"pale\" },\n  delta:     { mode: \"channel\", base: 11, amp: 6,  amp2: 2.5, s1: 18, s2: 5, density: 0.009, trunk: 3, canopy: \"oak\",    mix: \"meadow\", lushT: 0.62, dryT: 0.66 },\n  willow:    { mode: \"roll\",    base: 11, amp: 8,  amp2: 3,   s1: 20, s2: 6, density: 0.011, trunk: 4, canopy: \"willow\", mix: \"meadow\", lushT: 0.55, dryT: 0.66 },\n  plain:     { mode: \"roll\",    base: 12, amp: 1.2, amp2: 0.6, s1: 40, s2: 12, density: 0.003, trunk: 3, canopy: \"oak\",   mix: \"meadow\", lushT: 0.62, dryT: 0.80 },\n  trust:     { mode: \"ridge\",   base: 8,  amp: 17,  amp2: 3.5, s1: 16, s2: 5, density: 0.004, trunk: 3, canopy: \"none\",   mix: \"strata\", strataPeriod: 9 },\n  // The Workshop (EE ~1395): FLAT by record — amp/amp2 are 0, so the\n  // roll formula yields one level floor (base) at every column; no\n  // density, no canopy. baseBlockAt's workshop branch supplies the\n  // single material; genChunk's guards keep every feature pass out.\n  workshop:  { mode: \"roll\",    base: 14, amp: 0,   amp2: 0,   s1: 18, s2: 5, density: 0,     trunk: 0, canopy: \"none\",   mix: \"flat\" },\n  // The Blade Guide (F-GAME-52): stepped, symmetric ground\n  // (terrace, the family's stepped measures), bare — no canopy, no\n  // tree density. Its population guards stand at the monster-seed\n  // and muffin sites below.\n  \"blade-guide\": { mode: \"terrace\", base: 12, amp: 9, amp2: 2, s1: 22, s2: 6, step: 3, density: 0, trunk: 0, canopy: \"none\", mix: \"flags\" },\n  // The Jenny Codex (F-GAME-52): woven, stepped ground (terrace)\n  // under its own seed — a meadow-canopied terrace in the family's\n  // range; the world's general law populates it (it sleeps and\n  // wakes, not a steward's audience).\n  \"jenny-codex\": { mode: \"terrace\", base: 11, amp: 8, amp2: 2, s1: 24, s2: 7, step: 2, density: 0.005, trunk: 3, canopy: \"oak\", mix: \"meadow\", lushT: 0.58, dryT: 0.66 },\n};\n"
  ],
  [
   "export const SEA_REALMS = NF_REALMS.seaRealms; // EE 3454 SEAS-IN-EVERY-REALM (named extension): seas in every realm — 12 of 14; workshop and blade-guide stay dry by their own records\n",
   "export const SEA_REALMS = [\"delta\", \"willow\", \"halycon\", \"nova\", \"ashfall\", \"ni-knight\", \"logos\", \"elven\", \"orchid\", \"plain\", \"trust\", \"jenny-codex\"]; // EE 3454 SEAS-IN-EVERY-REALM (named extension): seas in every realm — 12 of 14; workshop and blade-guide stay dry by their own records\n"
  ],
  [
   "  return SEA_REALMS.indexOf(realmId) >= 0; // EXTRACT-4A (EE 4880): the sea list's one home (realms.json seaRealms) — the EE 3454 parallel === chain retired; strict equality, the same answer for any id\n",
   "  return realmId === \"delta\" || realmId === \"willow\" || realmId === \"halycon\" || realmId === \"nova\" || realmId === \"ashfall\" || realmId === \"ni-knight\" || realmId === \"logos\" || realmId === \"elven\" || realmId === \"orchid\" || realmId === \"plain\" || realmId === \"trust\" || realmId === \"jenny-codex\"; // EE 3454: extended in parallel with SEA_REALMS above — the two literals must agree (asserted in test3.mjs PIN-WATER-SEA-SET)\n"
  ]
 ],
 "game3.js": [
  [
   "const PORTAL_ORDER = NF_REALMS.portalOrder; // EXTRACT-4A: realms.json portalOrder (world.js REALMS-LOAD)\n",
   "const PORTAL_ORDER = [\"trust\", \"ashfall\", \"logos\", \"willow\", \"elven\", \"delta\",\n  \"halycon\", \"ni-knight\", \"orchid\", \"plain\", \"nova\"];\n"
  ]
 ],
 "build3.py": [
  [
   "# EXTRACT-4A (EE 4880): the realm definitions are data in realms.json,\n# loaded at world.js's one seam (REALMS-LOAD). Node reads it as a JSON\n# module; the bundle carries the same file baked in place of that import\n# line (the SHIPLOG / EXTRACT-1 / EXTRACT-3 idiom), parsed fail-closed.\n_REALMS_IMPORT = 'import NF_REALMS_DATA from \"./realms.json\" with { type: \"json\" };'\nassert world.count(_REALMS_IMPORT) == 1, \"world.js must carry the realms load seam exactly once\"\n_realms = json.loads(read(\"realms.json\"))\nassert isinstance(_realms.get(\"realms\"), list) and _realms[\"realms\"], \"realms.json: no realms\"\nworld = world.replace(_REALMS_IMPORT, \"const NF_REALMS_DATA = \" +\n                      json.dumps(_realms, ensure_ascii=False, separators=(\",\", \":\")) + \";\")\nprint(f\"realms: {len(_realms['realms'])} realms baked from realms.json\")\n",
   ""
  ]
 ]
};

export function restoreRealms(file, text) {
  const pairs = REALMS_RESTORE[file];
  if (!pairs || typeof text !== "string") return text;
  let t = text;
  for (const [now, was] of pairs) {
    if (t.split(now).length !== 2) return text; // not this item's tree (or drifted): measure as-is
    t = t.replace(now, () => was);
  }
  return t;
}

// [world export / game3 const, realms.json table, literal opener, closer]
export const REALMS_MOVED = [
  ["world.js", "REALMS", "realms", "export const REALMS = [", "\n];"],
  ["world.js", "ARRIVAL", "arrival", "export const ARRIVAL = {", "\n};"],
  ["world.js", "HOME_PALETTE", "homePalette", "export const HOME_PALETTE = {", "\n};"],
  ["world.js", "REALM_PALETTES", "palettes", "export const REALM_PALETTES = {", "\n};"],
  ["world.js", "SUN_TARGET", "sunTarget", "export const SUN_TARGET = {", "\n};"],
  ["world.js", "WEATHER_TARGET", "weather", "export const WEATHER_TARGET = {", "\n};"],
  ["world.js", "WEATHER_ORDER", "weatherOrder", "const WEATHER_ORDER = [", "];"],
  ["world.js", "REALM_GEN", "gen", "export const REALM_GEN = {", "\n};"],
  ["world.js", "SEA_REALMS", "seaRealms", "export const SEA_REALMS = [", "];"],
  ["game3.js", "PORTAL_ORDER", "portalOrder", "const PORTAL_ORDER = [", "];"],
];
const literalOf = (src, open, close) => {
  const i = src.indexOf(open); if (i < 0) return null;
  const j = src.indexOf(close, i); if (j < 0) return null;
  return new Function("return (" + src.slice(i + open.length - 1, j + close.length - 1) + ");")();
};
const constLine = (src, name) => { const m = new RegExp("^(?:export )?const " + name + " = ([^;\\n]+);", "m").exec(src); return m ? m[1] : null; };
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);

export async function extract4aPins(treeUrl) {
  const out = [];
  const pin = (name, ok, extra = "") => out.push([name, !!ok, String(extra)]);
  const rd = (f) => readFileSync(new URL(f, treeUrl), "utf8");
  const W = await import(new URL("world.js", treeUrl).href);
  const src = { "world.js": rd("world.js"), "game3.js": rd("game3.js") };
  const was = { "world.js": restoreRealms("world.js", src["world.js"]), "game3.js": restoreRealms("game3.js", src["game3.js"]) };
  const dataUrl = new URL("realms.json", treeUrl);
  let data = null;
  try { data = existsSync(dataUrl) ? JSON.parse(readFileSync(dataUrl, "utf8")) : null; } catch (e) { data = null; }
  const R = W.NF_REALMS;
  // The tree's own PORTAL_ORDER, evaluated from its game3.js line.
  const portalOrder = (() => { try { const e = constLine(src["game3.js"], "PORTAL_ORDER"); return e && !e.startsWith("[") ? new Function("NF_REALMS", "return (" + e + ");")(R) : literalOf(src["game3.js"], "const PORTAL_ORDER = [", "];"); } catch (e) { return null; } })();
  const weatherOrder = (() => { try { const e = constLine(src["world.js"], "WEATHER_ORDER"); return e && !e.startsWith("[") ? new Function("NF_REALMS", "return (" + e + ");")(R) : literalOf(src["world.js"], "const WEATHER_ORDER = [", "];"); } catch (e) { return null; } })();
  const live = { REALMS: W.REALMS, ARRIVAL: W.ARRIVAL, HOME_PALETTE: W.HOME_PALETTE, REALM_PALETTES: W.REALM_PALETTES, SUN_TARGET: W.SUN_TARGET,
    WEATHER_TARGET: W.WEATHER_TARGET, WEATHER_ORDER: weatherOrder, REALM_GEN: W.REALM_GEN, SEA_REALMS: W.SEA_REALMS, PORTAL_ORDER: portalOrder };

  // 1. the data file and the one seam.
  let ok1 = false, n1 = "";
  try {
    const seam = src["world.js"].split('import NF_REALMS_DATA from "./realms.json" with { type: "json" };').length === 2;
    const loaded = typeof W.realmsLoad === "function" && !!R && same(W.realmsLoad(JSON.parse(JSON.stringify(data))), R);
    const isLoaded = REALMS_MOVED.every(([, name, table]) => live[name] === R[table]);
    ok1 = !!data && seam && loaded && isLoaded;
    n1 = `data=${!!data} seam=${seam} loaded=${loaded} tablesAreLoaded=${isLoaded}`;
  } catch (e) { n1 = String(e && e.message || e); }
  pin("PIN-EX4A-1: realms.json is the realm data — world.js carries the one load seam (REALMS-LOAD: the JSON-module import of ./realms.json, exactly once), NF_REALMS is realmsLoad of that file, and REALMS / ARRIVAL / HOME_PALETTE / REALM_PALETTES / SUN_TARGET / WEATHER_TARGET / WEATHER_ORDER / REALM_GEN / SEA_REALMS (world.js) and PORTAL_ORDER (game3.js, executed) ARE the loaded tables", ok1, n1);

  // 2. every table equals the literal it replaced (key order included),
  // and the consumers answer from it for every realm and unknown ids.
  let ok2 = false, n2 = "";
  try {
    const bad = [];
    if (!R) bad.push("no NF_REALMS: the tables are not loaded from data");
    for (const [f, name, , open, close] of REALMS_MOVED) {
      const lit = literalOf(was[f], open, close);
      if (lit == null) { bad.push(name + ":no literal"); continue; }
      if (!same(lit, live[name]) || (R && live[name] !== R[REALMS_MOVED.find((x) => x[1] === name)[2]])) bad.push(name);
    }
    const lit = (name) => { const r = REALMS_MOVED.find((x) => x[1] === name); return literalOf(was[r[0]], r[3], r[4]); };
    const L = { REALMS: lit("REALMS"), GEN: lit("REALM_GEN"), PAL: lit("REALM_PALETTES"), HOME: lit("HOME_PALETTE"), SUN: lit("SUN_TARGET"), WX: lit("WEATHER_TARGET"), WO: lit("WEATHER_ORDER") };
    const ids = [...L.REALMS.map((r) => r.id), "nope", ""];
    for (const id of ids) {
      const r = L.REALMS.find((x) => x.id === id);
      if (!same(W.realmById(id), r)) bad.push("realmById(" + id + ")");
      if (!same(W.realmCoord(id), r ? [...r.coord] : null)) bad.push("realmCoord(" + id + ")");
      if (!same(W.realmGenParams(id), L.GEN[id] || L.GEN.nova)) bad.push("realmGenParams(" + id + ")");
      const pal = W.derivedPaletteFor(id), nc = L.PAL[id] || L.HOME;
      if (pal.fogNear !== nc.fogNear || pal.fogFar !== nc.fogFar || pal.hemiI !== nc.hemiI || pal.sunI !== nc.sunI) bad.push("derivedPaletteFor(" + id + ")");
      const sd = W.sunDirFor(id);
      if (L.SUN[id] && (sd.azimuthDeg !== L.SUN[id][0] || sd.elevationDeg !== L.SUN[id][1])) bad.push("sunDirFor(" + id + ")");
      const wx = W.weatherFor(id);
      if (L.WX[id]) {
        const i = Math.max(0, L.WO.indexOf(id));
        if (wx.prevailingAzDeg !== L.WX[id].prevailingAzDeg || wx.name !== L.WX[id].name || wx.phaseA !== Math.round((i * 1.71 + 0.4) * 1000) / 1000) bad.push("weatherFor(" + id + ")");
      }
    }
    // isSeaRealm: the retired EE 3454 === chain, evaluated from the
    // restored source, answers exactly as the data-backed predicate.
    const chainM = /^  return (realmId === "delta" \|\| [^;\n]+);/m.exec(was["world.js"]);
    const chain = chainM ? new Function("realmId", "return (" + chainM[1] + ");") : null;
    if (!chain) bad.push("isSeaRealm: no literal chain");
    else for (const id of [...ids, null, undefined, 3, "Delta"]) if (W.isSeaRealm(id) !== chain(id)) bad.push("isSeaRealm(" + String(id) + ")");
    ok2 = bad.length === 0;
    n2 = bad.join(", ");
  } catch (e) { n2 = String(e && e.message || e); }
  pin("PIN-EX4A-2 (behaviour-preserving): the tables are loaded from data AND every moved table deep-equals the literal it replaced, key order included (14 realm records, 14 arrivals, home + 10 palette magnitudes, 11 sun targets, 11 weather targets and their order, 14 generation records, the 12-realm sea list, the 11-portal map order); and for every realm plus unknown ids realmById / realmCoord / realmGenParams / derivedPaletteFor's magnitudes / sunDirFor's pinned angles / weatherFor's targets and phase answer from those literals, and isSeaRealm (now SEA_REALMS-backed) answers as the retired EE 3454 === chain for every id, null, a number and a wrong-case name", ok2, n2);

  // 3. the literals left the source.
  let ok3 = false;
  try {
    ok3 = REALMS_MOVED.every(([f, name, table]) => constLine(src[f], name) === "NF_REALMS." + table) &&
      REALMS_MOVED.every(([f, , , open]) => !src[f].includes(open)) &&
      src["world.js"].split("./realms.json").length === 2 && !src["game3.js"].includes("realms.json\")");
  } catch (e) { ok3 = false; }
  pin("PIN-EX4A-3: the literals left the source — each moved table reads NF_REALMS.<table> and no realm literal opener remains in world.js or game3.js; realms.json is read nowhere but the one seam", ok3);

  // 4. the bundle carries exactly the tree's file.
  let ok4 = false;
  try {
    const mod = rd("_built_module3.mjs"), at = mod.indexOf("const NF_REALMS_DATA = ");
    const line = at >= 0 ? mod.slice(at + 23, mod.indexOf(";\n", at)) : "";
    ok4 = at >= 0 && mod.split("const NF_REALMS_DATA = ").length === 2 && !mod.includes("import NF_REALMS_DATA") &&
      same(JSON.parse(line), data) && mod.indexOf("const NF_REALMS = realmsLoad(NF_REALMS_DATA);") > at &&
      mod.indexOf("const REALMS = NF_REALMS.realms;") > at && mod.indexOf("const PORTAL_ORDER = NF_REALMS.portalOrder;") > at &&
      rd("build3.py").includes('json.loads(read("realms.json"))');
  } catch (e) { ok4 = false; }
  pin("PIN-EX4A-4: build3.py bakes realms.json in place of the seam's import line (fail-closed) — the built module carries NF_REALMS_DATA exactly once, equal to the tree's file, ahead of the loader, of REALMS and of game3.js's PORTAL_ORDER, and no import line survives into the bundle", ok4);

  // 5. the loader fails closed.
  let ok5 = false;
  try {
    const throws = (d) => { try { W.realmsLoad(d); return false; } catch (e) { return true; } };
    const mut = (fn) => { const d = JSON.parse(JSON.stringify(data)); fn(d); return d; };
    ok5 = throws(null) && throws({}) && throws(mut((d) => { d.realms[1].id = "nova"; })) && throws(mut((d) => { d.realms[0].coord = [1, 1]; })) &&
      throws(mut((d) => { d.gen.atlantis = d.gen.nova; })) && throws(mut((d) => { delete d.weather; })) && throws(mut((d) => { d.portalOrder.push("atlantis"); })) &&
      throws(mut((d) => { d.realms[0].open = "yes"; })) && !throws(JSON.parse(JSON.stringify(data)));
  } catch (e) { ok5 = false; }
  pin("PIN-EX4A-5: the loader fails closed — no realms, a duplicate id, a coord that is not 9 numbers, a non-boolean open, a missing table, or a table / list naming an unknown realm throws; the tree's file loads", ok5);

  // G. guard: the realm facts the game meets, on any tree.
  let okG = false, nG = "";
  try {
    okG = W.REALMS.length === 14 && W.realmById("workshop").coord[0] === 168 && W.realmById("jenny-codex").coord.join(".") === "8.6.7.5.3.9.7.3.6" &&
      Array.isArray(portalOrder) && portalOrder.length === 11 && portalOrder[0] === "trust" && portalOrder[10] === "nova" &&
      !portalOrder.some((id) => id === "workshop" || id === "blade-guide" || id === "jenny-codex") &&
      W.weatherFor("halycon").prevailingAzDeg === 35 && W.realmGenParams("trust").strataPeriod === 9 && W.realmGenParams("nope") === W.REALM_GEN.nova &&
      W.SEA_REALMS.includes("delta") && !W.SEA_REALMS.includes("workshop") && !W.SEA_REALMS.includes("blade-guide") && W.ARRIVAL["blade-guide"].x === 8 && W.derivedPaletteFor("halycon").fogFar === 120;
    nG = `realms=${W.REALMS.length} portals=${portalOrder && portalOrder.length} seas=${W.SEA_REALMS.length}`;
  } catch (e) { nG = String(e && e.message || e); }
  pin("PIN-EX4A-G (GUARD): the realm facts the game meets stand on any tree — 14 realms, the Workshop at 168 and the Codex at 8.6.7/5.3.9/7.3.6, an 11-portal map from Trust Fall to Nova that never names the Workshop, the Blade Guide or the Codex, Halycon's 35-degree prevailing wind, Trust Fall's strata period 9, unknown ids falling back to Nova's generation record, Delta a sea realm and neither the Workshop nor the Blade Guide (demo368 predates EE 3454's widening, so the count is not guarded), the Blade Guide's arrival at 8, Halycon's fogFar 120", okG, nG);
  return out;
}
