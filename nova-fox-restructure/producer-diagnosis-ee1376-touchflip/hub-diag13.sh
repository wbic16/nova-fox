#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== crossHome / realm refs 950-1375 ==="
sed -n '950,1375p' cdp_test3.mjs | grep -n "crossHome\|realm\|dungeon\|Dungeon\|DUNGEON" | head -40
echo "=== strike section start ==="
L=$(grep -n "strike hint: nothing stands" cdp_test3.mjs | cut -d: -f1); echo line=$L; sed -n "$((L-70)),$((L+5))p" cdp_test3.mjs
echo "=== TUNNEL_LEN / RIFT_RANGE ==="
grep -n "TUNNEL_LEN\s*=\|RIFT_RANGE\s*=\|RIFT_CARRY_RANGE\s*=" game3.js world.js
echo "=== does fox collide with monsters? grep hurtPlayer/contact in updatePlayer ==="
grep -n "contact\|hurtPlayer" game3.js | head -20
