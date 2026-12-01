#!/bin/bash
D=/home/wbic16/nf-repo/builds/demo116
sed -n '205,300p' $D/game3.js
echo "=== intros"
sed -n '5100,5150p' $D/game3.js
echo "=== pins on scale line / cuteMotion / intros flicker"
grep -n "sin(now / 260)\|cuteMotion(m, mesh\|THE FLICKER\", epithet\|flicker.*epithet" $D/test3.mjs | head
grep -n "whistle\|Whistle" $D/test3.mjs $D/game3.js $D/world.js | head
echo "=== world flicker section tail"
sed -n '3435,3470p' $D/world.js
echo "=== test imports from world"
sed -n '1,40p' $D/test3.mjs
