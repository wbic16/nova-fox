#!/bin/bash
set +e
cd ~/nf-repo/builds/demo95 || exit 9
echo "=== TABLES ==="; sed -n '385,400p;505,550p' world.js
echo "=== riseKind chain ==="; sed -n '1335,1370p' world.js
echo "=== rises helpers ==="; sed -n '3370,3445p' world.js
echo "=== spawnMonster ==="; grep -n "spawnMonster" world.js | head -5; sed -n '2345,2420p' world.js
echo "=== monsterVisible ==="; grep -n "monsterVisible" world.js | head -3
echo "=== realmSurfaceCount ==="; sed -n '2195,2230p' world.js
echo "=== strikeMonster ==="; sed -n '2420,2510p' world.js
echo "=== fightTick spit ==="; sed -n '2510,2560p' world.js
echo "=== generic kind lists (grep) ==="; grep -n 'kind === "stratum"' world.js
echo "=== noteSeen lists ==="; grep -n "_noteSeen" world.js | head -30
echo "=== hunt tick generic ==="; grep -n 'm.kind === "surface"' world.js | head -40
echo "=== carryMonster ==="; grep -n "carryMonster" world.js | head -3
echo "=== local rise ==="; grep -n "local.*rise\|riseMonster\|spawnMonster(\"surface\"\|\"surface\")" world.js | head -20
