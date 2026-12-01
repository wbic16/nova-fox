#!/bin/bash
D=/home/wbic16/nf-repo/builds/demo116
echo "=== build3.py head"
sed -n '1,80p' $D/build3.py
echo "=== game3 imports of world"
grep -n "from \"./world" $D/game3.js | head; grep -n "FLICKER_BURST_TICKS\|monsterVisible" $D/game3.js | head -10
echo "=== sync start 5247-5330"
sed -n '5247,5330p' $D/game3.js
echo "=== cuteMotion"
grep -n "function cuteMotion" $D/game3.js
sed -n "$(grep -n 'function cuteMotion' $D/game3.js | cut -d: -f1),+40p" $D/game3.js
echo "=== mesa test section sample"
grep -n "mesa:" $D/test3.mjs | head -20
sed -n "$(grep -n 'mesa: the mesh' $D/test3.mjs | head -1 | cut -d: -f1),+12p" $D/test3.mjs
echo "=== how tests read game3 source"
grep -n "game3\|readFileSync" $D/test3.mjs | head -20
echo "=== accel model in world: monster step velocity"
sed -n '400,440p' $D/world.js
grep -n "MONSTER_CEILING\|_accel\|vx\|heading" $D/world.js | sed -n '1,40p'
