#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 9
echo "=== spawnMonster 2042-2135 ==="; sed -n '2042,2135p' world.js
echo "=== _realmSurfaceCount 1928-1945 ==="; sed -n '1928,1945p' world.js
echo "=== strikeMonster 2135-2275 ==="; sed -n '2135,2275p' world.js
echo "=== rise helpers 3060-3120 ==="; sed -n '3060,3120p' world.js
echo "=== snare/hunt splits 1520-1800 key ==="; sed -n '1520,1720p' world.js
echo "=== disengage 1600-1660 & 1950-1990 ==="; sed -n '1950,1990p' world.js
echo "=== guardianTick 2300-2420 ==="; sed -n '2300,2420p' world.js
echo "=== steps helpers flicker/husk/bracehold ==="; grep -n "FLICKER_BURST\|FLICKER_STOP\|flickerCycle\|huskSteps\|braceholdSteps\|snaredSteps\|function.*Steps" world.js; sed -n '3030,3065p' world.js
echo "=== role/pack ==="; grep -n "role.*stalker\|pack\|strike share\|aggro.*share\|solitary" world.js | head -60
echo "=== game3 intros ==="; grep -n "MONSTER_INTROS" game3.js; r=$(grep -n "MONSTER_INTROS" game3.js | head -1 | cut -d: -f1); sed -n "$((r)),$((r+70))p" game3.js
echo "=== game3 wisp spawn & mesh ==="; sed -n '165,180p' game3.js; grep -n "buildMonsterMesh" game3.js | head
echo "=== delta river / channel / carve ==="; sed -n '830,875p' world.js; grep -n "river\|channel\|carve\|water\|WATER" world.js | head -60
echo "=== build3.py head/outputs ==="; sed -n '1,120p' build3.py
echo "=== test imports ==="; sed -n '1,50p' test3.mjs
