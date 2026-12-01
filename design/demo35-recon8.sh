#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== game3 strike action ====="
sed -n '3380,3500p' $A/game3.js
echo "===== world monster step (guardian) ====="
grep -n 'stepMonsters\|monsterStep\|_stepMonster' $A/world.js | head
