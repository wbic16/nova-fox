#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 9
echo "=== monsterVisible + phase ==="; sed -n '2096,2140p' world.js
echo "=== strikeMonster ==="; sed -n '2134,2280p' world.js
echo "=== carryMonster ==="; sed -n '2100,2116p' world.js
echo "=== hunt tick kind lists ==="; sed -n '1565,1650p' world.js
echo "=== hunt steps/noteSeen area ==="; sed -n '1690,1760p' world.js
echo "=== local spawn / disengage lists ==="; sed -n '1765,1815p' world.js; sed -n '1980,1995p' world.js
echo "=== fightTick range ==="; sed -n '2230,2280p' world.js
echo "=== snare def ==="; grep -n "snaredSteps\|snareStepSplit\|SNARE" world.js | head -20
echo "=== nativeRealmId ==="; grep -n "nativeRealmId" world.js | head -20; sed -n '2040,2062p' world.js
