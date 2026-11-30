#!/usr/bin/env python3
# demo34: fix the inverted tunnel rel — riftEnd's convention is that
# feet rest at feetY + 1 on BOTH surfaces, so with floorY := feetY the
# inverted surface course sits at floorY + 1 (the vault block whose
# underside is the standing plane), not floorY + 3.
import sys

def rep(src, old, new, n=1):
    c = src.count(old)
    assert c == n, f"anchor count {c} != {n} for: {old[:70]!r}"
    return src.replace(old, new)

for d in sys.argv[1:]:
    p = d + "/world.js"
    s = open(p).read()
    s = rep(s,
      "const rel = end.gdir > 0 ? y - end.floorY : end.floorY - y;",
      "const rel = end.gdir > 0 ? y - end.floorY : end.floorY + 1 - y;")
    open(p, "w").write(s)
    print("world.js inverted-rel fixed in", d)
