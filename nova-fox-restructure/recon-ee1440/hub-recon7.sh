#!/bin/bash
# Read-only recon pass 7: riftEnd ground, gravity constant, shaft geometry probe
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== A. riftEnd body ==="
awk '/function riftEnd/,/^}/' game3.js | head -40
echo "=== B. gravity accel in physics ==="
grep -n "vel\.y -=\|vel\.y +=\|GRAV\|gravity.*dt\|9\.8\|22\|25" game3.js | grep -i "vel\|grav" | head -15
echo "=== C. world.js imports ==="
head -12 world.js
