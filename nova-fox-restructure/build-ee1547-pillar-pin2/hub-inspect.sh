#!/bin/bash
set +e
cd ~/nf-repo/builds/demo101 || exit 9
echo "--- boss in world.js ---"
grep -n "boss" world.js | head -60
echo "--- hurtSeq in world/game3 ---"
grep -n "hurtSeq" world.js game3.js | head -20
echo "--- guardian hp field: spawnMonster record ---"
sed -n '2339,2420p' world.js
echo "--- monsterVisible ---"
grep -n "monsterVisible" world.js | head
echo "--- state hp/dead in game3/world ---"
grep -n "state\.hp\|state\.dead\|hp:\|dead:" game3.js world.js | head -40
echo "--- encounterState def ---"
grep -n "encounterState" game3.js world.js | head
echo "=== DONE ==="
