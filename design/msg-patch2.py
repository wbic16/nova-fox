#!/usr/bin/env python3
"""P-1 unit pins for test3.mjs — anchored insert before the summary."""
import pathlib

D = pathlib.Path.home() / "nf-env/areas/demo43/engine/integration"
p = D / "test3.mjs"
s = p.read_text(encoding="utf-8")

anchor = """console.log(`\\n${pass} passed, ${fail} failed`);"""
assert s.count(anchor) == 1, f"summary anchor count {s.count(anchor)}"

pins = """
// --- P-1: mutable subspace geometry — records, resolver, refusals --------
{
  // The grammar round-trips: a carve line and a raise line.
  const carve = geometryLine("ashfall", 30, 12, 30, BLOCK.AIR, "fox-one", 1234);
  check("P-1: a geometry line is one append-only record per cell",
    carve === "geo|ashfall|30,12,30|0|fox-one|1234");
  const parsed = parseGeometryScroll(carve + "\\n" +
    geometryLine("ashfall", 30, 16, 30, BLOCK.STONE, "fox-two", 2000));
  check("P-1: carve and raise lines parse back to their records",
    parsed.length === 2 && parsed[0].block === BLOCK.AIR &&
    parsed[0].crafter === "fox-one" && parsed[1].block === BLOCK.STONE &&
    parsed[1].ts === 2000);
  // The defensive parse: junk never becomes geometry.
  const junk = parseGeometryScroll([
    "geo|bogus|1,2,3|0|fox|1",          // unknown realm
    "geo|ashfall|1,64,3|0|fox|1",       // y at the world's ceiling
    "geo|ashfall|1,2,3|99|fox|1",       // unknown block id
    "geo|ashfall|1,2,3|0||1",           // no crafter
    "geo|ashfall|1,2,3|0|fox|later",    // no timestamp
    "geo|ashfall|1,2|0|fox|1",          // a cell is three numbers
    "tun|fox|1|a|b",                    // another scroll's line
  ].join("\\n"));
  check("P-1: malformed lines never parse into geometry", junk.length === 0);

  // Replay: last record in scroll order is the cell's truth.
  const res = resolveGeometry([
    ...parseGeometryScroll(geometryLine("ashfall", 30, 12, 30, BLOCK.AIR, "fox-one", 100)),
    ...parseGeometryScroll(geometryLine("ashfall", 30, 12, 30, BLOCK.STONE, "fox-one", 200)),
    ...parseGeometryScroll(geometryLine("ashfall", 31, 12, 30, BLOCK.AIR, "fox-two", 150)),
  ]);
  check("P-1: a crafter's later edit supersedes their earlier one",
    res.get("ashfall").get("30,12,30") === BLOCK.STONE);
  check("P-1: another crafter's cell stands alongside in the same realm",
    res.get("ashfall").get("31,12,30") === BLOCK.AIR);
  const order = resolveGeometry([
    ...parseGeometryScroll(geometryLine("nova", 5, 10, 5, BLOCK.AIR, "fox-two", 300)),
    ...parseGeometryScroll(geometryLine("nova", 5, 10, 5, BLOCK.STONE, "fox-one", 100)),
  ]);
  check("P-1: cross-player conflicts resolve by record order, not by clock",
    order.get("nova").get("5,10,5") === BLOCK.STONE);

  // The record in generation: base world + replayed edits.
  const s = new Subspace();
  s.getScroll("ashfall", 0, 0);
  const h = heightAt("ashfall", 30, 30);
  const before = genChunk(s, "ashfall", 1, 1);
  const at = (data, x, y, z) => chunkBlock(data, x - 16, y, z - 16);
  check("P-1: the probe cell starts as standing ground",
    at(before, 30, h, 30) !== BLOCK.AIR && at(before, 30, h + 4, 30) === BLOCK.AIR);
  const changed = s.applyGeometry(resolveGeometry(parseGeometryScroll(
    geometryLine("ashfall", 30, h, 30, BLOCK.AIR, "fox-one", 100) + "\\n" +
    geometryLine("ashfall", 30, h + 4, 30, BLOCK.STONE, "fox-two", 200))));
  check("P-1: applyGeometry reports the changed cells",
    changed.includes(`ashfall|30,${h},30`) && changed.includes(`ashfall|30,${h + 4},30`));
  check("P-1: applying the same record again changes nothing",
    s.applyGeometry(resolveGeometry(parseGeometryScroll(
      geometryLine("ashfall", 30, h, 30, BLOCK.AIR, "fox-one", 100) + "\\n" +
      geometryLine("ashfall", 30, h + 4, 30, BLOCK.STONE, "fox-two", 200)))).length === 0);
  const after = genChunk(s, "ashfall", 1, 1);
  check("P-1: a carved cell renders as air in a fresh generation",
    at(after, 30, h, 30) === BLOCK.AIR);
  check("P-1: a raised cell renders as its block in a fresh generation",
    at(after, 30, h + 4, 30) === BLOCK.STONE);
  // Permanence: edit -> record -> reload equivalence.
  const s2 = new Subspace();
  s2.getScroll("ashfall", 0, 0);
  s2.applyGeometry(resolveGeometry(parseGeometryScroll(
    geometryLine("ashfall", 30, h, 30, BLOCK.AIR, "fox-one", 100))));
  check("P-1: edit -> record -> reload: the same carve stands",
    at(genChunk(s2, "ashfall", 1, 1), 30, h, 30) === BLOCK.AIR);

  // The write-time playability check: refusals name themselves.
  const d = DUNGEON;
  check("P-1: the Deep Stone will not shape",
    geoEditRefusal("nova", d.deepStone.x, d.deepStone.y, d.deepStone.z, BLOCK.AIR) === "deepstone");
  check("P-1: the Deep Stone's pedestal will not shape",
    geoEditRefusal("nova", d.deepStone.x, d.deepStone.y - 1, d.deepStone.z, BLOCK.AIR) === "deepstone");
  check("P-1: the Hall's structure will not shape",
    geoEditRefusal("nova", d.x0 + 4, d.floorY, d.z0 + 4, BLOCK.AIR) === "hall");
  check("P-1: the Hall's interior air will not fill",
    geoEditRefusal("nova", d.x0 + 4, d.floorY + 3, d.z0 + 4, BLOCK.STONE) === "hall");
  check("P-1: a solid fill in the entrance shaft is a sealing, refused by name",
    geoEditRefusal("nova", d.shaftX, d.ceilY + 3, d.shaftZ, BLOCK.STONE) === "sealed-route");
  check("P-1: carving the shaft's walls seals nothing and stands",
    geoEditRefusal("nova", d.shaftX + 1, d.ceilY + 3, d.shaftZ, BLOCK.AIR) === null);
  const ah = heightAt("ashfall", ARRIVAL.ashfall.x, ARRIVAL.ashfall.z);
  check("P-1: the arrival ground will not shape",
    geoEditRefusal("ashfall", ARRIVAL.ashfall.x, ah, ARRIVAL.ashfall.z, BLOCK.AIR) === "spawn" &&
    geoEditRefusal("ashfall", ARRIVAL.ashfall.x, ah + 1, ARRIVAL.ashfall.z, BLOCK.STONE) === "spawn");
  check("P-1: ordinary ground far from every protection shapes freely",
    geoEditRefusal("ashfall", 30, heightAt("ashfall", 30, 30), 30, BLOCK.AIR) === null &&
    geoEditRefusal("nova", 100, heightAt("nova", 100, 100), 100, BLOCK.AIR) === null);
}

"""
s = s.replace(anchor, pins + anchor)
p.write_text(s, encoding="utf-8")
print("pins inserted")
