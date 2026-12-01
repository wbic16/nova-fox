#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== panelControls menu full ==="; sed -n '7697,7712p' $D/game3.js
echo "=== refreshMenuStates ==="; grep -n "function refreshMenuStates" $D/game3.js; sed -n "$(grep -n 'function refreshMenuStates' $D/game3.js | cut -d: -f1),+16p" $D/game3.js
echo "=== strike damage sites ==="; grep -n "hp -=\|damage\|strikeDamage\|DMG" $D/game3.js | head -25
echo "=== HUD elements in page3 ==="; grep -n "id=\"purse\|id=\"hud\|class=\"hud" $D/page3.html | head -15
echo "=== test3 module import idiom ==="; grep -n "shiplog\|gdial" $D/test3.mjs | head -12
echo "=== nf-unit ==="; cat /home/wbic16/nf-env/bin/nf-unit.sh
