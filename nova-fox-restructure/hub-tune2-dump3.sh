#!/bin/bash
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== test intercept block ==="; sed -n '3300,3360p' test3.mjs
echo "=== test imports ==="; sed -n '1,60p' test3.mjs
echo "=== test game3 read? ==="; grep -n "game3" test3.mjs | head -n 20
echo "=== guardian tests ==="; grep -n "guardian\|_guardianTick\|boss" test3.mjs | head -n 40
echo "=== fight action tests ==="; grep -n "monsterAction\|fightEvents\|lunge" test3.mjs | head -n 40
echo "=== build3 parts ==="; grep -n "world\|game3" build3.py | head -n 30
echo "=== game3 world imports ==="; grep -n "FAMILIAR_RANGE_CELLS\|from \"./world" game3.js | head
grep -n "monsterMeshYaw\|heading" game3.js world.js | head
