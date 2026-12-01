#!/bin/bash
set +e
D=~/nf-ship-ee1743/builds/demo170
W=$D/world.js; G=$D/game3.js
echo "=== DUNGEON def 445-530 ==="; sed -n '445,530p' "$W"
echo "=== Hall volume gen 4140,4360 ==="; sed -n '4140,4360p' "$W"
echo "=== guardianPhase ==="; grep -n "guardianPhase\|function guardian" "$W" | head -20
L=$(grep -n "export function guardianPhase" "$W" | cut -d: -f1); [ -n "$L" ] && sed -n "$((L-15)),$((L+25))p" "$W"
echo "=== spawnMonster direct write 3215,3250 ==="; sed -n '3215,3250p' "$W"
