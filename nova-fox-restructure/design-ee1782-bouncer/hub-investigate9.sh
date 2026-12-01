#!/bin/bash
set -u
C=4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c
cd ~/nf-repo || exit 1
echo "=== gravityStep anywhere at stamp ==="
git grep -n "gravityStep" $C -- builds/demo176/ 2>&1 | grep -v "_built_module\|index.html\|\.phext" | head -20
echo "=== GRAV_BASE ==="
git grep -n "GRAV_BASE" $C -- builds/demo176/world.js builds/demo176/game3.js builds/demo176/*.js 2>&1 | head -20
W=/tmp/nf176
echo "===== strikeMonster death 3345-3430 world.js ====="
sed -n '3345,3430p' $W/world.js
echo "===== test imports gravityStep line ====="
grep -n "gravityStep" $W/test3.mjs | head -5
sed -n '118,130p' $W/test3.mjs
