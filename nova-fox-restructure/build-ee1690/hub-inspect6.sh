#!/bin/bash
set -u
D=~/nf-ship-ee1685/builds/demo158
echo "=== syncGuardian + syncMonster 5600-5950 ==="; sed -n '5600,5950p' "$D/game3.js"
echo "=== world exports / imports in game3 head ==="; grep -n "WHISTLER_HEAD_D\|from.*world\|import" "$D/game3.js" | head -30
echo "=== test imports ==="; sed -n '1,60p' "$D/test3.mjs"
echo "=== roar / hall resonance ==="; grep -n -i "roar\|HALL_RESON\|resonance" "$D/game3.js" "$D/world.js" | head -60
echo "=== build3 list ==="; grep -n "world.js\|game3" "$D/build3.py" | head -20
