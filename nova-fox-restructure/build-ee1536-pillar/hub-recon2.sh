#!/bin/bash
set +e
cd ~/nf-repo/builds/demo99 || exit 9
echo "=== world tables 385-400, 505-560 ==="; sed -n '385,400p;505,560p' world.js
echo "=== riseKind chain ==="; grep -n "riseKind\|braceholdRises\|paleRises\|reachRises" world.js | head -n 80
sed -n '1350,1390p' world.js
echo "=== generic lists ==="; grep -n '"reach"' world.js | head -n 120
echo "=== spawnMonster ==="; grep -n "spawnMonster" world.js | head; sed -n '2330,2430p' world.js
echo "=== monsterVisible ==="; sed -n '2420,2470p' world.js
echo "=== strike scar ==="; sed -n '2440,2500p' world.js
echo "=== fightTick range ==="; grep -n "const range" world.js; sed -n '2555,2570p' world.js
echo "=== Rises defs ==="; sed -n '3395,3510p' world.js
echo "=== game3 hurt/morph ==="; sed -n '330,400p' game3.js
echo "=== game3 eye ==="; grep -n "0xe0d0a0\|reach.*1.35" game3.js | head -n 20; sed -n '4660,4690p' game3.js
echo "=== game3 mesh pale/bracehold ==="; grep -n 'kind === "pale"\|kind === "bracehold"\|kind === "reach"' game3.js | head -n 60
echo "=== game3 intros ==="; grep -n "MONSTER_INTROS\|introKindKey" game3.js | head; sed -n '4875,4930p' game3.js
echo "=== rift lists ==="; grep -n '"pale"' game3.js | head -n 80
echo "=== test imports ==="; sed -n '1,40p' test3.mjs
echo "=== test pale/reach anchors tail ==="; grep -n "THE PALE\|THE REACH\|THE BRACEHOLD" test3.mjs | head
