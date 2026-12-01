#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 9
grep -n "MONSTER_TURN_RAD_PER_TICK\|REENGAGE_CLOSE_CELLS\|DISENGAGE_HARD_MULT\|AGGRO_TICKS =" world.js | head
grep -n "headingAimCell\|turnHeadingToward" world.js | head -5
sed -n '340,375p' world.js
echo "--- build3 outputs ---"; grep -n "index.html\|lite.html\|_built_module\|write_text\|NF_SHIP_EE\|stamp" build3.py | head -40
echo "--- game3 buildMonsterMesh kinds ---"; sed -n '4533,4650p' game3.js | grep -n "kind\|bracehold\|husk\|flicker" | head -40
echo "--- water block check ---"; grep -n "WATER\|water" world.js game3.js | head -20
echo "--- gummy realms (not monsters) ---"; grep -n "GUMMY_REALMS" world.js | head -3
