#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo98
echo "===RISE==="
grep -n "Rises\|riseKind" "$T/world.js" | head -120
sed -n '1345,1380p' "$T/world.js"
echo "===RISE HELPERS AREA==="
grep -n "function.*Rises\|const.*Rises\|reachRises\|halycon" "$T/world.js" | head -60
sed -n '3385,3480p' "$T/world.js"
echo "===SPAWN hp/role==="
grep -n "spawnMonster" "$T/world.js" | head
sed -n '2355,2430p' "$T/world.js"
echo "===VISIBLE==="
grep -n "function monsterVisible" "$T/world.js"
sed -n '2405,2445p' "$T/world.js"
echo "===CAP/SCAR/FIGHT==="
grep -n "_realmSurfaceCount" "$T/world.js" | head
sed -n '2205,2225p' "$T/world.js"
grep -n "strikeMonster" "$T/world.js" | head -3
sed -n '2485,2510p' "$T/world.js"
grep -n "_fightTick" "$T/world.js" | head
sed -n '2510,2620p' "$T/world.js"
echo "===KIND LISTS==="
grep -n "reach\|bloom" "$T/world.js" | head -80
echo "===SNARE/PACE lists==="
sed -n '1745,1810p' "$T/world.js"
sed -n '1945,1990p' "$T/world.js"
