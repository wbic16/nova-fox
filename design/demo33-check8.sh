#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
sed -n '1500,1545p' $A/world.js
echo ===APPLY===
sed -n "$(grep -n 'applyTunnels' $A/world.js | head -1 | cut -d: -f1),+25p" $A/world.js
echo ===GENCHUNK===
grep -n 'tunnelBlockAt' $A/world.js
