#!/bin/bash
set +e
cd ~/nf-repo/builds/demo98 || exit 9
echo "=== world fight tables ==="
sed -n '385,400p;510,560p' world.js
echo "=== riseKind chain ==="
grep -n "reachRises\|bloomRises\|riseKind\|realmId ===" world.js | head -n 80
sed -n '1345,1385p' world.js
echo "=== rises funcs ==="
grep -n "export function.*Rises" world.js
sed -n '3460,3490p' world.js
echo "=== generic lists grep reach ==="
grep -n "reach" world.js | head -n 120
echo "=== monsterVisible ==="
sed -n '2405,2445p' world.js
echo "=== spawnMonster ==="
sed -n '2355,2395p' world.js
echo "=== scar ==="
sed -n '2490,2515p' world.js
echo "=== fightTick range ==="
grep -n "const range" world.js
sed -n '2545,2565p' world.js
echo "=== realmSurfaceCount ==="
sed -n '2205,2225p' world.js
