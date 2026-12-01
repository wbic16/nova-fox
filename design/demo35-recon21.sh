#!/bin/bash
A=/home/wbic16/nf-env/areas/demo35/engine/integration
echo "===== stepJoy body ====="
sed -n "$(grep -n 'function stepJoy' $A/game3.js | cut -d: -f1),+30p" $A/game3.js
echo "===== field guide block ====="
sed -n '5108,5165p' $A/game3.js
echo "===== updateGuardianEncounter ====="
sed -n "$(grep -n 'function updateGuardianEncounter' $A/game3.js | cut -d: -f1),+45p" $A/game3.js
echo "===== sfx.tone def ====="
grep -n 'tone(' $A/game3.js | head -4
sed -n "$(grep -n '  tone(' $A/game3.js | head -1 | cut -d: -f1),+12p" $A/game3.js
