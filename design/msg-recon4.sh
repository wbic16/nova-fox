#!/bin/bash
cd ~/nf-repo/builds/demo42 || exit 1
echo "== BACKEND consts block =="
sed -n '1150,1200p' game3.js
echo "== gravity line grammar =="
grep -n "gravityShiftLine\|parseGravityScroll" world.js game3.js | head
echo "== tunnel grammar in world.js =="
sed -n '1490,1620p' world.js
