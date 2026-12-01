#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== pieces ====="
grep -n 'piece' $A/game3.js $A/world.js | grep -vi 'pierce' | head -20
echo "===== world.js monster strike + guardian step ====="
sed -n '1040,1165p' $A/world.js
