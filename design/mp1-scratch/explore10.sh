#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== hurt fn name ==="; awk 'NR>=3860 && NR<=3922 && /^function |^  function /' $D/game3.js; grep -n "function hurt\|function takeDamage\|function damagePlayer" $D/game3.js
echo "=== KeyX usage ==="; grep -n "KeyX" $D/game3.js $D/page3.html | head -5
echo "=== test3 head imports ==="; sed -n '1,110p' $D/test3.mjs | grep -n "import\|from" | head -20
echo "=== test3 check idiom ==="; grep -n "function check\|let passed\|passed++" $D/test3.mjs | head -6
echo "=== probe-t3 head ==="; sed -n '1,60p' $D/probe-t3.mjs
echo "=== t3-land ==="; cat /home/wbic16/../wbic16/nonexistent 2>/dev/null; head -60 ~/workspace/nova-fox/t3-scratch/t3-land.sh 2>/dev/null || true
