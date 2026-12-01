#!/bin/bash
cd ~/nf-ee1427/builds/demo88 || exit 1
echo "=== world inTheHall ==="
sed -n '575,595p' world.js
echo "=== game3 standFeetY/riftEnd/openRift ==="
sed -n '6860,7100p' game3.js
echo "=== riftStep ==="
sed -n '7280,7380p' game3.js
echo "=== test rift pins grep ==="
grep -n "riftEnd\|standFeetY\|openRift\|F-GAME-60\|shaft\|dungeonBlockAt\|inTheHall" test3.mjs | head -n 200
