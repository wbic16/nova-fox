#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== stone/heart in world.js ====="
grep -n 'Stone\|stone\|Heart\|heart' $A/world.js | head -40
echo "===== stone/heart in game3.js ====="
grep -n 'Stone\|Heart' $A/game3.js | head -40
echo "===== guardian spawn/hp in world.js ====="
grep -n 'guardian' $A/world.js | head -30
