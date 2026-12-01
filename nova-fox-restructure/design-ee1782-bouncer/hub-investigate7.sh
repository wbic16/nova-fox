#!/bin/bash
set -u
W=/tmp/nf176
cd ~/nf-repo || exit 1
echo "=== top-level *.md list ==="
ls *.md 2>&1
echo "=== REBASE-NEEDED grep -c per file + total ==="
grep -c "REBASE-NEEDED" *.md 2>&1
echo "occurrences total:"; cat *.md 2>/dev/null | grep -c "REBASE-NEEDED"
echo "=== pending MR phrases top-level ==="
grep -n "MERGE REQUEST\|MR PENDING\|PENDING.*MERGE" *.md 2>&1 | head -20; echo "(end)"
show(){ echo "===== $1 lines $2-$3 ====="; sed -n "$2,$3p" $W/$1; }
show world.js 3229 3345
echo "===== Rises definitions ====="
grep -n "export function.*Rises\|function.*Rises" $W/world.js
for fn in huskRises flickerRises undercutRises stratumRises mossRises thicketRises witheRises bloomRises reachRises paleRises pillarRises mesaRises braceholdRises; do grep -n -A3 "function $fn" $W/world.js | head -6; done
echo "===== wisp seeding ====="
grep -n '"wisp"' $W/world.js | head -30
echo "===== gravityStep / dial world.js ====="
grep -n "gravityStep\|GRAV_BASE\|DIAL\|dialMag\|FREE_MAG" $W/world.js | head -40
echo "===== redesign measure block headers 4340-5020 ====="
sed -n '4340,5020p' $W/world.js | grep -n "THE WHISTLER\|THE CAPTAIN\|THE HONEYBEAR\|THE LONG-EARS\|THE PRINCE\|slice" | head -60
echo "===== mesh Y / position in syncMonsterMeshes ====="
sed -n '6505,6700p' $W/game3.js | grep -n "position\|target3\|heightAt\|bob\|y =" | head -40
echo "===== check counts ====="
echo "check( occurrences test3.mjs: $(grep -c 'check(' $W/test3.mjs)"
echo "check( occurrences world+game3: $(grep -c 'check(' $W/world.js) / $(grep -c 'check(' $W/game3.js)"
echo "===== prime numbers in world.js ====="
grep -n -i "prime" $W/world.js | head -20
