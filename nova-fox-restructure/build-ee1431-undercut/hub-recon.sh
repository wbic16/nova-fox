#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 9
echo "=== world.js bracehold/husk/flicker/surface refs ==="
grep -n "bracehold\|husk\|flicker" world.js | head -120
echo "=== rises functions ==="
sed -n '3060,3120p' world.js
echo "=== fight tables ==="
sed -n '430,470p' world.js
echo "=== _createScroll rise selection ==="
sed -n '1190,1220p' world.js
echo "=== spawnMonster ==="
sed -n '2060,2100p' world.js
echo "=== _realmSurfaceCount ==="
grep -n "_realmSurfaceCount\|REALM_SURFACE_CAP" world.js | head
sed -n '1925,1950p' world.js
echo "=== monsterVisible ==="
grep -n "monsterVisible" world.js | head
echo "=== strikeMonster pack ==="
grep -n "strikeMonster" world.js | head
