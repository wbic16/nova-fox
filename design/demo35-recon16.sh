#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== tick loop start (find for-monsters) ====="
grep -n 'for (const m of this.monsters)' $A/world.js | head -3
sed -n '895,935p' $A/world.js
echo "===== DUNGEON ====="
sed -n '255,290p' $A/world.js
echo "===== inTheHall ====="
grep -n 'function inTheHall' $A/world.js
sed -n "$(grep -n 'function inTheHall' $A/world.js | cut -d: -f1),+8p" $A/world.js
