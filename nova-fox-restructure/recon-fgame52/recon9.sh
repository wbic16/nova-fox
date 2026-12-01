#!/bin/bash
# F-GAME-52 recon 9 — BEAT-pocket copy + gdial realm list derivation
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== BEAT-pocket line ==="
grep -n "BEAT-pocket" game3.js | head -5
grep -n "\"BEAT-pocket\"" game3.js | head -3
echo "=== gdial realm list ==="
grep -n "DIAL_REALMS\|REALMS\b" gdial.js | head -10
echo "=== openRift ring geometry source (game3.js 6946-6990) ==="
sed -n '6946,6990p' game3.js
