#!/bin/bash
# F-GAME-52 recon 3 — chordTarget body + kind consumers
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== chordTarget (world.js 3140-3260) ==="
sed -n '3140,3260p' world.js
echo "=== kind consumers in game3.js ==="
grep -n "blade-guide\|\"call\"\|\"weave\"\|\"round\"\|kind ===" game3.js | head -40
echo "=== kind consumers in world.js ==="
grep -n "blade-guide\|kind" world.js | grep -v "^.*://" | head -30
