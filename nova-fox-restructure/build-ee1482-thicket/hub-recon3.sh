#!/bin/bash
set +e
cd ~/nf-repo/builds/demo93 || exit 9
grep -n "FIGHT_STAGE_TICKS\|monsterFightStage\|monsterActionInterval" test3.mjs | head
sed -n '4795,4820p' game3.js
echo "=== undercut pack checks ==="; sed -n '6317,6562p' test3.mjs | grep -n "check(\|pack\|_noteSeen\|strike" | head -80
echo "=== end stratum / next ==="; sed -n '6790,6830p' test3.mjs
