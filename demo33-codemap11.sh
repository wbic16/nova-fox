#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== gravity line/parse =="
grep -n 'gravityShiftLine\|parseGravityScroll\|latestGravityByRealm\|gravityShiftAllowed' $A/world.js | head
echo "== REALM_TERRAIN =="
sed -n '490,560p' $A/world.js
echo "== Subspace fields =="
sed -n '567,600p' $A/world.js
