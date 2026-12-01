#!/bin/bash
set -u
cd ~/nf-wg8 || exit 1
git diff 88d9e9cd7478dcd3885f00f9b10d4a583cafd072 -- builds/demo72/world.js
echo "=== genChunk boulder/grove usage ==="
grep -n "0.42\|clusterField\|grove\|boulderClusterGate\|groveCell\|vnoise.*22" builds/demo72/world.js | head -60
echo "=== ARRIVAL def ==="
sed -n '142,150p' builds/demo72/world.js
echo "=== ITEM_SPOTS def ==="
sed -n '450,475p' builds/demo72/world.js
echo "=== DUNGEON def ==="
sed -n '256,270p' builds/demo72/world.js
echo "=== realmCoord + REALMS ==="
sed -n '86,110p' builds/demo72/world.js
