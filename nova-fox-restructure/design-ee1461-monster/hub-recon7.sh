#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
echo "=== guardianPhase 475-510 ==="; sed -n '475,510p' world.js
echo "=== guardianTick 2569-2700 ==="; sed -n '2569,2700p' world.js
echo "=== MONSTER_ACCEL ==="; grep -n "MONSTER_ACCEL" world.js
echo "=== snare deaf husk ==="; grep -n 'husk' world.js | grep -i "snare\|deaf\|kind !==\|kind ===" | head -20; grep -n "snared" world.js | head -40
echo "=== hunt pace block 1820-1935 ==="; sed -n '1820,1935p' world.js
echo "=== flee grep ==="; grep -n -i "flee" world.js game3.js | head -20; echo "flee_count:"; grep -c -i flee world.js
echo "=== PORTAL_ORDER full ==="; sed -n '10185,10195p' game3.js
echo "=== accel undercut check ==="; grep -n "undercut" world.js | head -60
echo "=== buildMonsterMesh 4616-4750 ==="; sed -n '4616,4750p' game3.js | grep -n "kind\|undercut\|bracehold\|husk\|flicker\|eye" | head -60
echo "=== test imports line ==="; grep -n "undercutRises\|braceholdRises" test3.mjs | head
echo "=== jenny/blade guards ==="; grep -n "blade-guide\|jenny-codex\|workshop" world.js | head -30
