#!/bin/bash
D=~/nf-ship66/builds/demo66
echo "=== game3 mesh 3117-3300 ==="; sed -n '3117,3300p' $D/game3.js
echo "=== snare in game3 ==="; grep -n "snare\|SNARE" $D/game3.js | head -n 60
echo "=== bright charm ==="; grep -n -i "bright\|charm\|glimpse" $D/game3.js $D/world.js | head -n 80
echo "=== strikeMonster callers game3 ==="; grep -n "strikeMonster\|guardianStrikeDamage" $D/game3.js $D/world.js $D/test3.mjs | head -n 60
