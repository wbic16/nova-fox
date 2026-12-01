#!/bin/bash
sed -n '1944,1956p' /home/wbic16/nf-repo/builds/demo36/cdp_test3.mjs | cat -A | head -14
python3 - <<'PYEOF'
lines = open("/tmp/demo36-ee1051-console.log", encoding="utf-8").read().split("\n")
# the FAIL detail block: lines after the FAIL slope-dy line (index 208 zero-based 208?)
for i, l in enumerate(lines):
    if "height gate met" in l and l.startswith("FAIL"):
        print("FAIL line idx", i, repr(l))
        for j in range(i + 1, min(i + 5, len(lines))):
            print(j, repr(lines[j]))
PYEOF
node -e '
const slopeOut = "rift-slope: the steepest rise within one rift reach.\n  steepest rise from here, measured off heightAt: 3.00 blocks across the 3.4-block gap (ground 14 \u2192 17).\n  ring feetY is 17.00 \u2014 anchored. walking\u2026\n  PASS  crossed to Ashfall Haven in 0.9s up a 3.00-block rise; closest approach 1.792, |dy| there 1.01.";
const slopeRise = slopeOut.match(/up a ([\d.]+)-block rise/);
const slopeDy = slopeOut.match(/\|dy\| there ([\d.]+)/);
console.log("rise:", JSON.stringify(slopeRise), "dy:", JSON.stringify(slopeDy));
console.log("riseNum:", slopeRise && Number(slopeRise[1]), "dyNum:", slopeDy && Number(slopeDy[1]));
console.log("check1:", slopeOut.includes("PASS") && slopeOut.includes("crossed") && !!slopeRise && Number(slopeRise[1]) >= 2.4);
console.log("check2:", !!slopeDy && Number(slopeDy[1]) < 2.4);
'
