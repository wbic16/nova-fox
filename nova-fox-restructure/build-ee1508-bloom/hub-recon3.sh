#!/bin/bash
set +e
cd ~/nf-repo/builds/demo96 || exit 9
grep -n "stageStratum\|stageThicket\|stageUndercut\|twelve cells\|six cells" test3.mjs | head -40
grep -n "2265\|armLoginGuard" world.js | head
sed -n '2255,2275p' world.js
sed -n '1970,1985p' world.js
grep -n "monsterAccelFor\|MONSTER_ACCEL" test3.mjs | head -20
grep -n "phase" test3.mjs | grep -i "husk\|bracehold" | head -20
