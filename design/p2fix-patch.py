#!/usr/bin/env python3
"""P-2 chisel-yield fix — anchored, fail-closed edits in the demo50 tree."""
import sys
from pathlib import Path

TREE = Path("/home/wbic16/nf-env/areas/p2fix/builds/demo50")

def patch(path, old, new, count=1):
    text = path.read_text(encoding="utf-8")
    n = text.count(old)
    assert n == count, f"{path.name}: anchor found {n}x, expected {count}x"
    path.write_text(text.replace(old, new), encoding="utf-8")
    print(f"patched {path.name}")

# --- 1. world.js: the yield judge, after resolveGeometry -------------------
w = TREE / "world.js"
old = """export function resolveGeometry(records) {
  const by = new Map();
  for (const r of records || []) {
    if (!by.has(r.realmId)) by.set(r.realmId, new Map());
    by.get(r.realmId).set(`${r.x},${r.y},${r.z}`, r.block);
  }
  return by;
}
"""
new = old + """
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
"""
patch(w, old, new)

# --- 2. game3.js: tryChisel judges the standing block ----------------------
g = TREE / "game3.js"
old = """      const baseB = baseBlockAt(sub, state.realm, bx, by, bz);
      const r = sub.chiselBlock(state.realm, bx, by, bz);
      if (r.ok) {
        if (r.broke) {
          broke++; carved.push([bx, by, bz]);
          // P-2: the break yields the block it broke, by type.
          if (addMaterial(eco, baseB, 1)) yielded[baseB] = (yielded[baseB] || 0) + 1;
        }
        else { shaped++; lastLevel = r.level; }
        dirty.add(`${Math.floor(bx / CHUNK)},${Math.floor(bz / CHUNK)}`);
      } else if (!r.ok && r.reason === "air") {
        // P-2: a block the geometry record raised over base air
        // (a placed block) has no base to judge — the chisel
        // judges the record instead, and the break is a record
        // too: override cleared, a carve line queued below with
        // the rest of the stroke, the placed type yielded.
        const gb = sub.geo && sub.geo.get(state.realm)
          ? sub.geo.get(state.realm).get(`${bx},${by},${bz}`) : undefined;
        if (gb && gb !== BLOCK.AIR && solidAt(bx, by, bz)) {
          sub.setOverride(state.realm, bx, by, bz, BLOCK.AIR);
          broke++; carved.push([bx, by, bz]);
          if (addMaterial(eco, gb, 1)) yielded[gb] = (yielded[gb] || 0) + 1;
          dirty.add(`${Math.floor(bx / CHUNK)},${Math.floor(bz / CHUNK)}`);
        }
      } else if (!refusal && r.reason !== "air") {
"""
new = """      // P-2: the stroke's yield is judged by the block that
      // STANDS at the cell (world.js chiselYield — what you see
      // break is what you carry). Where the geometry record
      // speaks with a placed block, that block is what breaks,
      // whatever the base buried under it: the break goes through
      // the record path (override cleared, a carve line queued
      // below with the rest of the stroke) and the placed type is
      // yielded. This branch once fired only over base air, so a
      // placed block re-filling a carved ground cell yielded the
      // buried base type and the placed type vanished (the defect
      // the P-2 probe named at EE 1101).
      const judge = chiselYield(sub, state.realm, bx, by, bz);
      if (judge.placed && solidAt(bx, by, bz)) {
        sub.setOverride(state.realm, bx, by, bz, BLOCK.AIR);
        broke++; carved.push([bx, by, bz]);
        if (addMaterial(eco, judge.block, 1)) {
          yielded[judge.block] = (yielded[judge.block] || 0) + 1;
        }
        dirty.add(`${Math.floor(bx / CHUNK)},${Math.floor(bz / CHUNK)}`);
        continue;
      }
      const baseB = baseBlockAt(sub, state.realm, bx, by, bz);
      const r = sub.chiselBlock(state.realm, bx, by, bz);
      if (r.ok) {
        if (r.broke) {
          broke++; carved.push([bx, by, bz]);
          // P-2: the break yields the block it broke, by type.
          if (addMaterial(eco, baseB, 1)) yielded[baseB] = (yielded[baseB] || 0) + 1;
        }
        else { shaped++; lastLevel = r.level; }
        dirty.add(`${Math.floor(bx / CHUNK)},${Math.floor(bz / CHUNK)}`);
      } else if (!refusal && r.reason !== "air") {
"""
patch(g, old, new)

# --- 3. test3.mjs: import + pins --------------------------------------------
t = TREE / "test3.mjs"
patch(t,
      "  geometryLine, parseGeometryScroll, resolveGeometry, geoEditRefusal,\n",
      "  geometryLine, parseGeometryScroll, resolveGeometry, geoEditRefusal,\n  chiselYield,\n")

old = """  check("P-2: a later carve line takes a placed cell back",
    carvedBack.get("ashfall").get("40,20,40") === BLOCK.AIR);
}
"""
new = """  check("P-2: a later carve line takes a placed cell back",
    carvedBack.get("ashfall").get("40,20,40") === BLOCK.AIR);

  // The yield judge (EE 1101 fix): what you see break is what you
  // carry, judged by the block that STANDS at the cell — the
  // geometry record's placed block wins over the base buried
  // under it; silence (or a recorded carve) leaves the base judge.
  const sj = new Subspace();
  sj.getScroll("ashfall", 0, 0);
  const jh = heightAt("ashfall", 30, 30);
  const jBase = baseBlockAt(sj, "ashfall", 30, jh, 30);
  check("P-2: with no record, the yield judge names the base block",
    (() => { const j = chiselYield(sj, "ashfall", 30, jh, 30);
      return !j.placed && j.block === jBase && jBase !== BLOCK.AIR; })());
  sj.applyGeometry(resolveGeometry(parseGeometryScroll(
    geometryLine("ashfall", 30, jh, 30, BLOCK.CRYSTAL, "fox-one", 100) + "\\n" +
    geometryLine("ashfall", 30, jh + 4, 30, BLOCK.BRICK, "fox-one", 110))));
  check("P-2: a placed block over base-solid ground yields the placed type",
    (() => { const j = chiselYield(sj, "ashfall", 30, jh, 30);
      return j.placed && j.block === BLOCK.CRYSTAL && jBase !== BLOCK.CRYSTAL; })());
  check("P-2: a placed block over base air yields the placed type",
    (() => { const j = chiselYield(sj, "ashfall", 30, jh + 4, 30);
      return j.placed && j.block === BLOCK.BRICK &&
        baseBlockAt(sj, "ashfall", 30, jh + 4, 30) === BLOCK.AIR; })());
  sj.applyGeometry(resolveGeometry(parseGeometryScroll(
    geometryLine("ashfall", 30, jh, 30, BLOCK.AIR, "fox-two", 200))));
  check("P-2: a carved-away cell falls back to the base judge",
    (() => { const j = chiselYield(sj, "ashfall", 30, jh, 30);
      return !j.placed && j.block === jBase; })());
  // Record and pack agree after a carve-back: the replayed record
  // stands AIR at the cell, and the pack holds exactly the placed
  // type the judge named — never the buried base type.
  const sj2 = new Subspace();
  sj2.getScroll("ashfall", 0, 0);
  sj2.applyGeometry(resolveGeometry(parseGeometryScroll(
    geometryLine("ashfall", 30, jh, 30, BLOCK.CRYSTAL, "fox-one", 100))));
  const ecoJ = newEconomyState();
  const j2 = chiselYield(sj2, "ashfall", 30, jh, 30);
  if (j2.placed) addMaterial(ecoJ, j2.block, 1);
  const afterBack = resolveGeometry(parseGeometryScroll(
    geometryLine("ashfall", 30, jh, 30, BLOCK.CRYSTAL, "fox-one", 100) + "\\n" +
    geometryLine("ashfall", 30, jh, 30, BLOCK.AIR, "fox-one", 200)));
  check("P-2: after a carve-back the record stands AIR and the pack holds the placed type",
    afterBack.get("ashfall").get(`30,${jh},30`) === BLOCK.AIR &&
    materialCount(ecoJ, BLOCK.CRYSTAL) === 1 && materialCount(ecoJ, jBase) === 0);
}
"""
patch(t, old, new)
print("all patches applied")
