#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== sizes =="
wc -c $A/game3.js $A/world.js $A/economy.js $A/page3.html $A/banter.js $A/build3.py | head -10
echo "== game3.js: transit/warp/rift anchors =="
grep -n 'warp\|crossThroughRift\|riftLinks\|transit\|pocket' $A/game3.js | head -60
echo "== world.js: familiar/aggro/damage anchors =="
grep -n 'aggro\|grudge\|damage\|hurt\|strike\|familiar' $A/world.js | head -50
