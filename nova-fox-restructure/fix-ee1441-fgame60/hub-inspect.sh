#!/bin/bash
cd ~/nf-ee1427/builds/demo88 || exit 1
echo "=== NF_SHIP_EE in game3/world/test ==="
grep -n "NF_SHIP_EE" game3.js world.js test3.mjs index.html lite.html | head -n 80
echo "=== dungeonBlockAt ==="
grep -n "dungeonBlockAt\|DUNGEON\|inTheHall" world.js | head -n 80
echo "=== sed dungeon ==="
sed -n '320,360p' world.js
echo "---"
awk 'NR>=3740 && NR<=3850' world.js
echo "=== game3 rift ==="
grep -n "standFeetY\|riftEnd\|openRift\|riftStep\|inTheHall\|heightAt" game3.js | head -n 120
