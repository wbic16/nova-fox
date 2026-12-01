#!/bin/bash
set +e
echo "=== DIAG6 START ==="
for n in 107 112 113; do echo "build$n ok=$(grep -c '  ok  ' /tmp/c$n.txt) fail=$(grep -c 'FAIL' /tmp/c$n.txt)"; grep -n "slope probe" /tmp/c$n.txt; grep -n "narration is embedded" /tmp/c$n.txt; grep -n "beyond subspace" /tmp/c$n.txt; done
cd ~/nf-repo || exit 1
echo "--- deltaRiver def ---"
grep -n "function deltaRiver\|deltaRiver =" builds/demo105/world.js builds/demo105/game3.js | head
grep -n -A8 "export function deltaRiver" builds/demo105/world.js | head -20
echo "--- nfLegSlope went-down source ---"
grep -n "went down" builds/demo105/game3.js | head
grep -n -B5 -A15 "went down mid-probe" builds/demo105/game3.js | head -50
echo "--- test3 narration pins audio ---"
grep -n "BEAT-wash\|BEAT-sandmelt\|EXPECTED\|manifest" builds/demo105/test3.mjs | head -20
echo "=== DIAG6 DONE ==="
