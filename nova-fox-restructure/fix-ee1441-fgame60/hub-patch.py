#!/usr/bin/env python3
import pathlib, sys
root = pathlib.Path.home() / "nf-ee1427" / "builds" / "demo88"

# ---- world.js: shaft foothold spiral ----
wp = root / "world.js"
w = wp.read_text()
old_world = """  if (inShaft && y > D.ceilY) {
    // The way down: open air, with one foothold brick per level
    // walking the shaft's perimeter — a spiral you can climb back up,
    // one jump at a time. The center stays open for the drop.
    if (y >= surfaceH) return CARVE;
    const href = heightAt(DUNGEON.realm, D.shaftX + 1, D.shaftZ + 1);
    const PERIM = [[0, 0], [1, 0], [2, 0], [2, 1], [2, 2], [1, 2], [0, 2], [0, 1]];
    const pi = (((href - y) % 8) + 8) % 8;
    const [px, pz] = PERIM[pi];
    if (x - D.shaftX === px && z - D.shaftZ === pz) return BLOCK.BRICK;
    return CARVE;
  }
"""
new_world = """  if (inShaft && y > D.floorY) {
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
    const pi0 = (((href - y) % 8) + 8) % 8;
    let peg = null;
    for (let k = 0; k < PERIM.length; k++) {
      const [cx, cz] = PERIM[(pi0 + k) % PERIM.length];
      if (heightAt(DUNGEON.realm, D.shaftX + cx, D.shaftZ + cz) > y) {
        peg = [cx, cz];
        break;
      }
    }
    if (peg && x - D.shaftX === peg[0] && z - D.shaftZ === peg[1])
      return BLOCK.BRICK;
    return CARVE;
  }
"""
assert w.count(old_world) == 1, f"world old count {w.count(old_world)}"
w = w.replace(old_world, new_world)
wp.write_text(w)
print("world.js patched")

# ---- game3.js: rifts ground at the fox's level underground ----
gp = root / "game3.js"
g = gp.read_text()
old_game = """  const a = riftEnd(state.realm, state.pos.x, state.pos.z, state.yaw);
"""
new_game = """  // F-GAME-60: underground in the Hall, the near end grounds at
  // the FOX'S standing level, not the ring column's heightAt —
  // heightAt over the dungeon is the terrain surface far above
  // the hall floor, so a tune played in the Hall planted its ring
  // up at the surface and riftStep's |dy| < 2.4 walk-through
  // trigger could never fire: the taught port was dead. The
  // evidence is the world's own: inTheHall says the fox is in
  // the Hall, and heightAt at his column stands far above his
  // standing feetY. Above ground (and under inverted gravity,
  // whose standFeetY convention stands as it was) no override
  // passes: riftEnd grounds the ring on its own column exactly
  // as before (the EE 954 slope rule stands untouched).
  const foxFeetY = Math.floor(state.pos.y - 1.01);
  const underHall = state.realm === DUNGEON.realm &&
    sub.gravityOf(state.realm, scrollOfBlock(state.pos.x), scrollOfBlock(state.pos.z)) >= 0 &&
    inTheHall(state.pos.x, state.pos.y, state.pos.z) &&
    heightAt(state.realm, Math.floor(state.pos.x), Math.floor(state.pos.z)) - foxFeetY > 2.4;
  const a = riftEnd(state.realm, state.pos.x, state.pos.z, state.yaw,
    underHall ? foxFeetY : undefined);
"""
assert g.count(old_game) == 1, f"game old count {g.count(old_game)}"
g = g.replace(old_game, new_game)
gp.write_text(g)
print("game3.js patched")
