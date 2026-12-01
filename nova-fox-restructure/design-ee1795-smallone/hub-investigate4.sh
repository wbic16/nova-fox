#!/bin/bash
set +e
cd /tmp/nf178 || { echo "run investigate1 first"; exit 1; }
echo "=== seeding: rise chain + bouncerRises ==="
grep -n "Rises\b\|Rises(" world.js | head -n 60
LN=$(grep -n "bouncerRises" world.js | head -1 | cut -d: -f1); echo "bouncerRises_first=$LN"
grep -n "_createScroll" world.js | head -3
CL=$(grep -n "_createScroll" world.js | head -1 | cut -d: -f1); sed -n "$((CL)),$((CL+80))p" world.js
echo "=== cap count / carriable ==="
grep -n "_realmSurfaceCount\|REALM_SURFACE_CAP\|carryMonster" world.js | head
CL=$(grep -n "_realmSurfaceCount" world.js | head -1 | cut -d: -f1); sed -n "$((CL-2)),$((CL+12))p" world.js
CL=$(grep -n "carryMonster" world.js | head -1 | cut -d: -f1); sed -n "$((CL-2)),$((CL+10))p" world.js
echo "=== spawnMonster roles / pack / speed ==="
CL=$(grep -n "spawnMonster" world.js | head -1 | cut -d: -f1); echo "spawnMonster=$CL"; sed -n "$((CL)),$((CL+75))p" world.js
echo "=== MONSTER_ACCEL + ceilings + monsterAccelFor ==="
grep -n "MONSTER_ACCEL\|MONSTER_CEILING\|monsterAccelFor" world.js | head -n 20
echo "=== mesh scale / size precedents in buildMonsterMesh ==="
grep -n "function buildMonsterMesh" game3.js
grep -n "scale.set\|SCALE\|_SCALE\|sizeScale\|meshScale" game3.js | head -n 60
echo "=== ear geometry: Long-Ears + Prince ears ==="
grep -n -i "ear" game3.js | head -n 80
echo "=== LONGEARS / PRINCE ear measures world.js ==="
grep -n "LONGEARS_\|EAR" world.js | head -n 60
echo "=== bespoke sfx voices ==="
grep -n "princeBranchSnap\|bouncerSpring\|whistlerWhistle\|honeybearHum\|longearsTick\|captainRoar" game3.js | head -n 40
LN=$(grep -n "const sfx" game3.js | head -1 | cut -d: -f1); echo "sfx_line=$LN"
grep -n "monsterHurt" game3.js | head -5
echo "=== intro cards ==="
grep -n "THE BOUNCER\|THE PRINCE\|introCard\|INTRO" game3.js | head -n 30
echo "=== visibility ==="
CL=$(grep -n "monsterVisible" world.js | head -1 | cut -d: -f1); sed -n "$((CL)),$((CL+22))p" world.js
echo "=== hub MONSTER-REDESIGN doc? ==="
ls ~/nf-repo/docs/ 2>/dev/null | head; find ~/nf-repo -maxdepth 2 -name "MONSTER-REDESIGN*" 2>/dev/null
echo "=== END4 ==="
