#!/bin/bash
# Read-only recon pass 1: Hall dungeon / guardian / climb-out structure (demo82 = EE 1427 tree)
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== A. dungeon/shaft mentions (world.js) ==="
grep -n "dungeon\|Dungeon\|shaft\|Shaft" world.js | head -60
echo "=== B. dungeon/shaft mentions (game3.js) ==="
grep -n "dungeon\|Dungeon\|shaft\|Shaft" game3.js | head -60
echo "=== C. guardian mentions (world.js) ==="
grep -n "guardian\|Guardian" world.js | head -80
echo "=== D. inTheHall / hall depth ==="
grep -n "inTheHall\|hallDepth\|HALL_" world.js | head -40
echo "=== E. ladder/climb (world.js + game3.js) ==="
grep -n "ladder\|Ladder\|climb\|Climb" world.js game3.js | head -60
