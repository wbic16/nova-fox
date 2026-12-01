#!/bin/bash
set +e
cd ~/nf-consumer-ee1693/builds/demo160 || exit 1
echo "--- game3.js 14380-14420 (guardian export helper) ---"
sed -n '14380,14420p' game3.js
echo "--- game3.js 14625-14645 (encounterState) ---"
sed -n '14625,14645p' game3.js
echo "--- monsterWorldPos 5827-5845 ---"
sed -n '5827,5845p' game3.js
echo "--- monster fields px/py in world.js ---"
grep -n "px:\|py:\|m\.px\|m\.py" world.js | head -12
echo "--- phase field on guardian/boss ---"
grep -n "phase" world.js | grep -i "boss\|guardian" | head -5
grep -n "g\.phase\|m\.phase\|\.phase" game3.js | head -8
echo "=== RECON5 DONE ==="
