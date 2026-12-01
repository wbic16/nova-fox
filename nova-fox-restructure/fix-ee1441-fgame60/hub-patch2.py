#!/usr/bin/env python3
import pathlib
root = pathlib.Path.home() / "nf-ee1427" / "builds" / "demo88"
wp = root / "world.js"
w = wp.read_text()

old = """    const href = heightAt(DUNGEON.realm, D.shaftX + 1, D.shaftZ + 1);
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
"""
new = """    const href = heightAt(DUNGEON.realm, D.shaftX + 1, D.shaftZ + 1);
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
"""
assert w.count(old) == 1, w.count(old)
w = w.replace(old, new)
wp.write_text(w)
print("world.js headroom guard added")
