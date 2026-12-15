// WHISTLER-REWORK (EE 3044) — the pre-registered pins PIN-WHISTLER-1..4
// (DESIGN-WHISTLER-REWORK-ee3044 §7), house style: state assertions on
// the tree's own world.js and game3.js, no browser. PIN-WHISTLER-5 is the
// test3.mjs section that runs these in-tree. whistlerPins(treeUrl, baseUrl)
// runs every pin on the tree at treeUrl; baseUrl is the pristine tree the
// silhouette guard compares against. Run against pristine demo324 the
// same logic is the fail-on-baseline evidence: demo324 FAILS
// PIN-WHISTLER-1 and PIN-WHISTLER-3 (his stop) and HOLDS PIN-WHISTLER-2
// and PIN-WHISTLER-4 (the guards).
import { readFileSync, existsSync } from "node:fs";
import { restoreSenseVocab } from "./extract1-pins.mjs"; // EXTRACT-1 (EE 4872) named re-pin: the sense-vocab seam restored to the literals it replaced (PIN-EX1-2 proves them equal)

const DAY_EE = 2833, NIGHT_EE = 2835; // c = EE mod 4: 1 = day, 3 = night (PIN-L6-b's named EEs)
const EPS = 0.02;                       // the design's WHISTLER_STILL_EPS_CELLS (read from the tree when it exports it)
const BOUND_TICKS = 1;                  // the design's named bound (read from the tree when it exports it)

function slice(src, from, to) {
  const i = src.indexOf(from);
  if (i < 0) return null;
  const j = src.indexOf(to, i + from.length);
  return j < 0 ? null : src.slice(i, j);
}

// One sampled run: per-tick displacement of his continuous position.
function run(W, scene, ee, ticks) {
  const s = new W.Subspace();
  for (let x = 0; x < 3; x++) for (let y = 0; y < 2; y++) s.getScroll("nova", x, y);
  s.monsters.length = 0;
  if (typeof s.setPhaseEE === "function") s.setPhaseEE(ee);
  const m = s.spawnMonster("nova", scene.at[0], scene.at[1], "flicker");
  m.aggro = false; m.engaged = !!scene.engaged;
  if (scene.snare) m.snareTicks = scene.snare;
  if (scene.search) { m.lastKnown = { x: scene.search[0], y: scene.search[1] }; m.mode = "hunt"; } // _monsterSearch opens the search itself (mode hunt -> search, SEARCH_TICKS)
  const fox = { realmId: "nova", bx: scene.fox[0], bz: scene.fox[1] };
  const d = [];
  let prev = null;
  for (let i = 0; i < ticks; i++) {
    s.tick(fox);
    if (!m.alive || s.monsters.indexOf(m) < 0) break;
    const p = [m.px === undefined ? m.gx : m.px, m.py === undefined ? m.gy : m.py];
    if (prev) d.push(Math.hypot(p[0] - prev[0], p[1] - prev[1]));
    prev = p;
  }
  return d;
}
function longestStill(d, eps) {
  let run = 0, best = 0;
  for (const v of d) { if (v < eps) { run++; if (run > best) best = run; } else run = 0; }
  return best;
}
const SCENES = [
  { name: "hunt at range (dash + shift, then the circle)", at: [30, 10], fox: [21, 21] },
  { name: "hunt at range, snared", at: [30, 10], fox: [21, 21], snare: 999 },
  { name: "circle at strike reach", at: [12, 10], fox: [21, 21], engaged: true },
  { name: "patrol (nothing to hunt)", at: [40, 26], fox: [181, 21] },
  { name: "patrol, snared", at: [40, 26], fox: [181, 21], snare: 999 },
  { name: "search the last known place", at: [40, 26], fox: [181, 21], search: [44, 20] },
];

export async function whistlerPins(treeUrl, baseUrl) {
  const W = await import(new URL("world.js", treeUrl).href);
  const game = restoreSenseVocab("game3.js", readFileSync(new URL("game3.js", treeUrl), "utf8"));
  const world = restoreSenseVocab("world.js", readFileSync(new URL("world.js", treeUrl), "utf8"));
  const baseGame = readFileSync(new URL("game3.js", baseUrl), "utf8");
  const baseWorld = readFileSync(new URL("world.js", baseUrl), "utf8");
  const eps = typeof W.WHISTLER_STILL_EPS_CELLS === "number" ? W.WHISTLER_STILL_EPS_CELLS : EPS;
  const bound = typeof W.WHISTLER_STILL_MAX_TICKS === "number" ? W.WHISTLER_STILL_MAX_TICKS : BOUND_TICKS;
  const pins = [], notes = {};
  const pin = (id, f) => { let ok = false; try { ok = !!f(); } catch (e) { ok = false; notes[id] = String(e && e.message || e); } pins.push({ id, ok }); };
  const runs = {};
  for (const sc of SCENES) for (const [ph, ee] of [["day", DAY_EE], ["night", NIGHT_EE]]) runs[sc.name + "|" + ph] = run(W, sc, ee, 90);

  // PIN-WHISTLER-1: across his full cycle, day and night, no still run exceeds the named bound.
  pin("PIN-WHISTLER-1", () => {
    const worst = {};
    for (const [k, d] of Object.entries(runs)) worst[k] = d.length >= 40 ? longestStill(d, eps) : 99;
    notes["PIN-WHISTLER-1"] = JSON.stringify(worst);
    return bound === 1 && W.WHISTLER_STILL_MAX_MS === 650 && Object.values(worst).every((v) => v <= bound);
  });

  // PIN-WHISTLER-2: the night-only call and NOCTURNAL_SURGE stand.
  pin("PIN-WHISTLER-2", () => {
    const rec = W.NOCTURNAL_KINDS.flicker;
    const st = (ee) => W.nocturnalStateFor("flicker", ee);
    const calls = [2832, 2833, 2834, 2835].map((ee) => st(ee).call).join(",");
    const surge = [2832, 2833, 2834, 2835].map((ee) => st(ee).surge).join(",");
    return rec.nocturnal === true && rec.nightOnlyCall === true && rec.nightSurge === W.NOCTURNAL_SURGE && W.NOCTURNAL_SURGE === 1.25 &&
      calls === "silent,silent,night,night" && surge === "1,1,1.25,1.25" &&
      W.nocturnalDamageFor("flicker", 4, 2834) === 5 && W.nocturnalDamageFor("flicker", 4, 2835) === 5 && W.nocturnalDamageFor("flicker", 4, 2833) === 4 &&
      game.includes("nightOnlyCall") === baseGame.includes("nightOnlyCall");
  });

  // PIN-WHISTLER-3: by day, sluggish — motion present every sampled window, rate reduced against night.
  pin("PIN-WHISTLER-3", () => {
    const st = W.nocturnalStateFor("flicker", DAY_EE);
    if (!(st.behavior === "sluggish" && st.accelFactor === W.NOCTURNAL_DAY_SLUG && st.accelFactor > 0 && !st.resting)) return false;
    const sum = (d) => d.reduce((a, b) => a + b, 0);
    let dayTotal = 0, nightTotal = 0, ok = true;
    for (const sc of SCENES) {
      const dd = runs[sc.name + "|day"], dn = runs[sc.name + "|night"];
      if (!(dd.length >= 40)) ok = false;
      for (let i = 0; i + 9 <= dd.length; i += 9) if (!(sum(dd.slice(i, i + 9)) > 0.1)) ok = false; // every beat-long day window carries motion
      dayTotal += sum(dd); nightTotal += sum(dn);
    }
    notes["PIN-WHISTLER-3"] = `day=${dayTotal.toFixed(2)} night=${nightTotal.toFixed(2)}`;
    const ndOk = (() => { const d = runs[SCENES[3].name + "|day"], n = runs[SCENES[3].name + "|night"]; return sum(d) < sum(n); })(); // the patrol: same path, slower by day
    return ok && dayTotal > 0 && dayTotal < nightTotal && ndOk;
  });

  // PIN-WHISTLER-4: scent and silhouette unchanged.
  pin("PIN-WHISTLER-4", () => {
    const scent = W.SCENT_KIND_CLASS.flicker === "S-COLD" && W.scentPadGate("flicker", new Set()) === null &&
      W.scentClassFor("flicker") === "S-COLD";
    const keyLine = 'flicker: "round ears, jointed hands, tail chain",';
    const meshFrom = '  if (kind === "flicker") {\n    // THE WHISTLER (F-GAME-90 slice 1, EE 1589)';
    const meshTree = slice(game, meshFrom, "g.userData.whistlerTail = tailSegs;");
    const meshBase = slice(baseGame, meshFrom, "g.userData.whistlerTail = tailSegs;");
    const bodyTree = slice(world, "export const WHISTLER_HEAD_D", "export function whistlerGrinActive");
    const bodyBase = slice(baseWorld, "export const WHISTLER_HEAD_D", "export function whistlerGrinActive");
    const haloFrom = "const scentHex = scentColorFor(m.kind);";
    // Consumer re-pin (EE 3066, ship 24): the slice ends where the halo
    // application ends (at the scentRevealed line). The reveal routing below
    // it was rewired by SCENT-SPACED (EE 3044) under Will's spaced-repetition
    // ruling; flicker's exemption in that wiring is guarded by PIN-SCENTSR-4
    // and the scent clause above (scentPadGate("flicker") === null in world.js).
    const haloTree = slice(game, haloFrom, "if (!scentRevealed.has(m.kind))"), haloBase = slice(baseGame, haloFrom, "if (!scentRevealed.has(m.kind))");
    return scent && game.includes(keyLine) && !!meshTree && meshTree === meshBase && !!bodyTree && bodyTree === bodyBase &&
      W.WHISTLER_TAIL_SEGMENTS === 6 && !!haloTree && haloTree === haloBase;
  });
  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id), notes };
}

// Standalone: node whistler-pins.mjs [treeDir] — the pins on treeDir (default this tree) against pristine ../demo324.
if (process.argv[1] && process.argv[1].endsWith("whistler-pins.mjs")) {
  const here = new URL("./", import.meta.url);
  const tree = process.argv[2] ? new URL(process.argv[2].replace(/\/?$/, "/"), "file://" + process.cwd() + "/") : here;
  const base = new URL("../demo324/", here);
  if (!existsSync(new URL("game3.js", base))) { console.log("baseline demo324 absent"); process.exit(2); }
  const r = await whistlerPins(tree, base);
  for (const p of r.pins) console.log(`${p.ok ? "HOLD" : "FAIL"}  ${p.id}${r.notes[p.id] ? "  " + r.notes[p.id] : ""}`);
}
