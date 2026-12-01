#!/bin/bash
# F-GAME-52 recon 8 — population: monster seeding per realm, item guard, genChunk guards
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== world.js 1000-1015 (item guard) ==="
sed -n '1000,1015p' world.js
echo "=== world.js 1160-1180 ==="
sed -n '1160,1180p' world.js
echo "=== world.js 3420-3440 ==="
sed -n '3420,3440p' world.js
echo "=== monster seeding ==="
grep -n "MONSTER_KINDS\|spawnMonster\|seedMonsters\|monstersFor\|realmMonsters\|KIND_BY_REALM\|MONSTERS_BY" world.js | head -15
echo "=== portal pins in test3.mjs ==="
grep -c "chordTarget\|portalCode\|PORTAL_CODES" test3.mjs
grep -n "blade-guide\|kind: \"call\"\|kind: \"weave\"\|kind: \"round\"" test3.mjs | head -20
