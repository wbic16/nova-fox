#!/bin/bash
set +e
cd ~/nf-ship73-stamp/builds/demo73 || exit 1
echo "=== tryStrike ==="
grep -n "function tryStrike" game3.js
sed -n "$(grep -n 'function tryStrike' game3.js | head -1 | cut -d: -f1),+45p" game3.js
echo "=== strikeTarget ==="
grep -n "strikeTarget" game3.js | head
sed -n "$(grep -n 'function strikeTarget' game3.js | head -1 | cut -d: -f1),+30p" game3.js
echo "=== monster death/respawn of fox ==="
grep -n "state.dead\|respawnAtArrival\|function hurtPlayer" game3.js | head -20
