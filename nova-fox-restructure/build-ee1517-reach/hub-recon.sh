#!/bin/bash
set +e
cd ~/nf-repo/builds/demo97 || exit 9
echo "=== fight tables 505-555 ==="; sed -n '505,555p' world.js
echo "=== MONSTER_ACCEL ==="; grep -n "MONSTER_ACCEL" world.js | head -3; sed -n '388,394p' world.js
echo "=== riseKind chain ==="; grep -n "riseKind" world.js | head; sed -n '1345,1372p' world.js
echo "=== plain realm record ==="; grep -n '"plain"' world.js | head -20
echo "=== seed strings ==="; grep -n 'orchid-flow\|plain-view\|seed:' world.js | head -20
echo "=== spawnMonster hp/role ==="; grep -n 'kind === "bloom"' world.js | head -40
echo "=== scar region ==="; sed -n '2485,2505p' world.js
echo "=== fightTick range ==="; grep -n 'const range = m.kind' world.js
echo "=== monsterVisible ==="; sed -n '2405,2435p' world.js
echo "=== rise helpers ==="; sed -n '3448,3475p' world.js
echo "=== realmSurfaceCount ==="; grep -n "_realmSurfaceCount" world.js | head -3; sed -n '2208,2216p' world.js
echo "=== stratum role line ==="; grep -n 'stratum.*stalker\|"stalker"' world.js | head
echo "=== game3 bloom anchors ==="; grep -n 'bloom' game3.js | head -40
echo "=== test3 stratum section location ==="; grep -n '== THE STRATUM ==\|== THE BLOOM ==\|== THE WITHE ==' test3.mjs
echo "=== test3 import ==="; sed -n '20,30p' test3.mjs
