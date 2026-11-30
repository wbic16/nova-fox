#!/usr/bin/env python3
# demo34: battleStep reads the world's real aggro fields
# (m.aggro / m.aggroTicks), not an invented aggroUntil.
import sys

def rep(src, old, new, n=1):
    c = src.count(old)
    assert c == n, f"anchor count {c} != {n} for: {old[:70]!r}"
    return src.replace(old, new)

for d in sys.argv[1:]:
    p = d + "/game3.js"
    s = open(p).read()
    s = rep(s,
      '      if (!m.engaged && !(m.aggroUntil > sub.tickCount)) continue;',
      '      if (!m.engaged && !m.aggro) continue;')
    open(p, "w").write(s)
    print("battleStep aggro field fixed in", d)
