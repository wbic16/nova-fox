#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== sprite in game3 ====="
grep -n 'sprite\|Sprite' $A/game3.js | head -20
echo "===== tile() definition ====="
grep -n 'function tile' $A/game3.js
sed -n '1790,1915p' $A/game3.js
