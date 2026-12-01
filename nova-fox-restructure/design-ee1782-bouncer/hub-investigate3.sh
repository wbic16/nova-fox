#!/bin/bash
set -u
W=/tmp/nf176
echo "===== all kind string literals world.js ====="
grep -n '"flicker"\|"glimmer"\|"guardian"\|"pillar"\|"mesa"\|"whistler"' $W/world.js | head -n 200
echo "===== seed/spawn functions world.js ====="
grep -n "function seed\|function spawn\|seedMonster\|spawnMonster\|realm.*monster\|monster.*realm" $W/world.js | head -n 200
echo "===== FIGHT_STAGE_TICKS / FIGHT_ACTION / MONSTER_ACCEL / CEILING ====="
grep -n "FIGHT_STAGE_TICKS\|FIGHT_ACTION_BASE_TICKS\|MONSTER_ACCEL\|MONSTER_CEILING\|FIGHT_STAGE_NAMES\|STAGE_NAMES" $W/world.js | head -n 200
echo "===== HP tables ====="
grep -n "hp\b\|HP\b" $W/world.js | grep -i "monster\|kind\|flicker\|glimmer\|guardian\|pillar\|mesa" | head -n 200
echo "===== bounce/hop/spring/jump in world+game3 ====="
for f in world.js game3.js; do echo "-- $f"; grep -n -i "bounce\|hopping\|hop\b\|spring\|apex\|hang" $W/$f | head -n 120; done
echo "===== GRAVITY ====="
for f in world.js game3.js test3.mjs; do echo "-- $f"; grep -n -i "gravity\|GRAVITY" $W/$f | head -n 120; done
