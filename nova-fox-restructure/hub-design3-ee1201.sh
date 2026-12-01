#!/bin/bash
set -u
D=/home/wbic16/nf-ship66/builds/demo66
echo "=== REALMS list ==="; sed -n '86,99p' "$D/world.js"
echo "=== spawnMonster ==="; grep -n "spawnMonster\|MONSTER_KINDS\|kind.*wisp\|surface.*kind" "$D/world.js" | head -60
sed -n '260,390p' "$D/world.js"
echo "=== intros ==="; sed -n '3199,3285p' "$D/game3.js"
echo "=== buildMonsterMesh kinds ==="; sed -n '3125,3199p' "$D/game3.js"
echo "=== strike/drops ==="; grep -n "strikeMonster" "$D/world.js" | head; sed -n "$(grep -n 'strikeMonster' "$D/world.js" | head -1 | cut -d: -f1),+45p" "$D/world.js"
echo "=== test monster checks ==="; grep -n -i "monster\|wisp\|guardian" "$D/test3.mjs" | head -80
