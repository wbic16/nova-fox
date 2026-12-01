#!/usr/bin/env python3
# demo34: expose the economy state on the test handle, like state
# and sub already are — the probe's paid-visibility leg drives the
# game's own rendering of a paid purse.
import sys
for d in sys.argv[1:]:
    p = d + "/game3.js"
    s = open(p).read()
    old = "  state, sub, kernels, BACKEND, playerName, standings,"
    new = "  state, sub, kernels, BACKEND, playerName, standings, eco,"
    assert s.count(old) == 1, s.count(old)
    open(p, "w").write(s.replace(old, new))
    print("eco handle added in", d)
