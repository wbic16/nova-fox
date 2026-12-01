#!/bin/bash
cat ~/tune2-a4-test.diff
echo "=====HEAD SECTIONS====="
cd ~/nf-repo/builds/demo73 || exit 1
grep -n "FAMILIAR_RANGE_CELLS\|RISE_MIN_CELLS\|_playerVel\|_monsterStep\|_fightTick\|_guardianTick\|function monsterSpeed\|monsterSpeed\|spawnMonster\|syncMonsterMeshes" world.js | head -n 80
echo "--- game3 grep ---"
grep -n "syncMonsterMeshes\|FAMILIAR_RANGE" game3.js | head -n 20
echo "--- test intercept pins ---"
grep -n "intercept\|FAMILIAR_RANGE\|fox-vision\|rise.*56\|rise.*34" test3.mjs | head -n 40
