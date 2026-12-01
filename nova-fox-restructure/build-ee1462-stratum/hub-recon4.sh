#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
echo "=== _fightTick rest 2500-2600 ==="; sed -n '2500,2620p' world.js
echo "=== spit range ==="; grep -n "SPIT\|spit" world.js | head -40
echo "=== MONSTER_ACCEL ==="; grep -n "MONSTER_ACCEL\|accel" world.js | head -40
echo "=== hunt lists kinds ==="; grep -n '"undercut"\|"bracehold"' world.js
