#!/bin/bash
set +e
cd ~/nf-repo/builds/demo100 || exit 1
echo "=== GAME CODE PATH ==="
for f in world.js game3.js; do echo "--- $f familiarSeen/monsterVisible/vision ---"; grep -n "familiarSeen\|monsterVisible\|foxVision\|visionReveals\|subspace" $f | head -120; done
echo "=== monsterVisible full ==="
awk '/function monsterVisible|monsterVisible\(m\)|monsterVisible =/{print NR": "$0}' world.js | head
grep -n "monsterVisible" world.js
# print surrounding of first definition
ln=$(grep -n "monsterVisible" world.js | head -1 | cut -d: -f1); sed -n "$((ln-5)),$((ln+60))p" world.js | cat -n
echo "=== familiar definitions / subspace range ==="
grep -n "familiar" world.js game3.js | head -200
echo "=== subspace tick interval ==="
grep -n "650\|setInterval.*sub\|sub\.tick\|subspace.*range\|SUBSPACE\|range" world.js game3.js | head -200
echo "=== DONE ==="
