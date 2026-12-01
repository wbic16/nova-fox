#!/bin/bash
# Read-only recon pass 2: DUNGEON record, shutter, shaft geometry, boss-death state
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== A. DUNGEON record (world.js 325-345) ==="
sed -n '325,345p' world.js
echo "=== B. guardianPhase + shutter (world.js 405-470) ==="
sed -n '405,470p' world.js
echo "=== C. shutter mentions ==="
grep -n "shutter\|Shutter" world.js game3.js | head -40
echo "=== D. shaft fill (world.js 2965,2995) ==="
sed -n '2965,2995p' world.js
echo "=== E. dungeonBlockAt shaft spiral (world.js 3515,3560) ==="
sed -n '3515,3560p' world.js
echo "=== F. boss state / guardian death ==="
grep -n "m\.boss\|boss\b\|bossDefeated\|heartBared\|Heart-Bared\|shadowSlain\|guardianDown\|keeperDown" world.js game3.js | head -50
