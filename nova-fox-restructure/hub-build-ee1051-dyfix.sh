#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
python3 - <<'PYEOF'
P = "builds/demo36/cdp_test3.mjs"
src = open(P, encoding="utf-8").read()
old = """    const slopeRise = slopeOut.match(/up a ([\\d.]+)-block rise/);
    const slopeDy = slopeOut.match(/\\|dy\\| there ([\\d.]+)/);"""
new = """    // Capture groups are strict numbers ([\\d]+(\\.[\\d]+)?): a
    // greedy [\\d.]+ also swallows the report's sentence-ending
    // period and Number("1.01.") is NaN (EE 1051 build #17: the
    // probe reported |dy| 1.01 and this check failed on the
    // parse, not the gate).
    const slopeRise = slopeOut.match(/up a ([\\d]+(?:\\.[\\d]+)?)-block rise/);
    const slopeDy = slopeOut.match(/\\|dy\\| there ([\\d]+(?:\\.[\\d]+)?)/);"""
assert src.count(old) == 1, src.count(old)
open(P, "w", encoding="utf-8").write(src.replace(old, new, 1))
print("DYFIX OK")
PYEOF
node --check builds/demo36/cdp_test3.mjs && echo CHECK_OK
cd builds/demo36 && node test3.mjs > /tmp/demo36-unit2.log 2>&1; echo "unit_exit=$?"; tail -1 /tmp/demo36-unit2.log
