#!/bin/bash
D=/home/wbic16/nf-repo/builds/demo116
echo "=== buildMonsterMesh start"
grep -n "function buildMonsterMesh" $D/game3.js
sed -n "$(grep -n 'function buildMonsterMesh' $D/game3.js | cut -d: -f1),+35p" $D/game3.js
echo "=== buildMonsterMesh end / mats collection"
awk 'NR>=5080 && NR<=5245' $D/game3.js | grep -n "mats\|userData\|traverse\|return g" 
sed -n '5180,5245p' $D/game3.js
echo "=== world disengage"
grep -n "_disengage\|disengagedAt\|engaged = false" $D/world.js | head -20
echo "=== tick duration"
grep -n "650\|TICK_MS\|tickMs" $D/world.js | head -10
echo "=== test tail structure"
grep -n "mesa: the view\|source pin" $D/test3.mjs | tail -8
sed -n '8312,8340p' $D/test3.mjs
tail -30 $D/test3.mjs
