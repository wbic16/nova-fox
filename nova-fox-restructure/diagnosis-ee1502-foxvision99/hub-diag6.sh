#!/bin/bash
set +e
cd ~/nf-repo || exit 1
D=builds/demo96
echo "=== world.js monsterVisible / familiar / phase tick / engaged ==="
grep -n "monsterVisible\|foxVisionReveals\|foxVisionToggle\|inTheHall\|FAMILIAR_RANGE\|phase" $D/world.js | head -120
for pat in "function monsterVisible" "monsterVisible =" "function foxVisionReveals" "function familiarSeen" "subspaceTick\|setInterval.*650\|650"; do echo "--- $pat ---"; grep -n "$pat" $D/world.js $D/game3.js | head -20; done
echo "=== world.js around monsterVisible ==="
N=$(grep -n "monsterVisible" $D/world.js | head -1 | cut -d: -f1); echo "line=$N"; if [ -n "$N" ]; then S=$((N-30)); E=$((N+60)); sed -n "${S},${E}p" $D/world.js; fi
echo "=== game3.js foxVisionState/familiarSeen/monsterVisible wrappers 6810-6870 ==="
sed -n '6810,6880p' $D/game3.js
echo "=== game3.js monster opacity / glimpse 4940-5030 ==="
sed -n '4940,5030p' $D/game3.js
echo "=== phase rotation: grep 650 and phase assignment in world/game ==="
grep -n "650\|\.phase =\|phase++\|phase =" $D/world.js | head -80
grep -n "650" $D/game3.js | head -20
echo "=== guardian kind def / engage / aggro ==="
grep -n "guardian" $D/world.js | head -80
grep -n "engaged" $D/world.js | head -80
echo "=== spawnMonster ==="
N2=$(grep -n "spawnMonster" $D/world.js | head -1 | cut -d: -f1); echo "line=$N2"; if [ -n "$N2" ]; then S=$((N2-5)); E=$((N2+50)); sed -n "${S},${E}p" $D/world.js; fi
