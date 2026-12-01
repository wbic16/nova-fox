#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
pwd; ls -la | head -50
wc -l world.js game3.js page3.html test3.mjs build3.py economy.js 2>/dev/null
echo "=== world strike ==="
grep -n "landed\|strikeMonster\|Small Sword\|sword\|Star Lance\|Lance" world.js | head -80
echo "=== game strike ==="
grep -n "applyStrikeHit\|strikeMonster\|landed" game3.js | head -60
