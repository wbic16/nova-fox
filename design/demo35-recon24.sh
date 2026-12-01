#!/bin/bash
A=/home/wbic16/nf-env/areas/demo35/engine/integration
echo "===== NOVA_FOX3 EE1034 handles ====="
grep -n 'setDragonKilled\|flightState\|NOVA_FOX3' $A/game3.js | head -8
sed -n "$(grep -n 'setDragonKilled' $A/game3.js | head -1 | cut -d: -f1),+6p" $A/game3.js
echo "===== battleOn ====="
grep -n 'battleOn' $A/game3.js | head -5
echo "===== swoosh ====="
grep -n 'swoosh\|swingT' $A/game3.js | head -10
echo "===== inDungeon use ====="
grep -n 'inDungeon(' $A/game3.js | head -3
