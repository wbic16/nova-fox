#!/bin/bash
set +e
echo "=== CONSUMER EE1591 FIX2: resolve the single conflict hunk inside the merge-file output ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- import evidence: merged (all non-conflict hunks applied) vs post-D1-only ---"
grep -n "isSandBearingAt" /tmp/c1591-merged | head -4
grep -n "isSandBearingAt" /tmp/c1591-postd1.mjs | head -4
grep -n "newThermalField" /tmp/c1591-merged | head -3
python3 - <<'PYEOF'
lines = open('/tmp/c1591-merged').read().split("\n")
# 1-based: marker<<<<<<< at 12354, ======= at 12407, >>>>>>> at 12532, shared } at 12533
assert lines[12353].startswith("<<<<<<<"), lines[12353]
assert lines[12406].startswith("======="), lines[12406]
assert lines[12531].startswith(">>>>>>>"), lines[12531]
assert lines[12532] == "}", repr(lines[12532])
head = lines[:12353] + lines[12354:12406]  # through line 12353, skip marker, + D1 side (lines 12355..12406)
other = lines[12407:12531]      # blank + XS1 block (lines 12408..12531)
tail = lines[12532:]            # shared } + blank + console + exit
out = "\n".join(head + ["}"] + other + tail)
open('/tmp/c1591-resolved2.mjs','w').write(out)
print("resolved2_lines", out.count("\n")+1)
print("D1 pins:", out.count("D1 pin"), "XS-1 pins:", out.count("XS-1 pin"), "mesa:", out.count("mesa:"))
print("markers:", out.count("<<<<<<<"), out.count(">>>>>>>"))
PYEOF
node --check /tmp/c1591-resolved2.mjs 2>&1 && echo "resolved2 syntax OK" || { echo "RESOLVED2 SYNTAX FAIL — NOT COPYING"; exit 3; }
cd ~/nf-consumer-ee1591/builds/demo120 || exit 1
cp /tmp/c1591-resolved2.mjs test3.mjs
python3 build3.py > /tmp/c1591-build3.log 2>&1; echo "build_exit=$?"
tail -4 /tmp/c1591-build3.log
for f in game3.js world.js test3.mjs; do node --check $f 2>&1 && echo "check $f OK"; done
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
node test3.mjs > /tmp/unit-fix2-ee1591.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-fix2-ee1591.log | tail -3
grep -nE "FAIL|not ok" /tmp/unit-fix2-ee1591.log | head -10; echo "fail_grep_done"
echo "=== FIX2 DONE ==="
