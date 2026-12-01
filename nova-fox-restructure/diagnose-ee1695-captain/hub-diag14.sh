#!/bin/bash
set +e
W=/tmp/w159.js
echo "=== _monsterEnterable ==="
L=$(grep -n "_monsterEnterable" $W | head -1 | cut -d: -f1); echo "first at $L"
grep -n "monsterEnterable\|_monsterPassable" $W | head -10
sed -n "$((L)),$((L+45))p" $W
echo "=== gx/gy derivation from px/py ==="
grep -n "m.gx = \|gx = Math\|this.gx" $W | head -10
grep -n "gx.*Math.round\|gx.*Math.floor" $W | head -10
echo "=== DIAG14 DONE ==="
