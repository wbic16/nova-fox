// EXTRACT-1 (EE 4872): the sense vocabularies -> data files. Engine
// extraction step 1 (ENGINE-EXTRACTION item 1): Grok 1a (touch -> sound),
// GROK-1B (smell -> color) and GROK-1C (taste -> shape) leave the source
// as tables and live in sense-vocab.json, loaded through world.js's one
// seam (SENSE-VOCAB-LOAD) and baked by build3.py in the bundle.
//
// extract1Pins(treeUrl) runs against any tree: this tree passes
// PIN-EX1-1..5; the demo368 baseline (tables still literal) FAILS them by
// name; the guard PIN-EX1-G (every resolver's answer for the anchor keys,
// the fox's null included) passes on both.
//
// restoreSenseVocab(file, text) is the named re-pin for the standing
// "nothing else moved" guards (the ROW-14-TI restorePartTable idiom): it
// puts back, byte for byte, the table literals this item replaced, so a
// guard that hashes world.js / game3.js / build3.py measures the pre-item
// file. PIN-EX1-2 proves those literals equal the data file, key for key,
// so the restore cannot hide a vocabulary change.
import { existsSync, readFileSync } from "node:fs";

export const SENSE_VOCAB_RESTORE = {
 "world.js": [
  [
   "// SENSE-VOCAB-LOAD-BEGIN (EXTRACT-1, EE 4872): the three sense\n// vocabularies (Grok 1a touch -> sound, GROK-1B smell -> color, GROK-1C\n// taste -> shape) are DATA in sense-vocab.json; this is their one load\n// seam. Node loads the file as a JSON module; build3.py bakes the same\n// file in place of the import line (the SHIPLOG.md bake idiom), so the\n// Full and Lite bundles carry exactly the tree's file. The engine keeps\n// the machinery (senseVocabLoad, the resolvers); the vocabularies are\n// data. Behavior-preserving: every table below is the table that stood.\nimport SENSE_VOCAB_DATA from \"./sense-vocab.json\" with { type: \"json\" };\n// SENSE-VOCAB-LOAD-END\n// The loader: fail-closed on a missing vocabulary; GROK-1B anchors ride\n// the file as \"#rrggbb\" and resolve to the numbers the halo/UI code\n// reads; GROK-1C's BEAST family names its classes as monster:<kind> for\n// every monsterKinds entry. Absent keys stay absent (scentClassFor(\"fox\")\n// is null because the fox has no 1b class — that null is the data).\nexport function senseVocabLoad(data) {\n  const d = data && typeof data === \"object\" ? data : null;\n  for (const v of [\"touch\", \"smell\", \"taste\"]) if (!d || !d[v] || typeof d[v] !== \"object\") throw new Error(\"sense-vocab.json: the \" + v + \" vocabulary is missing\");\n  const t = d.touch, sm = d.smell, ta = d.taste;\n  const classes = {};\n  for (const id of Object.keys(sm.classes)) {\n    const c = sm.classes[id], m = /^#([0-9a-f]{6})$/i.exec(String(c.hex));\n    if (!m) throw new Error(\"sense-vocab.json: \" + id + \" has no #rrggbb anchor\");\n    classes[id] = { ...c, hue: c.hue.slice(), hex: parseInt(m[1], 16) };\n  }\n  const families = {};\n  for (const f of Object.keys(ta.families)) {\n    const fam = ta.families[f];\n    families[f] = { ...fam, classes: fam.classes === \"monster:<monsterKinds>\" ? ta.monsterKinds.map((k) => \"monster:\" + k) : fam.classes.slice() };\n  }\n  return {\n    touch: { materials: t.materials, actions: t.actions, kindMaterial: t.kindMaterial, blockMaterial: t.blockMaterial },\n    smell: { classes, kindClass: sm.kindClass, blockClass: sm.blockClass, surfaceClass: sm.surfaceClass },\n    taste: { monsterKinds: ta.monsterKinds.slice(), silhouetteKeys: ta.silhouetteKeys, families },\n  };\n}\nexport const SENSE_VOCAB = senseVocabLoad(SENSE_VOCAB_DATA);\n// GROK-1B's four tables, as they stood (M3, EE 2869), now read from the\n// data file: the ten resting classes + S-DANGER (state overlay only, no\n// pad); the kind, block and surface rows. The block rows reuse the Q2\n// impact map block for block (sense-vocab.json touch.blockMaterial), so\n// touch and smell agree on what a block is.\nexport const SCENT_CLASSES = SENSE_VOCAB.smell.classes;\nexport const SCENT_KIND_CLASS = SENSE_VOCAB.smell.kindClass;\nexport const SCENT_BLOCK_CLASS = SENSE_VOCAB.smell.blockClass;\nexport const SCENT_SURFACE_CLASS = SENSE_VOCAB.smell.surfaceClass;\n",
   "export const SCENT_CLASSES = {\n  \"S-EMBER\":   { hex: 0xff5a00, hue: [21, 21],   degree: 0, pad: 0 },\n  \"S-EARTH\":   { hex: 0xa18264, hue: [30, 30],   degree: 1, pad: 1 },\n  \"S-METAL\":   { hex: 0xffa726, hue: [33, 36],   degree: 2, pad: 2 },\n  \"S-STONE\":   { hex: 0xd9a441, hue: [39, 45],   degree: 3, pad: 3 },\n  \"S-ROT\":     { hex: 0xd8d8c8, hue: [60, 60],   degree: 4, pad: 4 },\n  \"S-GROWTH\":  { hex: 0x7fae5a, hue: [83, 94],   degree: 5, pad: 5 },\n  \"S-COLD\":    { hex: 0xc8d4e0, hue: [180, 210], degree: 6, pad: 6 },\n  \"S-WATER\":   { hex: 0x6888e8, hue: [225, 225], degree: 7, pad: 7 }, // WATER's class (EE 3044): the sea and Delta's river are its source — the slot kept as ruled\n  \"S-GLIMMER\": { hex: 0xb8a0ff, hue: [255, 255], degree: 8, pad: 8 },\n  \"S-SWEET\":   { hex: 0xf0b8d8, hue: [326, 336], degree: 9, pad: 9 },\n  \"S-DANGER\":  { hex: 0xff2418, hue: [3, 3], state: true, pad: null }, // state overlay only: hue + pulse, no pad\n};\nexport const SCENT_KIND_CLASS = {\n  husk: \"S-EMBER\",\n  bouncer: \"S-METAL\", guardian: \"S-METAL\",\n  mesa: \"S-STONE\", bracehold: \"S-STONE\", reach: \"S-STONE\", pillar: \"S-STONE\",\n  pale: \"S-ROT\",\n  moss: \"S-GROWTH\", thicket: \"S-GROWTH\", undercut: \"S-GROWTH\", withe: \"S-GROWTH\",\n  flicker: \"S-COLD\", stratum: \"S-COLD\", wisp: \"S-COLD\",\n  smallone: \"S-GLIMMER\",\n  bloom: \"S-SWEET\", surface: \"S-SWEET\",\n};\n// The block rows reuse the Q2 impact map block for block (game3.js\n// IMPACT_BLOCK_MATERIAL), so touch and smell agree on what a block is.\nexport const SCENT_BLOCK_CLASS = {\n  STONE: \"S-STONE\", BRICK: \"S-STONE\", BASALT: \"S-STONE\", DEEPSTONE: \"S-STONE\", BEDROCK: \"S-STONE\",\n  SHALE: \"S-STONE\", REDROCK: \"S-STONE\", SCAR: \"S-STONE\", VAULT: \"S-STONE\",\n  DIRT: \"S-EARTH\", SANDSTONE: \"S-EARTH\", ASH: \"S-EARTH\",\n  GRASS: \"S-GROWTH\", MOSS: \"S-GROWTH\", LEAF: \"S-GROWTH\", WOOD: \"S-GROWTH\",\n  GLASS: \"S-COLD\", CRYSTAL: \"S-GLIMMER\", EMBER: \"S-EMBER\",\n  WATER: \"S-WATER\", // WATER (EE 3044): a named material, not a voxel id — the sea and the river\n};\n// Non-monster surfaces the vocabulary names: rift, its frame and the\n// bore are \"small bright magic\" (S-GLIMMER); a collectible is the same\n// line (DERIVED, row 12); coin/credit are the metal purse (S-METAL).\nexport const SCENT_SURFACE_CLASS = {\n  rift: \"S-GLIMMER\", frame: \"S-GLIMMER\", bore: \"S-GLIMMER\", collectible: \"S-GLIMMER\",\n  coin: \"S-METAL\", credit: \"S-METAL\",\n};\n"
  ]
 ],
 "game3.js": [
  [
   "// EXTRACT-1 (EE 4872): the vocabulary is DATA — sense-vocab.json's touch\n// section, read through the one load seam (world.js SENSE-VOCAB-LOAD).\n// M1-M8 as Q2 shipped them; M9 water (Grok 1a T-WATER) unpitched — Q2's\n// pitch boundary stands, Grok's pitch-wobble is not carried (a recorded\n// deliberate deviation). A8 step / A9 break / A10 hold are M4's DERIVED\n// envelopes (Grok 1a E-STEP / E-BREAK / E-HOLD).\nconst IMPACT_MATERIALS = SENSE_VOCAB.touch.materials;\nconst IMPACT_ACTIONS = SENSE_VOCAB.touch.actions;\n",
   "const IMPACT_MATERIALS = {\n  M1: { name: \"flesh\",   filterType: \"lowpass\",  baseFreq: 240,  bodyHz: 92,  noiseShare: 0.85, toneType: \"sine\",     lowBody: 0.9,  brightnessBase: 0.10, brightnessSpan: 0.35, pitched: false },\n  M2: { name: \"wood\",    filterType: \"bandpass\", baseFreq: 640,  bodyHz: 176, noiseShare: 0.55, toneType: \"triangle\", lowBody: 0.6,  brightnessBase: 0.20, brightnessSpan: 0.45, pitched: false },\n  M3: { name: \"stone\",   filterType: \"bandpass\", baseFreq: 980,  bodyHz: 118, noiseShare: 0.65, toneType: \"sawtooth\", lowBody: 0.7,  brightnessBase: 0.30, brightnessSpan: 0.50, pitched: false },\n  M4: { name: \"metal\",   filterType: \"highpass\", baseFreq: 2100, bodyHz: 392, noiseShare: 0.35, toneType: \"triangle\", lowBody: 0.25, brightnessBase: 0.55, brightnessSpan: 0.40, pitched: true },\n  M5: { name: \"glass\",   filterType: \"highpass\", baseFreq: 2600, bodyHz: 520, noiseShare: 0.45, toneType: \"sine\",     lowBody: 0.15, brightnessBase: 0.60, brightnessSpan: 0.35, pitched: false },\n  M6: { name: \"earth\",   filterType: \"lowpass\",  baseFreq: 380,  bodyHz: 74,  noiseShare: 0.95, toneType: \"sine\",     lowBody: 0.8,  brightnessBase: 0.08, brightnessSpan: 0.30, pitched: false },\n  M7: { name: \"melt\",    filterType: \"bandpass\", baseFreq: 520,  bodyHz: 64,  noiseShare: 1.0,  toneType: \"sine\",     lowBody: 0.5,  brightnessBase: 0.15, brightnessSpan: 0.40, pitched: false },\n  M8: { name: \"glimmer\", filterType: \"bandpass\", baseFreq: 1750, bodyHz: 660, noiseShare: 0.30, toneType: \"sine\",     lowBody: 0.2,  brightnessBase: 0.65, brightnessSpan: 0.30, pitched: true },\n  // M4 (EE 2869) DERIVED: M9 water (Grok 1a T-WATER) — unpitched (Q2's pitch boundary stands; Grok's pitch-wobble is not carried, a recorded deliberate deviation).\n  M9: { name: \"water\",   filterType: \"bandpass\", baseFreq: 900,  bodyHz: 300, noiseShare: 1.0,  toneType: \"sine\",     lowBody: 0.4,  brightnessBase: 0.25, brightnessSpan: 0.45, pitched: false },\n};\nconst IMPACT_ACTIONS = {\n  A1: { name: \"strike\",    attack: 0.004, decay: 0.12, body: 0.30 },\n  A2: { name: \"hitTaken\",  attack: 0.009, decay: 0.24, body: 0.58 },\n  A3: { name: \"recoil\",    attack: 0.005, decay: 0.10, body: 0.42 },\n  A4: { name: \"placement\", attack: 0.006, decay: 0.09, body: 0.50 },\n  A5: { name: \"landing\",   attack: 0.007, decay: 0.20, body: 0.85 },\n  A6: { name: \"melt\",      attack: 0.120, decay: 1.20, body: 0.35 },\n  A7: { name: \"pickup\",    attack: 0.003, decay: 0.06, body: 0.18 },\n  // M4 (EE 2869) DERIVED envelopes (Grok 1a E-STEP / E-BREAK / E-HOLD), parameters from the design's neighbours.\n  A8: { name: \"step\",      attack: 0.005, decay: 0.05, body: 0.15 },\n  A9: { name: \"break\",     attack: 0.004, decay: 0.30, body: 0.40, tail: true },\n  A10: { name: \"hold\",     attack: 0.050, decay: 0.40, body: 0.50, sustained: true },\n};\n"
  ],
  [
   "const IMPACT_KIND_MATERIAL = SENSE_VOCAB.touch.kindMaterial; // EXTRACT-1: data (sense-vocab.json touch.kindMaterial)\n",
   "const IMPACT_KIND_MATERIAL = {\n  bouncer: \"M4\", stratum: \"M3\", pillar: \"M3\", mesa: \"M3\",\n  moss: \"M6\", thicket: \"M6\", bloom: \"M1\",\n};\n"
  ],
  [
   "// WATER (EE 3044): water's Q2 entry is M9 — the sea and the river resolve there.\nconst IMPACT_BLOCK_MATERIAL = SENSE_VOCAB.touch.blockMaterial; // EXTRACT-1: data (sense-vocab.json touch.blockMaterial)\n",
   "const IMPACT_BLOCK_MATERIAL = {\n  WOOD: \"M2\", LEAF: \"M2\",\n  STONE: \"M3\", BRICK: \"M3\", BASALT: \"M3\", DEEPSTONE: \"M3\", BEDROCK: \"M3\",\n  SHALE: \"M3\", REDROCK: \"M3\", SCAR: \"M3\", VAULT: \"M3\",\n  GLASS: \"M5\",\n  GRASS: \"M6\", DIRT: \"M6\", MOSS: \"M6\", ASH: \"M6\", SANDSTONE: \"M6\",\n  CRYSTAL: \"M8\", EMBER: \"M7\",\n  WATER: \"M9\", // WATER (EE 3044): water's Q2 entry — M9 as M4 shipped it (Grok 1a T-WATER, unpitched); the sea and the river resolve here\n};\n"
  ],
  [
   "const Q4_MONSTER_KINDS = SENSE_VOCAB.taste.monsterKinds; // EXTRACT-1: data (sense-vocab.json taste.monsterKinds)\n",
   "const Q4_MONSTER_KINDS = [\"guardian\", \"surface\", \"husk\", \"bracehold\", \"flicker\", \"undercut\", \"stratum\", \"thicket\", \"withe\", \"bloom\", \"reach\", \"pale\", \"pillar\", \"mesa\", \"moss\", \"bouncer\", \"smallone\", \"wisp\"];\n"
  ],
  [
   "const M6_SILHOUETTE_KEYS = SENSE_VOCAB.taste.silhouetteKeys; // GROK-1C's 18 keys, verbatim — EXTRACT-1: data (sense-vocab.json taste.silhouetteKeys)\n",
   "const M6_SILHOUETTE_KEYS = { // GROK-1C's 18 keys, verbatim — each from its branch's own header\n  guardian: \"bulk, belly, peg leg, fills a door\",\n  surface: \"round belly, small ears\",\n  husk: \"near-black, ember seams, ×1.3\",\n  bracehold: \"squat, wide, on a terrace plinth\",\n  flicker: \"round ears, jointed hands, tail chain\",\n  undercut: \"long, low, sunk, scored flank\",\n  stratum: \"stacked bands\",\n  thicket: \"close vertical strokes\",\n  withe: \"hanging strands\",\n  bloom: \"open petal planes\",\n  reach: \"long, low, level, leading end\",\n  pale: \"flat, spread, dust planes\",\n  pillar: \"tall, narrow, capital slab\",\n  mesa: \"low, wide, flat-topped cap\",\n  moss: \"low mat of slabs\",\n  bouncer: \"long, striped, spring hindquarters\",\n  smallone: \"smallest body, ×0.6\",\n  wisp: \"pale plastic brick\",\n};\n"
  ],
  [
   "const M6_FAMILIES = SENSE_VOCAB.taste.families; // EXTRACT-1: data (sense-vocab.json taste.families; BEAST = monster:<kind> per monsterKinds)\n",
   "const M6_FAMILIES = {\n  ROUND: { taste: \"give, heal, carry\", articulation: \"legato\", classes: [\"muffin\", \"gummy\", \"joy\", \"flux\", \"heart-piece\", \"ee-pill\"] },\n  POINTED: { taste: \"harm, reach, speed\", articulation: \"staccato\", classes: [\"lance\", \"sword\", \"swift\", \"bright\"] },\n  ANGULAR: { taste: \"hold, guard, measure\", articulation: \"syncopated\", classes: [\"ward\", \"block\", \"credit\"] },\n  FIGURE: { taste: \"a person\", articulation: null, classes: [\"collect\", \"giver\"] },\n  BEAST: { taste: \"a thing that hunts\", articulation: \"signature\", classes: Q4_MONSTER_KINDS.map((k) => \"monster:\" + k) },\n};\n"
  ]
 ],
 "build3.py": [
  [
   "# EXTRACT-1 (EE 4872): the sense vocabularies (Grok 1a / GROK-1B /\n# GROK-1C) are data in sense-vocab.json, loaded at world.js's one seam\n# (SENSE-VOCAB-LOAD). Node reads the file as a JSON module; the bundle\n# carries the same file baked in place of that import line (the SHIPLOG\n# idiom), parsed fail-closed: no file, no vocabulary, no build.\n_SENSE_IMPORT = 'import SENSE_VOCAB_DATA from \"./sense-vocab.json\" with { type: \"json\" };'\nassert world.count(_SENSE_IMPORT) == 1, \"world.js must carry the sense-vocab load seam exactly once\"\n_sense_vocab = json.loads(read(\"sense-vocab.json\"))\nfor _v in (\"touch\", \"smell\", \"taste\"):\n    assert isinstance(_sense_vocab.get(_v), dict), f\"sense-vocab.json: the {_v} vocabulary is missing\"\nworld = world.replace(_SENSE_IMPORT, \"const SENSE_VOCAB_DATA = \" +\n                      json.dumps(_sense_vocab, ensure_ascii=False, separators=(\",\", \":\")) + \";\")\nprint(\"sense vocab: touch/smell/taste baked from sense-vocab.json\")\n",
   ""
  ]
 ]
};

export function restoreSenseVocab(file, text) {
  const pairs = SENSE_VOCAB_RESTORE[file];
  if (!pairs || typeof text !== "string") return text;
  let t = text;
  for (const [now, was] of pairs) {
    if (t.split(now).length !== 2) return text; // not this item's tree (or drifted): measure as-is
    t = t.replace(now, () => was);
  }
  return t;
}

const hasOwn = (o, k) => Object.prototype.hasOwnProperty.call(o, k);
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);

// The tables as they stood (the replaced literals, evaluated).
export function goldenSenseVocab() {
  const w = SENSE_VOCAB_RESTORE["world.js"][0][1].replace(/^export /gm, "");
  const g = SENSE_VOCAB_RESTORE["game3.js"].map((p) => p[1]).join("\n");
  const W = new Function(w + "; return { SCENT_CLASSES, SCENT_KIND_CLASS, SCENT_BLOCK_CLASS, SCENT_SURFACE_CLASS };")();
  const G = new Function(g + "; return { IMPACT_MATERIALS, IMPACT_ACTIONS, IMPACT_KIND_MATERIAL, IMPACT_BLOCK_MATERIAL, Q4_MONSTER_KINDS, M6_SILHOUETTE_KEYS, M6_FAMILIES };")();
  return { ...W, ...G };
}

const slice = (s, a, b) => { const i = s.indexOf(a); if (i < 0) return ""; const j = s.indexOf(b, i + a.length); return j < 0 ? "" : s.slice(i, j); };

// The subject tree's sense runtime: world.js imported, game3.js's touch
// and shape blocks evaluated with the subject's own SENSE_VOCAB (absent on
// a pre-item tree, whose blocks still carry literals).
async function subject(treeUrl) {
  const W = await import(new URL("world.js", treeUrl).href);
  const g = readFileSync(new URL("game3.js", treeUrl), "utf8");
  const SV = W.SENSE_VOCAB;
  const SEMIS = [0, 2, 4, 7, 9];
  const whistle = (i) => 784 * Math.pow(2, SEMIS[((i % 5) + 5) % 5] / 12);
  let T = null, S = null;
  try {
    T = new Function("SENSE_VOCAB", "WHISTLE_SEMITONES", "whistleNoteHz",
      slice(g, "// Q2-IMPACT-BEGIN", "// M4-ASSIGN-BEGIN") + "; return { IMPACT_MATERIALS, IMPACT_ACTIONS, IMPACT_KIND_MATERIAL, IMPACT_BLOCK_MATERIAL, materialForKind, materialForBlockName, impactRecipe };")(SV, SEMIS, whistle);
  } catch (e) { T = null; }
  try {
    S = new Function("SENSE_VOCAB", slice(g, "const Q4_MUFFIN_SCALE", "// The family motif (1a's hook") + "; return { Q4_MONSTER_KINDS, M6_SILHOUETTE_KEYS, M6_FAMILIES, m6FamilyOf, shapeRecipe };")(SV);
  } catch (e) { S = null; }
  return { W, g, T, S, SV };
}

export async function extract1Pins(treeUrl) {
  const out = [];
  const pin = (name, ok, extra = "") => out.push([name, !!ok, extra]);
  const dataUrl = new URL("sense-vocab.json", treeUrl);
  let data = null;
  try { data = existsSync(dataUrl) ? JSON.parse(readFileSync(dataUrl, "utf8")) : null; } catch (e) { data = null; }
  const { W, g, T, S, SV } = await subject(treeUrl);
  const w = readFileSync(new URL("world.js", treeUrl), "utf8");
  const G = goldenSenseVocab();

  // 1. the data file and the one load seam.
  pin("PIN-EX1-1: sense-vocab.json is the tree's sense data — touch, smell and taste vocabularies parse from the file; world.js carries the one load seam (SENSE-VOCAB-LOAD: the JSON-module import of ./sense-vocab.json, exactly once) and SENSE_VOCAB is senseVocabLoad of that file; game3.js's tables and world.js's GROK-1B tables ARE the loaded objects",
    !!data && ["touch", "smell", "taste"].every((v) => data[v] && typeof data[v] === "object") &&
    w.split('import SENSE_VOCAB_DATA from "./sense-vocab.json" with { type: "json" };').length === 2 &&
    typeof W.senseVocabLoad === "function" && !!SV && same(W.senseVocabLoad(data), SV) &&
    W.SCENT_CLASSES === SV.smell.classes && W.SCENT_KIND_CLASS === SV.smell.kindClass && W.SCENT_BLOCK_CLASS === SV.smell.blockClass && W.SCENT_SURFACE_CLASS === SV.smell.surfaceClass &&
    !!T && T.IMPACT_MATERIALS === SV.touch.materials && T.IMPACT_ACTIONS === SV.touch.actions && T.IMPACT_KIND_MATERIAL === SV.touch.kindMaterial && T.IMPACT_BLOCK_MATERIAL === SV.touch.blockMaterial &&
    !!S && S.Q4_MONSTER_KINDS === SV.taste.monsterKinds && S.M6_SILHOUETTE_KEYS === SV.taste.silhouetteKeys && S.M6_FAMILIES === SV.taste.families);

  // 2. behaviour-preserving: every table equals the literal that stood, and
  // every lookup answers as it did, for every key and the null cases.
  let parity = false, why = "";
  try {
    const tabEq = same(W.SCENT_CLASSES, G.SCENT_CLASSES) && same(W.SCENT_KIND_CLASS, G.SCENT_KIND_CLASS) && same(W.SCENT_BLOCK_CLASS, G.SCENT_BLOCK_CLASS) && same(W.SCENT_SURFACE_CLASS, G.SCENT_SURFACE_CLASS) &&
      same(T.IMPACT_MATERIALS, G.IMPACT_MATERIALS) && same(T.IMPACT_ACTIONS, G.IMPACT_ACTIONS) && same(T.IMPACT_KIND_MATERIAL, G.IMPACT_KIND_MATERIAL) && same(T.IMPACT_BLOCK_MATERIAL, G.IMPACT_BLOCK_MATERIAL) &&
      same(S.Q4_MONSTER_KINDS, G.Q4_MONSTER_KINDS) && same(S.M6_SILHOUETTE_KEYS, G.M6_SILHOUETTE_KEYS) && same(S.M6_FAMILIES, G.M6_FAMILIES);
    if (!tabEq) why = "a table differs from the literal that stood";
    const nulls = ["fox", "player", "joy", "", null, undefined, 7, "constructor", "toString", "__proto__", "UNKNOWN"];
    const kinds = [...Object.keys(G.SCENT_KIND_CLASS), ...Object.keys(G.IMPACT_KIND_MATERIAL), ...G.Q4_MONSTER_KINDS, ...nulls];
    const blocks = [...Object.keys(G.SCENT_BLOCK_CLASS), ...Object.keys(G.IMPACT_BLOCK_MATERIAL), ...nulls];
    const surfaces = [...Object.keys(G.SCENT_SURFACE_CLASS), ...nulls];
    const gk = (o, k) => (typeof k === "string" && hasOwn(o, k) ? o[k] : null);
    let lookEq = true;
    for (const k of kinds) {
      if (W.scentClassFor(k) !== gk(G.SCENT_KIND_CLASS, k)) { lookEq = false; why = "scentClassFor(" + String(k) + ")"; }
      if (T.materialForKind(k) !== (typeof k === "string" && k && hasOwn(G.IMPACT_KIND_MATERIAL, k) ? G.IMPACT_KIND_MATERIAL[k] : "M1")) { lookEq = false; why = "materialForKind(" + String(k) + ")"; }
    }
    for (const b of blocks) {
      if (W.scentClassForBlock(b) !== gk(G.SCENT_BLOCK_CLASS, b)) { lookEq = false; why = "scentClassForBlock(" + String(b) + ")"; }
      if (T.materialForBlockName(b) !== (typeof b === "string" && b && hasOwn(G.IMPACT_BLOCK_MATERIAL, b) ? G.IMPACT_BLOCK_MATERIAL[b] : "M6")) { lookEq = false; why = "materialForBlockName(" + String(b) + ")"; }
    }
    for (const s of surfaces) if (W.scentSurfaceClass(s) !== gk(G.SCENT_SURFACE_CLASS, s)) { lookEq = false; why = "scentSurfaceClass(" + String(s) + ")"; }
    for (const m of [...Object.keys(G.IMPACT_MATERIALS), "M0", "M10"]) for (const a of [...Object.keys(G.IMPACT_ACTIONS), "A0", "A11"]) {
      const r = T.impactRecipe(m, a, 0.6, { hits: 2, fallHeight: 2, pitchIndex: 3 });
      const want = hasOwn(G.IMPACT_MATERIALS, m) && hasOwn(G.IMPACT_ACTIONS, a);
      if (want ? !(r && r.name === G.IMPACT_MATERIALS[m].name && r.actionName === G.IMPACT_ACTIONS[a].name && r.bodyHz === G.IMPACT_MATERIALS[m].bodyHz && r.attack === G.IMPACT_ACTIONS[a].attack) : r !== null) { lookEq = false; why = "impactRecipe(" + m + "," + a + ")"; }
    }
    const classes = [...G.M6_FAMILIES.ROUND.classes, ...G.M6_FAMILIES.POINTED.classes, ...G.M6_FAMILIES.ANGULAR.classes, "collect", "giver", "figure", "player-form", "collect:a", "giver:b",
      ...G.Q4_MONSTER_KINDS.map((k) => "monster:" + k), "monster:fox", "fox", "", null];
    for (const c of classes) {
      const fam = typeof c !== "string" || !c ? null : c.indexOf("monster:") === 0 ? (G.Q4_MONSTER_KINDS.indexOf(c.slice(8)) >= 0 ? "BEAST" : null)
        : (c.indexOf("collect:") === 0 || c.indexOf("giver:") === 0 || c === "figure") ? "FIGURE"
        : (["ROUND", "POINTED", "ANGULAR", "FIGURE"].find((f) => G.M6_FAMILIES[f].classes.indexOf(c) >= 0) || null);
      if (S.m6FamilyOf(c) !== fam) { lookEq = false; why = "m6FamilyOf(" + String(c) + ")"; }
      if (c === "ward") continue; // ward's SPLIT reads the held charge (m6WardSplitOf, outside the vocabulary)
      const r = S.shapeRecipe(c, {});
      if (typeof c === "string" && c.indexOf("monster:") === 0) {
        const k = c.slice(8);
        if (hasOwn(G.M6_SILHOUETTE_KEYS, k) ? !(r && r.family === "BEAST" && r.silhouetteKey === G.M6_SILHOUETTE_KEYS[k]) : r !== null) { lookEq = false; why = "shapeRecipe(" + c + ")"; }
      }
    }
    for (const f of Object.keys(G.M6_FAMILIES)) for (const c of G.M6_FAMILIES[f].classes) if (S.m6FamilyOf(c) !== f) { lookEq = false; why = "family of " + c; }
    if (S.m6FamilyOf("player-form") !== null || W.scentClassFor("fox") !== null) { lookEq = false; why = "a null case moved"; }
    parity = tabEq && lookEq;
  } catch (e) { parity = false; why = String(e && e.message || e); }
  pin("PIN-EX1-2 (behaviour-preserving): every loaded table deep-equals the literal it replaced (GROK-1B's 11 classes incl. S-DANGER state/no pad, kind/block/surface rows; 1a's M1-M9, A1-A10, kind and block materials; 1c's 18 monster kinds, silhouette keys and five families), and every resolver answers as before for every key and the null cases — scentClassFor('fox') stays null (the fox has no 1b class), unknown kinds/blocks fall to M1/M6, unknown material/action recipes stay null",
    !!SV && !!T && !!S && parity, parity ? "" : why);

  // 3. the tables left the source: one seam, no literal tables.
  pin("PIN-EX1-3: the vocabularies are data, not source — game3.js holds no IMPACT_MATERIALS / IMPACT_ACTIONS / IMPACT_KIND_MATERIAL / IMPACT_BLOCK_MATERIAL / Q4_MONSTER_KINDS / M6_SILHOUETTE_KEYS / M6_FAMILIES literal (each reads SENSE_VOCAB), world.js holds no SCENT_CLASSES / SCENT_KIND_CLASS / SCENT_BLOCK_CLASS / SCENT_SURFACE_CLASS literal, and sense-vocab.json is read nowhere but the one seam",
    !/const (IMPACT_MATERIALS|IMPACT_ACTIONS|IMPACT_KIND_MATERIAL|IMPACT_BLOCK_MATERIAL|M6_SILHOUETTE_KEYS|M6_FAMILIES) = \{|const Q4_MONSTER_KINDS = \[/.test(g) &&
    ["IMPACT_MATERIALS = SENSE_VOCAB.touch.materials;", "IMPACT_ACTIONS = SENSE_VOCAB.touch.actions;", "IMPACT_KIND_MATERIAL = SENSE_VOCAB.touch.kindMaterial;", "IMPACT_BLOCK_MATERIAL = SENSE_VOCAB.touch.blockMaterial;",
      "Q4_MONSTER_KINDS = SENSE_VOCAB.taste.monsterKinds;", "M6_SILHOUETTE_KEYS = SENSE_VOCAB.taste.silhouetteKeys;", "M6_FAMILIES = SENSE_VOCAB.taste.families;"].every((l) => g.split(l).length === 2) &&
    !/export const SCENT_(CLASSES|KIND_CLASS|BLOCK_CLASS|SURFACE_CLASS) = \{/.test(w) && !g.includes("sense-vocab.json\")") && w.split("./sense-vocab.json").length === 2);

  // 4. the bundle carries exactly the tree's file.
  let bundleOk = false;
  try {
    const mod = readFileSync(new URL("_built_module3.mjs", treeUrl), "utf8");
    const at = mod.indexOf("const SENSE_VOCAB_DATA = ");
    const line = at >= 0 ? mod.slice(at + 25, mod.indexOf(";\n", at)) : "";
    bundleOk = at >= 0 && mod.split("const SENSE_VOCAB_DATA = ").length === 2 && !mod.includes("import SENSE_VOCAB_DATA") &&
      !!data && same(JSON.parse(line), data) && mod.indexOf("const SENSE_VOCAB = senseVocabLoad(SENSE_VOCAB_DATA);") > at &&
      mod.indexOf("const IMPACT_MATERIALS = SENSE_VOCAB.touch.materials;") > at;
    const bp = readFileSync(new URL("build3.py", treeUrl), "utf8");
    bundleOk = bundleOk && bp.includes('json.loads(read("sense-vocab.json"))');
  } catch (e) { bundleOk = false; }
  pin("PIN-EX1-4: build3.py bakes sense-vocab.json in place of the seam's import line (fail-closed parse) — the built module carries SENSE_VOCAB_DATA exactly once, equal to the tree's file, ahead of senseVocabLoad and of game3.js's first read, and no import line survives into the bundle",
    bundleOk);

  // 5. the loader fails closed.
  let closed = false;
  try {
    const throws = (d) => { try { W.senseVocabLoad(d); return false; } catch (e) { return true; } };
    const bad = JSON.parse(JSON.stringify(data)); bad.smell.classes["S-EMBER"].hex = "ff5a00";
    const miss = JSON.parse(JSON.stringify(data)); delete miss.taste;
    closed = throws(null) && throws({}) && throws(miss) && throws(bad) && !throws(data);
  } catch (e) { closed = false; }
  pin("PIN-EX1-5: the loader fails closed — no data, a missing vocabulary, or a class anchor not written #rrggbb throws (no partial vocabulary is ever presented as the real thing); the tree's file loads",
    typeof (W && W.senseVocabLoad) === "function" && closed);

  // G. guard: the vocabularies the player meets, on any tree.
  let guard = false;
  try {
    guard = W.scentClassFor("fox") === null && W.scentClassFor("bouncer") === "S-METAL" &&
      W.SCENT_CLASSES["S-GLIMMER"].hex === 0xb8a0ff && W.SCENT_CLASSES["S-DANGER"].state === true && W.SCENT_CLASSES["S-DANGER"].pad === null &&
      W.scentClassForBlock("CRYSTAL") === "S-GLIMMER" && W.scentSurfaceClass("coin") === "S-METAL" &&
      T.materialForBlockName("CRYSTAL") === "M8" && T.materialForBlockName("WATER") === "M9" && T.materialForKind("fox") === "M1" &&
      T.impactRecipe("M8", "A7", 0.3, {}).name === "glimmer" && T.impactRecipe("M1", "A11", 0.5) === null &&
      S.m6FamilyOf("joy") === "ROUND" && S.m6FamilyOf("credit") === "ANGULAR" && S.m6FamilyOf("monster:smallone") === "BEAST" && S.m6FamilyOf("player-form") === null &&
      S.shapeRecipe("monster:wisp").silhouetteKey === "pale plastic brick" && Object.keys(S.M6_FAMILIES).join() === "ROUND,POINTED,ANGULAR,FIGURE,BEAST";
  } catch (e) { guard = false; }
  pin("PIN-EX1-G (GUARD): the vocabularies the player meets stand — the fox's 1b null, the Bouncer's S-METAL, S-GLIMMER #b8a0ff, S-DANGER a state with no pad, CRYSTAL = S-GLIMMER/M8, WATER = M9, the A7 glimmer pickup, an unknown action null, Joy ROUND, credit ANGULAR, the Small One BEAST, player-form outside the families, the wisp's 1c key, the five families in order", guard);
  return out;
}
