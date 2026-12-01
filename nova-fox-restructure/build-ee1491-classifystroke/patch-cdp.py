#!/usr/bin/env python3
import pathlib, sys
p = pathlib.Path(sys.argv[1])
src = p.read_text()
old = """  // Vertices in draw order, STARTING MID-EDGE (the base's midpoint):
  // a stroke that starts exactly on a vertex can lose that vertex's
  // corner to classifyStroke's closing seam (demo21 round-B, EE 976).
  const triVerts = [[460, 420], [620, 420], [460, 220], [300, 420], [460, 420]];
"""
new = """  // Vertices in draw order, STARTING ON A VERTEX (the base's right
  // corner): a stroke that starts exactly on a vertex used to lose
  // that vertex's corner to classifyStroke's closing seam (demo21
  // round-B, EE 976). The seam fix (EE 1491, demo95) counts the
  // wrap-around turn, so the vertex start is the live regression
  // pin for the seam — the old mid-edge workaround is retired.
  const triVerts = [[620, 420], [460, 220], [300, 420], [460, 420], [620, 420]];
"""
assert src.count(old) == 1, f"old block count = {src.count(old)}"
p.write_text(src.replace(old, new))
print("cdp_test3.mjs patched")
