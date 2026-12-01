#!/bin/bash
set +e
echo "=== CONSUMER EE1563 FGAME87 BUILD v3 (MANIFEST resolve + rebuild + unit) START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
WT=~/nf-consumer-ee1563
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD)"
python3 /tmp/resolve87.py /tmp/mrg-MANIFEST.out /tmp/res-MANIFEST.out
echo "manifest_markers_left=$(grep -c -E '^(<<<<<<<|=======|>>>>>>>|\|\|\|\|\|\|\|)' /tmp/res-MANIFEST.out)"
cp /tmp/res-MANIFEST.out audio/narration-audio-joy/MANIFEST.md; echo "manifest_copied=$?"
echo "rows: dance=$(grep -c 'beat-dance' audio/narration-audio-joy/MANIFEST.md) wash=$(grep -c 'beat-wash' audio/narration-audio-joy/MANIFEST.md) sandmelt=$(grep -c 'beat-sandmelt' audio/narration-audio-joy/MANIFEST.md)"
git status --porcelain -- audio
echo "--- verify markers in demo108 ---"
grep -c "BEAT-dance" builds/demo108/game3.js builds/demo108/test3.mjs builds/demo108/build3.py
grep -c "BEAT-wash" builds/demo108/game3.js; grep -c "BEAT-sandmelt" builds/demo108/game3.js
grep -c "HUM_ROOT_HZ" builds/demo108/world.js builds/demo108/game3.js builds/demo108/test3.mjs
grep -c "ATTACK_ANIM_SCALE" builds/demo108/game3.js
grep -o "NF_SHIP_EE:[0-9]*" builds/demo108/game3.js | sort | uniq -c
sed -n '85,95p' builds/demo108/build3.py
grep -n "REALM_TERRAIN, deltaRiver" builds/demo108/test3.mjs | head -2
node --check builds/demo108/game3.js && echo "game3_check_ok"
node --check builds/demo108/world.js && echo "world_check_ok"
echo "--- BUILD demo108 (build3.py --lite) ---"
cd builds/demo108 || exit 1
python3 build3.py --lite > /tmp/build108c.log 2>&1; echo "build_exit=$?"
tail -25 /tmp/build108c.log
grep -i -E "narration:|NOT FOUND" /tmp/build108c.log | head -10
ls -la index.html lite.html 2>/dev/null
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -c "BEAT-dance" index.html
sha256sum index.html lite.html
echo "--- UNIT on merged demo108 ---"
node test3.mjs > /tmp/unit-ee1563c.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1563c.log | tail -5; tail -3 /tmp/unit-ee1563c.log
cd "$WT"; echo "wt_status_count=$(git status --porcelain | wc -l)"; git status --porcelain | grep -v 'builds/demo108' | head -10
echo "=== BUILD v3 DONE ==="
