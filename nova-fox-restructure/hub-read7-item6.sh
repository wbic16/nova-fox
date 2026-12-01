#!/bin/bash
D=~/nf-ship66/builds/demo66
echo "=== test pins on intros/mesh/game source ==="; grep -n "MONSTER_INTROS\|introKindKey\|GLIMMER\|buildMonsterMesh\|includes(\"" $D/test3.mjs | grep -i "monster\|intro\|glimmer\|mesh\|husk" | head -n 40
echo "=== P-3 cap test 3025-3080 ==="; sed -n '3025,3080p' $D/test3.mjs
echo "=== P-4 snare tick test 3409-3440 ==="; sed -n '3409,3445p' $D/test3.mjs
echo "=== pack strike test 2800-2870 ==="; sed -n '2800,2870p' $D/test3.mjs
echo "=== audio root ==="; ls ~/nf-ship66/audio/ 2>&1 | head; ls ~/nf-ship66/media/ 2>&1 | head
echo "=== monsterSpeed ==="; sed -n '792,800p' $D/world.js
