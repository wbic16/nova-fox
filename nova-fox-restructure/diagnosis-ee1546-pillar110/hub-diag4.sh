#!/bin/bash
set +e
cd ~/nf-repo/builds/demo101 || exit 1
echo "=== GAME CODE: strike / hint / encounter / Shadow ==="
grep -n "strikeHint\|strike hint\|hint" world.js game3.js | head -150
grep -n "Shadow\|vanquish\|encounter" world.js game3.js | head -200
echo "=== GAME CODE: fox vision / Keeper / phase ==="
grep -n "familiarSeen\|monsterVisible\|foxVision\|visionReveals" world.js game3.js | head -80
ln=$(grep -n "monsterVisible" world.js | head -1 | cut -d: -f1); echo "monsterVisible at $ln"; sed -n "$((ln-5)),$((ln+60))p" world.js
echo "=== phase spawn + tick ==="
grep -n "phase:" world.js | head -20; grep -n "m.phase = (m.phase" world.js; grep -n "650" world.js game3.js | head -20
grep -n "spawnMonster" world.js game3.js | head -20
echo "=== DONE ==="
