#!/bin/bash
set +e
cd ~/nf-repo || exit 1
G=builds/demo100/game3.js; W=builds/demo100/world.js
echo "=== recordStandings def ==="
grep -n "function recordStandings\|recordStandings" $G | head -20
L=$(grep -n "function recordStandings" $G | head -1 | cut -d: -f1); sed -n "$((L-3)),$((L+12))p" $G
echo "=== totalScore in world.js ==="
grep -n "function totalScore\|totalScore" $W | head -10
L=$(grep -n "function totalScore" $W | head -1 | cut -d: -f1); [ -n "$L" ] && sed -n "${L},$((L+15))p" $W
echo "=== scoreNow expose ==="
grep -n "scoreNow" $G
echo "=== 5s interval ==="
grep -n "recordStandings" $G; grep -n "5000" $G | head -5
for LN in $(grep -n "recordStandings" $G | cut -d: -f1); do echo "-- context $LN --"; sed -n "$((LN-2)),$((LN+2))p" $G; done
echo "=== menu handlers / menuState / toggleMenu / startNewGame ==="
grep -n "newGameArmed" $G | head -30
grep -n "function menuState\|menuState()" $G | head -5
echo "=== standings expose ==="
grep -n "standings:" $G | head -5
echo "=== DONE ==="
