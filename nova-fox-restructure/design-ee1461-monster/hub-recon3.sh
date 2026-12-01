#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=$(ls -d builds/demo* | sort -V | tail -1); echo "TREE=$T"; cd "$T" || exit 9
grep -n "MONSTER_TURN_RAD_PER_TICK\|REENGAGE_CLOSE_CELLS\|DISENGAGE_HARD_MULT\|AGGRO_TICKS" world.js | head
sed -n '340,380p' world.js
echo "--- build3 outputs ---"; grep -n "index.html\|lite.html\|_built_module\|write_text\|NF_SHIP_EE\|stamp" build3.py | head -40
echo "--- game3 buildMonsterMesh kinds ---"; r=$(grep -n "buildMonsterMesh" game3.js | head -1 | cut -d: -f1); sed -n "$((r)),$((r+140))p" game3.js
echo "--- water check ---"; grep -n "WATER\|water" world.js game3.js | head -20; echo "water_count_world:"; grep -c -i water world.js; echo "water_count_game3:"; grep -c -i water game3.js
echo "--- gummy ---"; grep -n "GUMMY_REALMS" world.js | head -3
echo "--- undercut test section ---"; grep -n "undercut:" test3.mjs | head -50; grep -n "UNDERCUT\|Undercut" test3.mjs | head -20
echo "--- bracehold test section loc ---"; grep -n "bracehold:" test3.mjs | head -5; grep -n "husk:" test3.mjs | head -5
echo "--- fight interval/damage ---"; sed -n '465,510p' world.js
echo "--- PORTAL_ORDER game3 ---"; grep -n "PORTAL_ORDER" game3.js | head; r=$(grep -n "PORTAL_ORDER" game3.js | head -1 | cut -d: -f1); sed -n "$((r)),$((r+20))p" game3.js
echo "--- REALMS full ---"; sed -n '86,115p' world.js
echo "--- kind branches hunt tick ---"; grep -n "undercut\|bracehold" world.js | head -100
