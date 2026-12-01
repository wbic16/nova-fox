#!/usr/bin/env python3
# EE 1029 (demo33 reconstruction) — the two manual corrections that
# were applied by hand to the original demo32 harness after the
# round-1 script (see BUILD report): (1) the economy edit's stray
# double-quote after the template literal; (2) the measureTerrain
# extraction's extra closing paren. Folded in as a script so the
# reconstruction is fully scripted and reproducible.
import sys

P = "/home/wbic16/nf-repo/builds/demo33/cdp_test3.mjs"
s = open(P).read()

def rep(old, new, label):
    global s
    n = s.count(old)
    if n != 1:
        print(f"ANCHOR FAIL {label}: count={n}")
        sys.exit(1)
    s = s.replace(old, new)
    print(f"ok {label}")

rep("e.credits === 0; })()\") === true,",
    "e.credits === 0; })()`) === true,",
    "economy stray quote")
rep("  })()`));\n  const terrain = await measureTerrain();",
    "  })()`);\n  const terrain = await measureTerrain();",
    "measureTerrain extra paren")

open(P, "w").write(s)
print("WROTE", P)
