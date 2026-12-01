#!/bin/bash
set -u
D=~/nf-ship-ee1685/builds/demo158
grep -n "monsterAccelFor" "$D/test3.mjs" | head -20
echo "=== whistler test block full ==="; sed -n '6130,6260p' "$D/test3.mjs"
echo "=== hall resonance / DUNGEON ==="; grep -n "DUNGEON =" "$D/world.js" | head; sed -n '440,470p' "$D/world.js"
echo "=== gameSrc/worldSrc in test ==="; grep -n "gameSrc\s*=\|worldSrc\s*=\|readFileSync.*game3\|readFileSync.*world" "$D/test3.mjs" | head
