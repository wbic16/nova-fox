#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "--- NOVA_FOX3 exposure in game3.js ---"
grep -n "window.NOVA_FOX3\|NOVA_FOX3 =" builds/demo105/game3.js | head
grep -n "state:" builds/demo105/game3.js | head -20
echo "--- state fields near exposure ---"
grep -n -A40 "NOVA_FOX3" builds/demo105/game3.js | sed -n '1,120p'
echo "--- dead / health fields ---"
grep -n "w.dead\|\.dead\b\|deadCause\|lastDamage\|fallDist\|health" builds/demo105/game3.js | head -80
echo "--- nfWalkFailLine ---"
grep -n -B5 -A30 "nfWalkFailLine" builds/demo105/game3.js | head -120
echo "--- nfLegSlope snippet ---"
grep -n "function nfLegSlope\|nfLegSlope" builds/demo105/game3.js | head
echo "--- familiarSeen / monsterVisible / visionReveals in world.js ---"
grep -n "familiarSeen\|monsterVisible\|visionReveals" builds/demo105/world.js builds/demo105/game3.js | head -40
grep -n -A15 "visionReveals" builds/demo105/world.js | head -60
echo "--- check function definition in cdp_test3 ---"
grep -n "function check\|const check" builds/demo105/cdp_test3.mjs | head
grep -n -A10 "function check" builds/demo105/cdp_test3.mjs | head -30
echo "--- evalJs def ---"
grep -n "evalJs" builds/demo105/cdp_test3.mjs | head -5
sed -n '1,120p' builds/demo105/cdp_test3.mjs
echo "=== INSPECT DONE ==="
