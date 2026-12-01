#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### cast-count pins in test3"
grep -n "length === 17\|seventeen\|length === 18" test3.mjs | head
grep -n "Object.keys(FIGHT_STAGE_TICKS)\|Object.keys(MONSTER_ACTIONS)" test3.mjs | head
echo "##### monsterFightStage / monsterActionInterval impl"
sed -n '787,810p' world.js
echo "##### MONSTER_ACCEL pins in test3"
grep -n "MONSTER_ACCEL" test3.mjs | head
echo "##### cuteMotion position.y writes?"
sed -n '6280,6310p' game3.js
