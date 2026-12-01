#!/bin/bash
set +e
D=~/nf-build-ee1690/builds/demo159
echo "=== monsterWorldPos ==="
grep -n "function monsterWorldPos" $D/game3.js
L=$(grep -n "function monsterWorldPos" $D/game3.js | head -1 | cut -d: -f1)
sed -n "$((L-2)),$((L+25))p" $D/game3.js
echo "=== familiarSeen ==="
grep -n "function familiarSeen\|familiarSeen =" $D/game3.js $D/world.js | head
L2=$(grep -n "function familiarSeen" $D/game3.js | head -1 | cut -d: -f1)
[ -n "$L2" ] && sed -n "$((L2-2)),$((L2+30))p" $D/game3.js
echo "=== Captain constants in world.js ==="
grep -n "CAPTAIN" $D/world.js | head -40
echo "=== Captain constants in game3.js ==="
grep -n "CAPTAIN" $D/game3.js | head -20
echo "=== DIAG6 DONE ==="
