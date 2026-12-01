#!/bin/bash
set +e
echo "=== DIAG2 CODE PATHS demo109 ==="
cd ~/nf-repo || exit 1
F=builds/demo109/cdp_test3.mjs
echo "--- slope leg grep ---"
grep -n "rift-slope\|foxSnapBefore\|slopeSnap\|foxSnap" "$F"
echo "--- slope leg full block ---"
START=$(grep -n "slope probe crosses" "$F" | head -1 | cut -d: -f1)
echo "leg_start_line=$START"
sed -n "$((START-45)),$((START+25))p" "$F" | cat -n
echo "--- diff demo108 vs demo109 cdp (unified) ---"
diff -u builds/demo108/cdp_test3.mjs builds/demo109/cdp_test3.mjs
echo "--- diff -rq demo108 vs demo109 ---"
diff -rq builds/demo108 builds/demo109 | head -20
echo "--- sha key files demo108 vs demo109 ---"
for f in game3.js world.js test3.mjs build3.py index.html page3.html; do echo "$f 108=$(sha256sum builds/demo108/$f | cut -d' ' -f1) 109=$(sha256sum builds/demo109/$f | cut -d' ' -f1)"; done
echo "=== DIAG2 DONE ==="
