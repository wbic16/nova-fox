#!/bin/bash
set -u
W=/tmp/nf176
echo "===== sync functions game3.js ====="
grep -n "function sync\|syncWhistler\|syncHoney\|syncLongEars\|syncPrince\|syncCaptain\|syncMonster" $W/game3.js | head -n 200
echo "===== buildMonsterMesh branches ====="
grep -n "buildMonsterMesh" $W/game3.js | head
grep -n 'kind === "' $W/game3.js | head -n 300
echo "===== sfx object + monster voices ====="
grep -n "const sfx\|monsterHurt\|monsterMorph\|whistlerWhistle\|honeybearHum\|longearsTick\|princeBranchSnap\|captainRoar\|spring" $W/game3.js | head -n 200
echo "===== SCAR / drops ====="
for f in world.js game3.js test3.mjs; do echo "-- $f SCAR"; grep -n "SCAR\|scar" $W/$f | head -n 120; echo "-- $f drop"; grep -n -i "\bdrop" $W/$f | head -n 80; done
echo "===== carriable / cap ====="
grep -n -i "carriable\|carry\|capCount\|cap-count\|CAP" $W/world.js | head -n 200
echo "===== test pin count ====="
grep -c "check(\|assert\|test(" $W/test3.mjs || true
grep -n "passed\|PASS\|total" $W/test3.mjs | tail -n 30
echo "===== phase / visibility ====="
grep -n "phase" $W/world.js | head -n 200
