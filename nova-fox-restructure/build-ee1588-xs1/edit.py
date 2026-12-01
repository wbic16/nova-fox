#!/usr/bin/env python3
import pathlib, sys
D = pathlib.Path.home() / "nf-xs1-ee1588/builds/demo117"

def sub(path, old, new, count=1):
    p = D / path
    t = p.read_text()
    assert t.count(old) >= 1, f"anchor missing in {path}: {old[:80]!r}"
    t = t.replace(old, new, count)
    p.write_text(t)
    print(f"edited {path}: {old[:60]!r}...")

# ---------------- world.js: the thermal field (XS-1) ----------------
world_new = '''
// ---------- ExoSand XS-1 (F-GAME-77, EE 1588): the thermal field ----------
// EXOSAND-GEOMETRY-DESIGN.md \\u00a72.1/\\u00a76 XS-1. Every sand-bearing surface
// cell carries a temperature in play \\u2014 cold (ambient), warm, melt \\u2014
// as SESSION state living beside the world the way monster state
// does: computed per tick for cells near the fox, forgotten with
// distance, NEVER written to the shared geometry record and NEVER
// into generation. heightAt/genChunk stay pure; only the set (XS-3,
// not this slice) will ever write to the record. XS-1 exercises
// cold/warm only: the ambient cap sits below the melt threshold, so
// no cell melts, no verb exists, and no geometry changes here \\u2014 the
// three-state architecture is carried whole so XS-2 raises the field
// past melt without reshaping it.
export const THERMAL_RADIUS = 3;        // cells (centre distance) the fox warms
export const THERMAL_FORGET_RADIUS = 8; // beyond this the field forgets a cell
export const THERMAL_WARM_PER_TICK = 0.25;
export const THERMAL_COOL_PER_TICK = 0.05;
export const THERMAL_AMBIENT_CAP = 1;   // warmth from presence alone tops out here
export const THERMAL_MELT_AT = 1.5;     // the melt state begins (unreached in XS-1)
export function thermalStateOf(warmth) {
  return warmth >= THERMAL_MELT_AT ? "melt" : warmth > 0 ? "warm" : "cold";
}
// The sand-bearing judgement, read from the standing block: the
// surface cell (y = heightAt) as baseBlockAt dresses it \\u2014 sandstone
// is the sand-state surface of the REALM_GEN mix/strata vocabulary
// (mix "sand"/"pale" realms wear it whole; meadow realms wear it in
// their dry flats). No new generation rule is introduced.
export function isSandBearingAt(sub, realmId, x, z) {
  const h = heightAt(realmId, x, z);
  return baseBlockAt(sub, realmId, x, h, z, h) === BLOCK.SANDSTONE;
}
// The warm tint target, derived \\u2014 never tabled: the realm's wg7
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
// tint's hue with a small luminance lift \\u2014 heat you can see. The
// view multiplies its standing vertex colours by this in place; it
// never remeshes for warmth.
export function thermalWarmMultiplier(realmId, warmth) {
  const w = Math.max(0, Math.min(1, warmth));
  const tint = warmTintFor(realmId);
  const n = [((tint >> 16) & 255) / 255, ((tint >> 8) & 255) / 255,
    (tint & 255) / 255];
  return n.map((v) => 1 + w * (v - 1) * 0.85 + w * 0.2 * v);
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
// { firstWarm } \\u2014 true exactly once per field, on the first tick
// any warm sand exists (the teaching leg's trigger, \\u00a72.6).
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
      field.cells.set(key, Math.min(THERMAL_AMBIENT_CAP,
        (field.cells.get(key) || 0) + THERMAL_WARM_PER_TICK));
      warmed.add(key);
    }
  }
  for (const [key, w] of [...field.cells]) {
    if (warmed.has(key)) continue;
    const [x, z] = key.split(",").map(Number);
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
export function heightAt(realmId, x, z) {'''

sub("world.js",
"""export function sandMeltCueAllowed(shownCount) {
  return shownCount < SAND_MELT_CUE_CAP;
}
export function heightAt(realmId, x, z) {""",
"""export function sandMeltCueAllowed(shownCount) {
  return shownCount < SAND_MELT_CUE_CAP;
}
""" + world_new)

# ---------------- game3.js: beat line + glue + render + animate call ----------------
sub("game3.js",
'''  "BEAT-sandmelt": "whoa! you made sand melt!",''',
'''  "BEAT-sandmelt": "whoa! you made sand melt!",
  "BEAT-warmsand": "The sand is warming under your paws, Fox \\u2014 this ground notices you.",''')

glue = '''
// ExoSand XS-1 (F-GAME-77, EE 1588): the thermal field in play. The
// field itself lives in world.js (session state beside the world,
// never the shared record \\u2014 this glue writes NOTHING to any outbox,
// scroll or storage). Per tick the field warms sand-bearing cells
// near the fox and cools the ones he leaves; the render rides the
// chunk meshes' standing VERTEX COLOURS, rewritten in place from
// their standing shades \\u2014 warmth never remeshes. At the FIRST warm
// sand the guide names what the player is seeing (design \\u00a72.6,
// recognition): the BEAT-warmsand line, fired exactly once by the
// field's own firstWarm edge, in the playBeat + toast idiom of every
// other event beat. No verb is taught; there is no verb yet.
let xsThermalField = newThermalField();
let xsThermalAt = 0;
const xsTintedChunks = new Set();
const xsBaseColors = new WeakMap();
function stepThermal(now) {
  if (now - xsThermalAt < 120) return;
  xsThermalAt = now;
  const ev = thermalTick(xsThermalField, sub, state.realm, state.pos.x, state.pos.z);
  if (ev.firstWarm) {
    playBeat("BEAT-warmsand");
    toast(BEAT_LINES["BEAT-warmsand"], 5000);
  }
  applyThermalTint();
}
function applyThermalTint() {
  const warmChunks = new Set();
  for (const key of xsThermalField.cells.keys()) {
    const [x, z] = key.split(",").map(Number);
    warmChunks.add(chunkKey(Math.floor(x / CHUNK), Math.floor(z / CHUNK)));
  }
  for (const key of new Set([...warmChunks, ...xsTintedChunks])) {
    const e = chunkStore.get(key);
    if (e) tintChunkGroup(e.group);
  }
  xsTintedChunks.clear();
  for (const k of warmChunks) xsTintedChunks.add(k);
}
function tintChunkGroup(group) {
  const multCache = new Map();
  for (const mesh of group.children) {
    const geo = mesh.geometry;
    if (!geo || !geo.getAttribute) continue;
    const pos = geo.getAttribute("position"), nor = geo.getAttribute("normal"),
      col = geo.getAttribute("color");
    if (!pos || !nor || !col) continue;
    if (!xsBaseColors.has(geo)) xsBaseColors.set(geo, Float32Array.from(col.array));
    const base = xsBaseColors.get(geo);
    const faces = Math.floor(pos.count / 4);
    for (let f = 0; f < faces; f++) {
      const vi = f * 4;
      if (nor.getY(vi) !== 1) continue; // top faces: the ground the fox stands on
      let cx = 0, cz = 0;
      for (let k = 0; k < 4; k++) { cx += pos.getX(vi + k); cz += pos.getZ(vi + k); }
      const w = thermalWarmthAt(xsThermalField, Math.floor(cx / 4), Math.floor(cz / 4));
      let m = null;
      if (w > 0) {
        m = multCache.get(w);
        if (!m) { m = thermalWarmMultiplier(state.realm, w); multCache.set(w, m); }
      }
      for (let k = 0; k < 4; k++) {
        const ci = (vi + k) * 3;
        col.array[ci] = m ? base[ci] * m[0] : base[ci];
        col.array[ci + 1] = m ? base[ci + 1] * m[1] : base[ci + 1];
        col.array[ci + 2] = m ? base[ci + 2] * m[2] : base[ci + 2];
      }
    }
    col.needsUpdate = true;
  }
}
let banterIdlePeak = 0, banterLastPauseMs = 0, banterPauseEndAt = -Infinity;'''
sub("game3.js",
"let banterIdlePeak = 0, banterLastPauseMs = 0, banterPauseEndAt = -Infinity;",
glue)

sub("game3.js",
"  banterObserveTick(now);\n",
"  banterObserveTick(now);\n  stepThermal(now); // XS-1 (F-GAME-77): the thermal field rides the frame\n")

# ---------------- test3.mjs: imports + pins ----------------
sub("test3.mjs",
"riverEntryStep, SAND_MELT_CUE_CAP, sandMeltCueAllowed, ITEM_SPOTS",
"riverEntryStep, SAND_MELT_CUE_CAP, sandMeltCueAllowed, THERMAL_RADIUS, THERMAL_FORGET_RADIUS, THERMAL_WARM_PER_TICK, THERMAL_COOL_PER_TICK, THERMAL_AMBIENT_CAP, THERMAL_MELT_AT, thermalStateOf, isSandBearingAt, warmTintFor, thermalWarmMultiplier, newThermalField, thermalWarmthAt, thermalTick, ITEM_SPOTS")

pins = '''
// ---------- ExoSand XS-1 (F-GAME-77, EE 1588): warm sand ----------
{
  const sub = new Subspace();
  const surfBlock = (realm, x, z) => {
    const h = heightAt(realm, x, z);
    return baseBlockAt(sub, realm, x, h, z, h);
  };
  // A sand-bearing cell (Logos wears sandstone whole) and an isolated
  // grass cell in Nova (no sandstone within 5 cells, so a tick there
  // can warm nothing).
  let sandCell = null;
  for (let x = -30; x < 50 && !sandCell; x++) for (let z = -30; z < 50; z++) {
    if (isSandBearingAt(sub, "logos", x, z)) { sandCell = { x, z }; break; }
  }
  check("XS-1 pin: a sand-bearing cell exists in Logos (mix sand -> SANDSTONE surface)",
    !!sandCell && surfBlock("logos", sandCell.x, sandCell.z) === BLOCK.SANDSTONE);
  let grassCell = null;
  for (let x = -40; x < 60 && !grassCell; x++) for (let z = -40; z < 60; z++) {
    if (surfBlock("nova", x, z) !== BLOCK.GRASS) continue;
    let iso = true;
    for (let dx = -5; dx <= 5 && iso; dx++) for (let dz = -5; dz <= 5; dz++) {
      if (surfBlock("nova", x + dx, z + dz) === BLOCK.SANDSTONE) { iso = false; break; }
    }
    if (iso) grassCell = { x, z };
  }
  check("XS-1 pin: an isolated non-sand (grass) cell exists in Nova for the negative pins",
    !!grassCell && !isSandBearingAt(sub, "nova", grassCell.x, grassCell.z));

  // Locality + warming + the teaching edge.
  const f1 = newThermalField();
  const gEv = thermalTick(f1, sub, "nova", grassCell.x + 0.5, grassCell.z + 0.5);
  check("XS-1 pin: no warm sand on non-sand ground \\u2014 field stays empty, no teaching beat",
    f1.cells.size === 0 && gEv.firstWarm === false);
  const sEv = thermalTick(f1, sub, "logos", sandCell.x + 0.5, sandCell.z + 0.5);
  check("XS-1 pin: standing in sand-bearing ground warms the fox's own cell",
    thermalWarmthAt(f1, sandCell.x, sandCell.z) === THERMAL_WARM_PER_TICK);
  check("XS-1 pin: the teaching edge fires at the FIRST warm sand",
    sEv.firstWarm === true && f1.sawWarm === true);
  const sEv2 = thermalTick(f1, sub, "logos", sandCell.x + 0.5, sandCell.z + 0.5);
  check("XS-1 pin: the teaching edge fires exactly once (second warm tick does not refire)",
    sEv2.firstWarm === false);
  check("XS-1 pin: warmth only within THERMAL_RADIUS of the fox, none at distance",
    [...f1.cells.keys()].every((k) => {
      const [x, z] = k.split(",").map(Number);
      return Math.hypot(x + 0.5 - (sandCell.x + 0.5), z + 0.5 - (sandCell.z + 0.5)) <= THERMAL_RADIUS + 1e-9;
    }) && thermalWarmthAt(f1, sandCell.x + 12, sandCell.z + 12) === 0);
  check("XS-1 pin: every warmed cell is sand-bearing (non-sand surfaces do not warm)",
    [...f1.cells.keys()].every((k) => {
      const [x, z] = k.split(",").map(Number);
      return isSandBearingAt(sub, "logos", x, z);
    }));

  // Cooling: warm to the ambient cap, step 5 cells away (outside the
  // radius, inside the forget radius) and read the field's own fade.
  const f2 = newThermalField();
  for (let i = 0; i < 4; i++) thermalTick(f2, sub, "logos", sandCell.x + 0.5, sandCell.z + 0.5);
  check("XS-1 pin: presence warms to the ambient cap and no further (no melt in XS-1)",
    thermalWarmthAt(f2, sandCell.x, sandCell.z) === THERMAL_AMBIENT_CAP &&
    THERMAL_AMBIENT_CAP < THERMAL_MELT_AT);
  thermalTick(f2, sub, "logos", sandCell.x + 5.5, sandCell.z + 0.5);
  check("XS-1 pin: a warmed cell cools by THERMAL_COOL_PER_TICK once the fox leaves",
    Math.abs(thermalWarmthAt(f2, sandCell.x, sandCell.z) - (1 - THERMAL_COOL_PER_TICK)) < 1e-9);
  for (let i = 0; i < 9; i++) thermalTick(f2, sub, "logos", sandCell.x + 5.5, sandCell.z + 0.5);
  check("XS-1 pin: the fade continues by the tick math (10 cool ticks -> 0.5)",
    Math.abs(thermalWarmthAt(f2, sandCell.x, sandCell.z) - 0.5) < 1e-9);
  thermalTick(f2, sub, "logos", sandCell.x + 30.5, sandCell.z + 0.5);
  check("XS-1 pin: beyond THERMAL_FORGET_RADIUS the field forgets the cell at once",
    thermalWarmthAt(f2, sandCell.x, sandCell.z) === 0 && f2.cells.size === 0);

  // The three states, carried whole; XS-1 reaches only cold/warm.
  check("XS-1 pin: thermal states are cold / warm / melt by the field's thresholds",
    thermalStateOf(0) === "cold" && thermalStateOf(0.5) === "warm" &&
    thermalStateOf(THERMAL_MELT_AT) === "melt" &&
    thermalStateOf(THERMAL_AMBIENT_CAP) === "warm");

  // Tint derivation: recomputed from the realm coordinate by the wg7
  // rule in this pin \\u2014 not read from any table in the source.
  const kv = (v) => (v >= 1 ? (((v - 1) % 15) + 1) * 17 : 0);
  const expectTint = (realm) => {
    const c = realmCoord(realm);
    const acc = [kv(c[0]), kv(c[1]), kv(c[2])];
    const mx = Math.max(...acc);
    const s = 255 / mx;
    return ((Math.round(acc[0] * s) << 16) | (Math.round(acc[1] * s) << 8)
      | Math.round(acc[2] * s)) >>> 0;
  };
  check("XS-1 pin: warm tint recomputes from the realm coordinate (wg7 accent, hue-normalised)",
    warmTintFor("ashfall") === expectTint("ashfall") && warmTintFor("elven") === expectTint("elven"));
  check("XS-1 pin: two realms give two different warm tints",
    warmTintFor("ashfall") !== warmTintFor("elven"));
  check("XS-1 pin: the warm multiplier is identity at ambient and leans toward the accent hue when warm",
    thermalWarmMultiplier("ashfall", 0).every((v) => v === 1) &&
    (() => { const m = thermalWarmMultiplier("ashfall", 1); return m[0] > 1 && m[1] > 1 && m[2] < m[0]; })());

  // Generation purity with the field live.
  const gridBefore = [];
  for (let x = 0; x < 24; x++) for (let z = 0; z < 24; z++) gridBefore.push(heightAt("logos", x, z));
  const f3 = newThermalField();
  for (let i = 0; i < 6; i++) thermalTick(f3, sub, "logos", sandCell.x + 0.5, sandCell.z + 0.5);
  const gridAfter = [];
  for (let x = 0; x < 24; x++) for (let z = 0; z < 24; z++) gridAfter.push(heightAt("logos", x, z));
  check("XS-1 pin: generation purity \\u2014 heightAt output is unchanged with the field live",
    JSON.stringify(gridBefore) === JSON.stringify(gridAfter) && f3.cells.size > 0);

  // The shared record: the field writes NOTHING to it (inspection of
  // the write path \\u2014 no behavioural surface exists for an absence).
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");
  const thermSrc = worldSrc.slice(worldSrc.indexOf("ExoSand XS-1"), worldSrc.indexOf("export function heightAt"));
  check("XS-1 pin (write-path inspection): the world.js thermal section names no record/outbox/storage write",
    thermSrc.length > 500 && !thermSrc.includes("geometryLine") && !thermSrc.includes("outbox") &&
    !thermSrc.includes("localStorage") && !thermSrc.includes("parseGeometry"));
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const glueSrc = gameSrc.slice(gameSrc.indexOf("let xsThermalField"), gameSrc.indexOf("let banterIdlePeak"));
  check("XS-1 pin (write-path inspection): the game3 thermal glue writes nothing to the shared record",
    glueSrc.length > 500 && !glueSrc.includes("outbox") && !glueSrc.includes("geometryLine") &&
    !glueSrc.includes("LS.set") && !glueSrc.includes("sub.log"));
  check("XS-1 pin: warmth rides vertex colours in place (no remesh seam in the glue)",
    glueSrc.includes('getAttribute("color")') && glueSrc.includes("needsUpdate") &&
    !glueSrc.includes("buildChunkMesh") && !glueSrc.includes("ensureChunk"));
  check("XS-1 pin: the teaching beat is wired in the guide chain's idiom, exactly at firstWarm",
    gameSrc.includes('playBeat("BEAT-warmsand")') &&
    gameSrc.includes('toast(BEAT_LINES["BEAT-warmsand"]') &&
    gameSrc.includes('"BEAT-warmsand": "The sand is warming under your paws'));  
}

console.log(`\\n${pass} passed, ${fail} failed`);'''
sub("test3.mjs",
"console.log(`\\n${pass} passed, ${fail} failed`);",
pins)
print("ALL EDITS OK")
