#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### WORLD: tables"
grep -n "bouncer" world.js | head -80
echo "##### WORLD: MONSTER_ACCEL block"
grep -n "MONSTER_ACCEL" world.js | head
sed -n '490,560p' world.js
