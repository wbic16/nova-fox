#!/bin/bash
set -u
D=~/nf-ship-ee1685/builds/demo158
echo "=== syncGuardianHeart ==="; grep -n "syncGuardianHeart" "$D/game3.js" | head; sed -n '5540,5605p' "$D/game3.js"
echo "=== guardian tests ==="; grep -n "guardian" "$D/test3.mjs" | head -120
echo "=== monsterAccelFor usage in _monsterMove signature ==="; grep -n "monsterAccelFor\|_monsterMove" "$D/world.js" | head -40
echo "=== sfx tone signature ==="; grep -n "tone(freq\|tone(" "$D/game3.js" | head -5; sed -n '200,290p' "$D/game3.js"
