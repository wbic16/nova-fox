#!/bin/bash
# EE 1416 recon leg 2 — read-only.
cd ~/nf-repo || exit 1
D=builds/demo80
echo "=== BARROW: oldest commits touching the string (entry point) ==="
timeout 240 git log --all --reverse --oneline -S "Barrow" -- builds/ | head -5
echo "=== BARROW: speedrun.js beat table context ==="
sed -n '35,60p' $D/speedrun.js
echo "=== BARROW: PLAN.md hit ==="
grep -n "Barrow" $D/PLAN.md
echo "=== MOTION: _monsterStep body ==="
sed -n '1818,1900p' $D/world.js
echo "=== MOTION: pursuit caller (speed loop) ==="
sed -n '1990,2060p' $D/world.js
echo "=== MOTION: heading state (tuning v2) ==="
grep -n "heading" $D/world.js | head -30
echo "=== PORTALS: chordTarget body ==="
sed -n '3113,3210p' $D/world.js
echo "=== PORTALS: doCross body ==="
sed -n '7321,7440p' $D/game3.js
echo "=== PORTALS: realm assignment sites in game3.js ==="
grep -n "state.realm =\|function loadRealm\|function enterRealm\|switchRealm\|generateRealm\|realmGen" $D/game3.js | head -30
