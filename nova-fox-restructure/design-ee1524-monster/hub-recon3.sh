#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo98
echo "===GAME3 reach/bloom/mesh/intros==="
grep -n "reach\|bloom\|buildMonsterMesh\|MONSTER_INTROS\|introKindKey" "$T/game3.js" | head -100
sed -n '4780,4900p' "$T/game3.js"
echo "===GAME3 hurt/morph/rift lists==="
sed -n '340,380p' "$T/game3.js"
grep -n "reach" "$T/game3.js" | head -40
sed -n '7300,7320p' "$T/game3.js"; sed -n '7575,7595p' "$T/game3.js"
echo "===TEST3 reach==="
grep -n "reach\|Reach\|REACH" "$T/test3.mjs" | head -80
grep -n "reach\|Reach" "$T/world.js" | head -40
echo "===TEST imports + bloom/reach section==="
sed -n '1,40p' "$T/test3.mjs"
grep -n "bloomRises\|reachRises" "$T/test3.mjs" | head
echo "===HALYCON refs everywhere==="
grep -n "halycon\|Halycon\|HALYCON" "$T/world.js" "$T/game3.js" "$T/test3.mjs" | head -60
echo "===GUMMY==="
grep -n "GUMMY_REALMS" "$T/world.js" "$T/game3.js" | head
grep -n -A 6 "GUMMY_REALMS" "$T/world.js" | head -20
echo "===flee/gravity check==="
grep -n "flee" "$T/world.js" | head; grep -c "flee" "$T/world.js"
