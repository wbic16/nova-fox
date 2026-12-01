#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== game3.js: accrue/entitlement/redeem =="
grep -n 'accrue(\|entitlement\|redeem\|verifyKey\|paid' $A/game3.js | head -40
echo "== game3.js: inscription kinds applied =="
grep -n 'applyInsc\|case "\|kind ===\|"break"\|"carve"\|"grav' $A/game3.js | head -40
echo "== world.js: chisel =="
grep -n 'chisel' $A/world.js | head -20
echo "== game3.js: syncHud =="
grep -n 'function syncHud' $A/game3.js
echo "== sfx list =="
grep -n 'sfx = \|sfx\.