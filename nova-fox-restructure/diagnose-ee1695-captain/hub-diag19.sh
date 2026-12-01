#!/bin/bash
set +e
G=/tmp/g159.js
echo "=== death set / respawn ==="
grep -n "dead = true\|dead=true\|respawn\|state.dead" $G | head -30
echo "=== tryStrike head ==="
L=$(grep -n "function tryStrike\|tryStrike:" $G | head -1 | cut -d: -f1); echo "at $L"
sed -n "$((L)),$((L+30))p" $G
echo "=== slam damage ==="
grep -n "slam" $G | grep -i "damage\|hurt" | head -10
echo "=== DIAG19 DONE ==="
