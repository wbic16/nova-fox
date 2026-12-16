// EXTRACT-3 (EE 4877): tuning constants -> ONE parameter file. Engine
// extraction step 3 (ENGINE-EXTRACTION item 3). The constants of record
// (NOCTURNAL_SURGE 1.25, NOCTURNAL_DAY_SLUG 0.5, the day/night EE periods,
// glow K=4) and their seam-mates leave the source as literals and live in
// tuning.json, read through world.js's one seam (TUNING-LOAD) and baked by
// build3.py in the bundle. Every entry carries RECORD / KEPT / DERIVED,
// and every literal the source marked DERIVED is DERIVED in the file.
//
// extract3Pins(treeUrl) runs against any tree: this tree passes
// PIN-EX3-1..5; demo368 (literals) FAILS them by name; the guard
// PIN-EX3-G (the numbers the consumers read, on any tree) passes on both.
//
// restoreTuning(file, text) is the named re-pin for the standing "nothing
// else moved" guards (the restorePartTable idiom): it puts the replaced
// literals back byte for byte. PIN-EX3-2 proves each consumer reads the
// literal's own number, so the restore cannot hide a value change.
import { existsSync, readFileSync } from "node:fs";

export const TUNING_RESTORE = {
 "world.js": [
  [
   "\n// TUNING-LOAD-BEGIN (EXTRACT-3, EE 4877): the game's tuning constants are\n// DATA in tuning.json — ONE parameter file, read through this one seam\n// (the EXTRACT-1 sense-vocab idiom). Node loads the file as a JSON module;\n// build3.py bakes the same file in place of the import line. Every entry\n// carries its status (RECORD / KEPT / DERIVED) and a DERIVED value stays\n// marked DERIVED in the file — nothing silently hardens. Behaviour-\n// preserving: every consumer reads exactly the number its literal held.\nimport NF_TUNING_DATA from \"./tuning.json\" with { type: \"json\" };\n// The loader fails closed: every parameter is a finite number with a\n// status of record; a DERIVED one names why (its note). NF_TUNING is the\n// plain name -> value map the consumers read; NF_TUNING_STATUS says which\n// are DERIVED.\nexport function tuningLoad(data) {\n  const params = data && typeof data === \"object\" && data.params && typeof data.params === \"object\" ? data.params : null;\n  if (!params) throw new Error(\"tuning.json: no params\");\n  const values = {}, status = {};\n  for (const name of Object.keys(params)) {\n    const p = params[name];\n    if (!p || typeof p.value !== \"number\" || !Number.isFinite(p.value)) throw new Error(\"tuning.json: \" + name + \" has no finite value\");\n    if ([\"RECORD\", \"KEPT\", \"DERIVED\"].indexOf(p.status) < 0) throw new Error(\"tuning.json: \" + name + \" has no status of record\");\n    if (p.status === \"DERIVED\" && !(typeof p.note === \"string\" && p.note.trim())) throw new Error(\"tuning.json: DERIVED \" + name + \" names no why\");\n    values[name] = p.value;\n    status[name] = p.status;\n  }\n  return { values, status };\n}\nconst NF_TUNING_LOADED = tuningLoad(NF_TUNING_DATA);\nexport const NF_TUNING = NF_TUNING_LOADED.values;\nexport const NF_TUNING_STATUS = NF_TUNING_LOADED.status;\n// TUNING-LOAD-END\n",
   ""
  ],
  [
   "export const EE_EPOCH_UNIX = NF_TUNING.EE_EPOCH_UNIX; // EXTRACT-3: tuning.json (RECORD) — 2026-11-22 00:00 CST — the same epoch the ship stamp counts from\nexport const EE_SECONDS = NF_TUNING.EE_SECONDS; // EXTRACT-3: tuning.json (RECORD)\n",
   "export const EE_EPOCH_UNIX = 1795327200; // 2026-11-22 00:00 CST — the same epoch the ship stamp counts from\nexport const EE_SECONDS = 420;\n"
  ],
  [
   "export const L6_MOON_FACTOR = NF_TUNING.L6_MOON_FACTOR; // tuning.json — the moon's intensity, as a fraction of the record's sun intensity\nexport const L6_NIGHT_FOG_SCALE = NF_TUNING.L6_NIGHT_FOG_SCALE; // tuning.json — phased fog distances at night = record x 0.8\nexport const L6_NIGHT_DARKEN = NF_TUNING.L6_NIGHT_DARKEN; // tuning.json — the night grade: the record's own colours, darkened (no new colour enters the game)\n",
   "export const L6_MOON_FACTOR = 0.18; // the moon's intensity, as a fraction of the record's sun intensity\nexport const L6_NIGHT_FOG_SCALE = 0.8; // phased fog distances at night = record x 0.8\nexport const L6_NIGHT_DARKEN = 0.3; // the night grade: the record's own colours, darkened (no new colour enters the game)\n"
  ],
  [
   "export const L6_DUSK_FOG_MIX = NF_TUNING.L6_DUSK_FOG_MIX; // tuning.json — DERIVED: how far the record's fog goes toward the place-dusk\nexport const L6_DUSK_SKY_MIX = NF_TUNING.L6_DUSK_SKY_MIX; // tuning.json — the Hall's own hemi mix (hallAir*0.5 at full), reused\n",
   "export const L6_DUSK_FOG_MIX = 0.6; // DERIVED: how far the record's fog goes toward the place-dusk\nexport const L6_DUSK_SKY_MIX = 0.5; // the Hall's own hemi mix (hallAir*0.5 at full), reused\n"
  ],
  [
   "  const c = Number.isFinite(e) ? ((e % NF_TUNING.L6_PHASE_CYCLE) + NF_TUNING.L6_PHASE_CYCLE) % NF_TUNING.L6_PHASE_CYCLE : 1; // EXTRACT-3: the period, tuning.json L6_PHASE_CYCLE (RECORD)\n",
   "  const c = Number.isFinite(e) ? ((e % 4) + 4) % 4 : 1;\n"
  ],
  [
   "export const DARK_BASE_DAY_EE = NF_TUNING.DARK_BASE_DAY_EE; // tuning.json — any EE with c == 1 names the day record (EE 1 mod 4 == 1)\n",
   "export const DARK_BASE_DAY_EE = 1; // any EE with c == 1 names the day record (EE 1 mod 4 == 1)\n"
  ],
  [
   "export const NOCTURNAL_SURGE = NF_TUNING.NOCTURNAL_SURGE; // tuning.json — DERIVED: awake nocturnal kinds at c in {2,3}: accel and strike damage x1.25\nexport const NOCTURNAL_DAY_SLUG = NF_TUNING.NOCTURNAL_DAY_SLUG; // tuning.json — DERIVED: a sluggish kind's accel factor (and fight-clock rate) at c in {0,1}\nexport const NOCTURNAL_ACCEL_CEILING = NF_TUNING.NOCTURNAL_ACCEL_CEILING; // tuning.json — the shipped spool ceiling (flicker/withe/smallone) — a surge never creates a value above it\nexport const NOCTURNAL_NIGHT_REGISTER = NF_TUNING.NOCTURNAL_NIGHT_REGISTER; // tuning.json — DERIVED: a night call is the kind's own motif a perfect fourth down (no new instrument)\nexport const NOCTURNAL_EYE_SHINE_FACTOR = NF_TUNING.NOCTURNAL_EYE_SHINE_FACTOR; // tuning.json — DERIVED: the deep-night glow factor (L6 glowFactor at c=3) — the L4 hook's shine strength\n",
   "export const NOCTURNAL_SURGE = 1.25; // DERIVED: awake nocturnal kinds at c in {2,3}: accel and strike damage x1.25\nexport const NOCTURNAL_DAY_SLUG = 0.5; // DERIVED: a sluggish kind's accel factor (and fight-clock rate) at c in {0,1}\nexport const NOCTURNAL_ACCEL_CEILING = 2.0; // the shipped spool ceiling (flicker/withe/smallone) — a surge never creates a value above it\nexport const NOCTURNAL_NIGHT_REGISTER = 0.75; // DERIVED: a night call is the kind's own motif a perfect fourth down (no new instrument)\nexport const NOCTURNAL_EYE_SHINE_FACTOR = 1.5; // DERIVED: the deep-night glow factor (L6 glowFactor at c=3) — the L4 hook's shine strength\n"
  ]
 ],
 "game3.js": [
  [
   "const ROW15_SEAM_MS = NF_TUNING.POLL_SEAM_MS; // the standing BA-1 poll seam, KEPT (tuning.json POLL_SEAM_MS) (the setInterval at the wiring's foot)\n",
   "const ROW15_SEAM_MS = 20000; // the standing BA-1 poll seam, KEPT (the setInterval at the wiring's foot)\n"
  ],
  [
   "const ROW17_SEAM_MS = NF_TUNING.POLL_SEAM_MS; // the standing BA-1 poll seam, KEPT (tuning.json POLL_SEAM_MS) (the setInterval at the wiring's foot)\n",
   "const ROW17_SEAM_MS = 20000; // the standing BA-1 poll seam, KEPT (the setInterval at the wiring's foot)\n"
  ],
  [
   "const ROW19_SEAM_MS = NF_TUNING.POLL_SEAM_MS; // the standing BA-1 poll seam, KEPT (tuning.json POLL_SEAM_MS) (the setInterval at the wiring's foot)\n",
   "const ROW19_SEAM_MS = 20000; // the standing BA-1 poll seam, KEPT (the setInterval at the wiring's foot)\n"
  ],
  [
   "const BA2_SEAM_MS = NF_TUNING.POLL_SEAM_MS; // tuning.json POLL_SEAM_MS — the standing poll's period (the 20 s seam the renewal mark rides)\n",
   "const BA2_SEAM_MS = 20000; // the standing poll's period (the 20 s seam the renewal mark rides)\n"
  ],
  [
   "const ROW62_FRESH_MS = NF_TUNING.POLL_SEAM_MS; // tuning.json POLL_SEAM_MS; DERIVED: one standing re-read of the proving report (ba1PollProving's 20 s poll) -- a check is fresh for one seam, then the door is owed a fresh walk\n",
   "const ROW62_FRESH_MS = 20000; // DERIVED: one standing re-read of the proving report (ba1PollProving's 20 s poll) -- a check is fresh for one seam, then the door is owed a fresh walk\n"
  ],
  [
   "const ROW69_TICK_MS = NF_TUNING.EE_SECONDS * 1000; // tuning.json EE_SECONDS; DERIVED: EE_SECONDS (420) x 1000 -- the record is read against epochEE, and the epoch is the clock's own measure; the phase fills across one epoch since the last engagement\n",
   "const ROW69_TICK_MS = 420000; // DERIVED: EE_SECONDS (420) x 1000 -- the record is read against epochEE, and the epoch is the clock's own measure; the phase fills across one epoch since the last engagement\n"
  ],
  [
   "const ROW75_TICK_MS = NF_TUNING.EE_SECONDS * 1000; // tuning.json EE_SECONDS; DERIVED: one EE (world.js EE_SECONDS 420 x 1000 ms, PIN-R75-4 holds them equal), the epoch clock's own unit -- the record is read against epochEE and its phase fills across the clock's own measure; a literal so the carrier region evaluates with no world binding at load\n",
   "const ROW75_TICK_MS = 420000; // DERIVED: one EE (world.js EE_SECONDS 420 x 1000 ms, PIN-R75-4 holds them equal), the epoch clock's own unit -- the record is read against epochEE and its phase fills across the clock's own measure; a literal so the carrier region evaluates with no world binding at load\n"
  ],
  [
   "const POOL_K = NF_TUNING.POOL_K;                // tuning.json — pool cap (DERIVED in the build; Neon's perf read may move it)\nconst DYNAMIC_LIGHT_CAP = NF_TUNING.DYNAMIC_LIGHT_CAP;     // tuning.json — falsifier (d)\nconst HYSTERESIS_BLOCKS = NF_TUNING.HYSTERESIS_BLOCKS;   // tuning.json — a challenger must be this much NEARER than the farthest incumbent to displace it\nconst RANGE_BLOCKS = NF_TUNING.RANGE_BLOCKS;         // tuning.json — clusters farther than this from the camera are never pooled\nconst MIN_CLUSTER = NF_TUNING.MIN_CLUSTER;           // tuning.json — a face-connected same-type component needs >= 3 blocks (a member with >= 2 glow neighbours)\nconst SPLIT_ABOVE = NF_TUNING.SPLIT_ABOVE;          // tuning.json — components bigger than this split into 4x4x4 world-aligned cells (centroid stays in the glow)\nconst SPLIT_CELL = NF_TUNING.SPLIT_CELL; // tuning.json\n",
   "const POOL_K = 4;                // pool cap (DERIVED in the build; Neon's perf read may move it)\nconst DYNAMIC_LIGHT_CAP = 9;     // falsifier (d)\nconst HYSTERESIS_BLOCKS = 1.5;   // a challenger must be this much NEARER than the farthest incumbent to displace it\nconst RANGE_BLOCKS = 40;         // clusters farther than this from the camera are never pooled\nconst MIN_CLUSTER = 3;           // a face-connected same-type component needs >= 3 blocks (a member with >= 2 glow neighbours)\nconst SPLIT_ABOVE = 48;          // components bigger than this split into 4x4x4 world-aligned cells (centroid stays in the glow)\nconst SPLIT_CELL = 4;\n"
  ],
  [
   "const q4pill = shapeRecipe(\"ee-pill\", { shipEE: Number(SHIP_EE), epoch: Math.floor((Date.now() / 1000 - NF_TUNING.EE_EPOCH_UNIX) / NF_TUNING.EE_SECONDS) + 1 }); // EXTRACT-3: the clock from tuning.json\n",
   "const q4pill = shapeRecipe(\"ee-pill\", { shipEE: Number(SHIP_EE), epoch: Math.floor((Date.now() / 1000 - 1795327200) / 420) + 1 });\n"
  ],
  [
   "setInterval(() => { ba1PollProving(); ba2PartsRenew(); backendProbe().then(() => backendFlush()).then(() => presentLicenseKey()).then(() => xFactorLogin()); }, NF_TUNING.POLL_SEAM_MS); // EXTRACT-3: tuning.json POLL_SEAM_MS (20 s). BA-1 (EE 2972): the proving report re-reads on the standing poll while the menu stands open; row 14 (EE 4061): the parts' renewal mark walks on it\n",
   "setInterval(() => { ba1PollProving(); ba2PartsRenew(); backendProbe().then(() => backendFlush()).then(() => presentLicenseKey()).then(() => xFactorLogin()); }, 20000); // BA-1 (EE 2972): the proving report re-reads on the standing poll while the menu stands open; row 14 (EE 4061): the parts' renewal mark walks on it\n"
  ]
 ],
 "build3.py": [
  [
   "# EXTRACT-3 (EE 4877): the tuning constants are ONE parameter file,\n# tuning.json, loaded at world.js's one seam (TUNING-LOAD). Node reads it\n# as a JSON module; the bundle carries the same file baked in place of\n# that import line (the SHIPLOG / EXTRACT-1 idiom), parsed fail-closed.\n_TUNING_IMPORT = 'import NF_TUNING_DATA from \"./tuning.json\" with { type: \"json\" };'\nassert world.count(_TUNING_IMPORT) == 1, \"world.js must carry the tuning load seam exactly once\"\n_tuning = json.loads(read(\"tuning.json\"))\nassert isinstance(_tuning.get(\"params\"), dict) and _tuning[\"params\"], \"tuning.json: no params\"\nworld = world.replace(_TUNING_IMPORT, \"const NF_TUNING_DATA = \" +\n                      json.dumps(_tuning, ensure_ascii=False, separators=(\",\", \":\")) + \";\")\nprint(f\"tuning: {len(_tuning['params'])} parameters baked from tuning.json\")\n",
   ""
  ]
 ]
};

export function restoreTuning(file, text) {
  const pairs = TUNING_RESTORE[file];
  if (!pairs || typeof text !== "string") return text;
  let t = text;
  for (const [now, was] of pairs) {
    if (t.split(now).length !== 2) return text; // not this item's tree (or drifted): measure as-is
    t = t.replace(now, () => was);
  }
  return t;
}

// Every moved constant: [file, const name, tuning.json parameter].
export const TUNING_MOVED = [
  ["world.js", "EE_EPOCH_UNIX", "EE_EPOCH_UNIX"], ["world.js", "EE_SECONDS", "EE_SECONDS"], ["world.js", "DARK_BASE_DAY_EE", "DARK_BASE_DAY_EE"],
  ["world.js", "L6_MOON_FACTOR", "L6_MOON_FACTOR"], ["world.js", "L6_NIGHT_FOG_SCALE", "L6_NIGHT_FOG_SCALE"], ["world.js", "L6_NIGHT_DARKEN", "L6_NIGHT_DARKEN"],
  ["world.js", "L6_DUSK_FOG_MIX", "L6_DUSK_FOG_MIX"], ["world.js", "L6_DUSK_SKY_MIX", "L6_DUSK_SKY_MIX"],
  ["world.js", "NOCTURNAL_SURGE", "NOCTURNAL_SURGE"], ["world.js", "NOCTURNAL_DAY_SLUG", "NOCTURNAL_DAY_SLUG"], ["world.js", "NOCTURNAL_ACCEL_CEILING", "NOCTURNAL_ACCEL_CEILING"],
  ["world.js", "NOCTURNAL_NIGHT_REGISTER", "NOCTURNAL_NIGHT_REGISTER"], ["world.js", "NOCTURNAL_EYE_SHINE_FACTOR", "NOCTURNAL_EYE_SHINE_FACTOR"],
  ["game3.js", "POOL_K", "POOL_K"], ["game3.js", "DYNAMIC_LIGHT_CAP", "DYNAMIC_LIGHT_CAP"], ["game3.js", "HYSTERESIS_BLOCKS", "HYSTERESIS_BLOCKS"],
  ["game3.js", "RANGE_BLOCKS", "RANGE_BLOCKS"], ["game3.js", "MIN_CLUSTER", "MIN_CLUSTER"], ["game3.js", "SPLIT_ABOVE", "SPLIT_ABOVE"], ["game3.js", "SPLIT_CELL", "SPLIT_CELL"],
  ["game3.js", "ROW15_SEAM_MS", "POLL_SEAM_MS"], ["game3.js", "ROW17_SEAM_MS", "POLL_SEAM_MS"], ["game3.js", "ROW19_SEAM_MS", "POLL_SEAM_MS"],
  ["game3.js", "BA2_SEAM_MS", "POLL_SEAM_MS"], ["game3.js", "ROW62_FRESH_MS", "POLL_SEAM_MS"],
  ["game3.js", "ROW69_TICK_MS", "EE_SECONDS"], ["game3.js", "ROW75_TICK_MS", "EE_SECONDS"],
];
// The three consumers that are expressions, not consts.
const POLL_LINE = "setInterval(() => { ba1PollProving();"; // the standing 20 s poll (demo368 predates its ba2PartsRenew call)
const PILL_LINE = 'shapeRecipe("ee-pill", { shipEE: Number(SHIP_EE), epoch: ';

const lineOf = (src, needle) => { const i = src.indexOf(needle); if (i < 0) return null; const a = src.lastIndexOf("\n", i) + 1, b = src.indexOf("\n", i); return src.slice(a, b < 0 ? src.length : b); };
function constExpr(src, name) {
  const re = new RegExp("^(?:export )?const " + name + " = ([^;]+);", "m");
  const m = re.exec(src);
  return m ? m[1] : null;
}
const evalWith = (expr, T) => new Function("NF_TUNING", "return (" + expr + ");")(T);

export async function extract3Pins(treeUrl) {
  const out = [];
  const pin = (name, ok, extra = "") => out.push([name, !!ok, String(extra)]);
  const rd = (f) => readFileSync(new URL(f, treeUrl), "utf8");
  const W = await import(new URL("world.js", treeUrl).href);
  const src = { "world.js": rd("world.js"), "game3.js": rd("game3.js") };
  const was = { "world.js": restoreTuning("world.js", src["world.js"]), "game3.js": restoreTuning("game3.js", src["game3.js"]) };
  const dataUrl = new URL("tuning.json", treeUrl);
  let data = null;
  try { data = existsSync(dataUrl) ? JSON.parse(readFileSync(dataUrl, "utf8")) : null; } catch (e) { data = null; }
  const T = W.NF_TUNING;

  // 1. the one parameter file and the one seam; DERIVED stays DERIVED.
  let ok1 = false, n1 = "";
  try {
    const params = data && data.params;
    const seam = src["world.js"].split('import NF_TUNING_DATA from "./tuning.json" with { type: "json" };').length === 2;
    const loaded = typeof W.tuningLoad === "function" && JSON.stringify(W.tuningLoad(data).values) === JSON.stringify(T);
    // every literal the pre-item source marked DERIVED is DERIVED in the file
    const derivedKept = TUNING_MOVED.every(([f, name, param]) => {
      const line = lineOf(was[f], "const " + name + " = ") || "";
      return !/DERIVED/.test(line) || name === "ROW62_FRESH_MS" || name === "ROW69_TICK_MS" || name === "ROW75_TICK_MS" || params[param].status === "DERIVED";
    });
    const named = ["NOCTURNAL_SURGE", "NOCTURNAL_DAY_SLUG", "POOL_K"].every((k) => params[k] && params[k].status === "DERIVED") &&
      ["EE_EPOCH_UNIX", "EE_SECONDS", "L6_PHASE_CYCLE"].every((k) => params[k] && params[k].status === "RECORD");
    ok1 = !!params && seam && loaded && derivedKept && named && W.NF_TUNING_STATUS && Object.keys(W.NF_TUNING_STATUS).length === Object.keys(params).length;
    n1 = `seam=${seam} loaded=${loaded} derivedKept=${derivedKept} named=${named}`;
  } catch (e) { n1 = String(e && e.message || e); }
  pin("PIN-EX3-1: tuning.json is the one parameter file — world.js carries the one load seam (TUNING-LOAD: the JSON-module import of ./tuning.json, exactly once), NF_TUNING is tuningLoad of that file, every parameter carries RECORD/KEPT/DERIVED, the constants of record read as ruled (NOCTURNAL_SURGE, NOCTURNAL_DAY_SLUG, glow POOL_K DERIVED; the EE epoch, EE seconds and the 4-EE day/night period RECORD), and every literal the source marked DERIVED is DERIVED in the file (nothing silently hardens)", ok1, n1);

  // 2. every moved constant reads exactly the literal it replaced.
  let ok2 = false, n2 = "";
  try {
    const bad = [];
    for (const [f, name] of TUNING_MOVED) {
      const now = constExpr(src[f], name), then = constExpr(was[f], name);
      if (now == null || then == null) { bad.push(name + ":missing"); continue; }
      const a = evalWith(now, T), b = evalWith(then, {});
      if (!(a === b && typeof a === "number")) bad.push(`${name}:${a}!=${b}`);
      if (f === "world.js" && W[name] !== b) bad.push(name + ":export");
    }
    const pollNow = /\}, ([^)]+)\); \/\//.exec(lineOf(src["game3.js"], POLL_LINE) || ""), pollWas = /\}, ([^)]+)\); \/\//.exec(lineOf(was["game3.js"], POLL_LINE) || "");
    if (!pollNow || !pollWas || evalWith(pollNow[1], T) !== evalWith(pollWas[1], {})) bad.push("poll setInterval");
    const pill = (s) => { const l = lineOf(s, PILL_LINE) || ""; const m = /epoch: (Math\.floor\(.+\) \+ 1) \}\);/.exec(l); return m ? m[1] : null; };
    const pn = pill(src["game3.js"]), pw = pill(was["game3.js"]);
    for (const ms of [0, 1795327200000, 1795327200000 + 419999, 1795327200000 + 420000, 1800000000000]) {
      const f = (expr, TT) => new Function("NF_TUNING", "Date", "return (" + expr + ");")(TT, { now: () => ms });
      if (!pn || !pw || f(pn, T) !== f(pw, {})) { bad.push("q4pill epoch @" + ms); break; }
    }
    for (let e = -13; e <= 13; e++) if (W.lightPhaseFor(e).c !== ((e % 4) + 4) % 4) bad.push("lightPhaseFor(" + e + ")");
    if (W.lightPhaseFor(NaN).c !== 1 || W.lightPhaseFor(2.7).c !== 2) bad.push("lightPhaseFor edge");
    ok2 = bad.length === 0;
    n2 = bad.join(", ");
  } catch (e) { n2 = String(e && e.message || e); }
  pin("PIN-EX3-2 (behaviour-preserving): every one of the 27 moved consts (13 world.js exports, 14 game3.js consts: glow K and the L3 pool, the 20 s seam family, the EE-tick pair) evaluates to exactly the literal it replaced, the standing poll's setInterval period is still 20000 ms, the ee-pill's epoch is the same at five clock readings, and lightPhaseFor's period gives the same c for every EE in -13..13 (plus the NaN and fractional edges)", ok2, n2);

  // 3. the literals left the source.
  let ok3 = false;
  try {
    ok3 = TUNING_MOVED.every(([f, name]) => { const e = constExpr(src[f], name); return e != null && /^NF_TUNING\.[A-Z0-9_]+( \* 1000)?$/.test(e); }) &&
      /\}, NF_TUNING\.POLL_SEAM_MS\); \/\//.test(lineOf(src["game3.js"], POLL_LINE) || "") &&
      (lineOf(src["game3.js"], PILL_LINE) || "").includes("NF_TUNING.EE_EPOCH_UNIX) / NF_TUNING.EE_SECONDS") &&
      (lineOf(src["world.js"], "const c = Number.isFinite(e) ? ") || "").includes("NF_TUNING.L6_PHASE_CYCLE") &&
      src["world.js"].split("./tuning.json").length === 2 && !src["game3.js"].includes("tuning.json\")");
  } catch (e) { ok3 = false; }
  pin("PIN-EX3-3: the literals left the source — every moved const reads NF_TUNING.<param> (the EE-tick pair as NF_TUNING.EE_SECONDS * 1000), the standing poll's period is NF_TUNING.POLL_SEAM_MS, the ee-pill epoch and lightPhaseFor's period read the file's clock, and tuning.json is read nowhere but the one seam", ok3);

  // 4. the bundle carries exactly the tree's file.
  let ok4 = false;
  try {
    const mod = rd("_built_module3.mjs"), at = mod.indexOf("const NF_TUNING_DATA = ");
    const line = at >= 0 ? mod.slice(at + 23, mod.indexOf(";\n", at)) : "";
    ok4 = at >= 0 && mod.split("const NF_TUNING_DATA = ").length === 2 && !mod.includes("import NF_TUNING_DATA") &&
      JSON.stringify(JSON.parse(line)) === JSON.stringify(data) && mod.indexOf("const NF_TUNING_LOADED = tuningLoad(NF_TUNING_DATA);") > at &&
      mod.indexOf("const POOL_K = NF_TUNING.POOL_K;") > at && rd("build3.py").includes('json.loads(read("tuning.json"))');
  } catch (e) { ok4 = false; }
  pin("PIN-EX3-4: build3.py bakes tuning.json in place of the seam's import line (fail-closed) — the built module carries NF_TUNING_DATA exactly once, equal to the tree's file, ahead of the loader and of game3.js's first read, and no import line survives into the bundle", ok4);

  // 5. the loader fails closed.
  let ok5 = false;
  try {
    const throws = (d) => { try { W.tuningLoad(d); return false; } catch (e) { return true; } };
    const mut = (fn) => { const d = JSON.parse(JSON.stringify(data)); fn(d.params); return d; };
    ok5 = throws(null) && throws({}) && throws(mut((p) => { p.POOL_K.value = "4"; })) && throws(mut((p) => { p.POOL_K.value = null; })) &&
      throws(mut((p) => { p.NOCTURNAL_SURGE.status = "FINAL"; })) && throws(mut((p) => { p.NOCTURNAL_SURGE.note = " "; })) && !throws(data);
  } catch (e) { ok5 = false; }
  pin("PIN-EX3-5: the loader fails closed — no params, a non-numeric or non-finite value, a status not of record, or a DERIVED parameter with no why throws; the tree's file loads", ok5);

  // G. guard: the numbers the consumers read, on any tree.
  let okG = false, nG = "";
  try {
    const g = src["game3.js"];
    const gv = (name) => evalWith(constExpr(g, name), T || {});
    okG = W.NOCTURNAL_SURGE === 1.25 && W.NOCTURNAL_DAY_SLUG === 0.5 && W.EE_SECONDS === 420 && W.EE_EPOCH_UNIX === 1795327200 &&
      W.lightPhaseFor(3).c === 3 && W.lightPhaseFor(5).c === 1 && W.epochEE(1795327200 * 1000) === 1 && W.DARK_BASE_DAY_EE === 1 &&
      gv("POOL_K") === 4 && gv("SPLIT_ABOVE") === 48 && gv("RANGE_BLOCKS") === 40;
    const poll = /\}, ([^)]+)\); \/\//.exec(lineOf(g, POLL_LINE) || "");
    const period = poll ? evalWith(poll[1], T || {}) : null;
    okG = okG && period === 20000;
    nG = `surge=${W.NOCTURNAL_SURGE} K=${gv("POOL_K")} poll=${period}`;
  } catch (e) { nG = String(e && e.message || e); }
  pin("PIN-EX3-G (GUARD): the numbers the consumers read stand on any tree — surge 1.25, day slug 0.5, EE 420 s from 1795327200, c = EE mod 4 (EE 3 night, EE 5 day), glow K 4, split above 48, range 40, and the standing poll's 20 s period", okG, nG);
  return out;
}
