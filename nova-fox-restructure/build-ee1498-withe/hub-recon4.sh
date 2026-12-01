#!/bin/bash
set +e
cd ~/nf-repo/builds/demo95 || exit 9
grep -n "willow" world.js | head -20
sed -n '86,125p' world.js
grep -n "monsterActionInterval\|monsterActionDamage" world.js | head -5
sed -n '545,575p' world.js
grep -n "FIGHT_STAGE_TICKS, \|FIGHT_STAGE_TICKS\b" test3.mjs | head -5
grep -n "from \"./world" test3.mjs; grep -n "world.mjs\|_built_module\|import {" test3.mjs | head
grep -n "FIGHT_STAGE_TICKS" test3.mjs | head -3
sed -n '40,60p' test3.mjs
