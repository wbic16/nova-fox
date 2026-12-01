#!/bin/bash
set +e
echo "=== DIAG3 FOXVISION + HARNESS DIFF START ==="
cd ~/nf-repo || exit 1
echo "--- harness diff stat ---"
diff builds/demo103/cdp_test3.mjs builds/demo105/cdp_test3.mjs > /tmp/hdiff.txt; echo "diff_lines=$(wc -l < /tmp/hdiff.txt)"; cat /tmp/hdiff.txt | head -200
echo "--- diff -rq demo103 vs demo105 (non-asset) ---"
diff -rq builds/demo103 builds/demo105 2>/dev/null | grep -v -E 'assets/|index.html|_built_module|lite.html' | head -40
echo "--- beyond-range leg demo105 ---"
grep -n "beyond subspace range" builds/demo105/cdp_test3.mjs
grep -n -B8 -A8 "beyond subspace range" builds/demo105/cdp_test3.mjs
echo "--- beyond-range leg demo103 ---"
grep -n -B8 -A8 "beyond subspace range" builds/demo103/cdp_test3.mjs
echo "--- out-of-phase leg demo105 (pin check) ---"
grep -n -B2 -A6 "out of phase" builds/demo105/cdp_test3.mjs | head -60
echo "--- world.js monsterVisible / spawn phase / tick ---"
grep -n "FAMILIAR_RANGE_CELLS =" builds/demo105/world.js | head
grep -n "phase.*hash\|_monsterSeq" builds/demo105/world.js | head
grep -n "m.phase = (m.phase" builds/demo105/world.js | head
grep -n "function monsterVisible\|monsterVisible" builds/demo105/world.js | head
echo "--- do audio/attack deltas touch foxvision path? file lists ---"
git diff --name-only 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b origin/ee1551-audio-cues -- builds/demo104 2>/dev/null | grep -v -E 'index|_built|assets' 
git diff --name-only 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b origin/ee1551-attack-anim -- builds/demo104 2>/dev/null | grep -v -E 'index|_built|assets'
echo "=== DIAG3 DONE ==="
