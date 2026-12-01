#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== FORM-EDITOR-REPORT presence ==="
find . -name 'FORM-EDITOR-REPORT*' -o -name '*FORM*REPORT*' | head
ls builds/demo36/ | head -50
echo "=== formRows usage in game3 ==="
grep -n 'formRows\|parseFormChart\|formChartLine\|formOffLine' builds/demo36/game3.js
echo "=== publish flow ==="
grep -n 'formPublish\|publishForm\|form.*insert\|insert.*form' builds/demo36/game3.js | head -30
echo "=== remote/other fox form rendering ==="
grep -n 'remoteForm\|otherFox\|formSprite\|drawPortrait' builds/demo36/game3.js | head -40
echo "=== page3 form editor section ==="
sed -n '615,700p' builds/demo36/page3.html
echo "=== form unit check count ==="
grep -c 'check("form' builds/demo36/test3.mjs; grep -c 'check(`form' builds/demo36/test3.mjs
echo "=== cdp form check count ==="
sed -n '1494,1620p' builds/demo36/cdp_test3.mjs | grep -c 'check('
sed -n '1494,1620p' builds/demo36/cdp_test3.mjs | grep 'check('
echo "=== NOVA_FOX3 form handles ==="
grep -n 'formStanding\|formApply\|formWorld\|formExamples\|formState' builds/demo36/game3.js | head -20
