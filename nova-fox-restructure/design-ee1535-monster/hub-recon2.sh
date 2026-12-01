#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo99
echo "===riseKind chain==="
grep -n "Rises\|riseKind\|_createScroll" "$T/world.js" | head -80
sed -n '1340,1390p' "$T/world.js"
echo "===Rises funcs==="
sed -n '3380,3500p' "$T/world.js"
echo "===spawnMonster==="
grep -n "spawnMonster\|function spawn" "$T/world.js" | head -20
sed -n '2350,2450p' "$T/world.js"
echo "===monsterVisible==="
grep -n "monsterVisible" "$T/world.js" | head
sed -n '2400,2480p' "$T/world.js"
echo "===fightTick spit / strike scar==="
grep -n "_fightTick\|strikeMonster\|spit" "$T/world.js" | head -60
sed -n '2480,2600p' "$T/world.js"
