#!/bin/bash
# EE 1416 recon leg 3 — read-only.
cd ~/nf-repo || exit 1
D=builds/demo80
echo "=== BARROW: context inside the shipped world package (assets/1405) ==="
grep -o ".\{80\}Barrow.\{80\}" $D/assets/1405/nova-fox.phext | head -3
echo "=== BARROW: where split names render (player-visible surface) ==="
grep -n "splitForBeat\|RUN_SPLITS" $D/game3.js $D/speedrun.js | head -12
echo "=== PORTALS: standing rift machinery ==="
grep -n "function openRift\|function portalDestInfo\|walkThroughRift\|function crossRift" $D/world.js $D/game3.js | head -12
echo "=== PORTALS: portalDestInfo body ==="
awk '/function portalDestInfo/,/^}/' $D/game3.js | head -40
echo "=== PORTALS: rift portal panel destinations (demo29 panel) ==="
grep -n "rift" $D/game3.js | grep -in "panel\|portal" | head -12
