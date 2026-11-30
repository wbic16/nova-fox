#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== realm look 1985-2012 ====="
sed -n '1985,2012p' $A/game3.js
echo "===== motes 4040-4130 ====="
sed -n '4040,4130p' $A/game3.js
echo "===== click paths ====="
sed -n '6395,6410p' $A/game3.js
sed -n '6938,6958p' $A/game3.js
echo "===== HOME_PALETTE + nova row ====="
grep -n 'HOME_PALETTE' $A/world.js | head -3
sed -n "$(grep -n 'export const HOME_PALETTE' $A/world.js | cut -d: -f1),+8p" $A/world.js
echo "===== buildMonsterMesh sig ====="
grep -n 'function buildMonsterMesh' $A/game3.js
echo "===== powerup id ====="
grep -n 'powerup' $A/page3.html $A/game3.js | head -6
