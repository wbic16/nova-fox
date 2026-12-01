#!/bin/bash
set +e
cd ~/nf-repo || exit 1
W=$(find builds/demo170 -name 'world.js' | head -1)
echo "WORLD=$W"
echo "=== Passable/Move function bodies (context) ==="
grep -n "_monsterPassable" "$W" | head -5
# print surrounding 120 lines of first def
L=$(grep -n "_monsterPassable" "$W" | head -1 | cut -d: -f1)
if [ -n "$L" ]; then S=$((L-10)); [ $S -lt 1 ] && S=1; sed -n "${S},$((L+140))p" "$W" | cat -n | sed "s/^/REL /"; echo "---absolute start $S---"; fi
echo "=== DUNGEON / HALL constants ==="
grep -n "DUNGEON\|HALL\|hall" "$W" | head -120
echo "=== solid / passable helpers ==="
grep -n "solidAt\|isSolid\|passable\|Passable\|geoBlockAt\|blockAt\|isWall\|wallAt" "$W" | head -120
echo "=== guardian occurrences count ==="
grep -c "guardian" "$W"
grep -n "guardian" "$W" | head -160
