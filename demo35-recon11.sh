#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== BINDING_ACTIONS 1040-1090 ====="
sed -n '1040,1095p' $A/game3.js
echo "===== hurtPlayer ====="
grep -n 'function hurtPlayer' $A/game3.js
sed -n "$(grep -n 'function hurtPlayer' $A/game3.js | cut -d: -f1),+30p" $A/game3.js
echo "===== charms ====="
grep -n 'charms\.\|wardCharge\|isWarded' $A/game3.js | head -25
