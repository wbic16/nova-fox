#!/bin/bash
# EE 1416 recon — read-only. demo80 lineage (EE 1405 ship, what Will played).
cd ~/nf-repo || exit 1
D=builds/demo80
echo "=== TREE ==="
ls $D | head -30
echo "=== BARROW: occurrences in demo80 ==="
grep -rn "Barrow" $D --include="*.js" --include="*.mjs" --include="*.html" | head -40
echo "=== BARROW: count per file (all files) ==="
grep -rc "Barrow" $D 2>/dev/null | grep -v ":0$" | head -20
echo "=== BARROW: entry point (git log -S, whole repo) ==="
timeout 240 git log --all --oneline -S "Barrow" -- builds/ | head -10
echo "=== HALL: naming in demo80 sources ==="
grep -rn "Hall" $D/world.js $D/game3.js $D/page3.html 2>/dev/null | head -40
echo "=== MOTION: monster step / movement functions in world.js ==="
grep -n "_monsterStep\|monsterStep\|function.*[Mm]onster\|stepMonster\|moveMonster" $D/world.js | head -40
echo "=== MOTION: velocity/position writes in world.js (monster context) ==="
grep -n "\.vx\|\.vy\|\.vel\|velocity" $D/world.js | head -60
echo "=== PORTALS: code machinery ==="
grep -n "PORTAL_CODES\|chordTarget\|doCross" $D/world.js $D/game3.js | head -40
