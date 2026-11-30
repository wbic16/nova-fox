#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== strike dispatch (keydown + mouse) ====="
grep -n 'BIND.strike\|tryStrike()' $A/game3.js | head -12
echo "===== keydown handler region ====="
sed -n '6580,6640p' $A/game3.js
echo "===== palette apply ====="
grep -n 'function applyPalette\|curPal\|let pal\|pal = paletteFor\|paletteFor(' $A/game3.js | head -8
echo "===== page3 anchors ====="
grep -n 'id="purse"\|id="introcard"\|id="powerup"\|id="toast"\|id="skills"' $A/page3.html
grep -n '#introcard\|#toast {' $A/page3.html | head -6
