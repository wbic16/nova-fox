#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### WORLD: strikeMonster death/scar"
sed -n '3360,3460p' world.js
echo "##### WORLD: carryMonster + cap"
grep -n "carryMonster\|_realmSurfaceCount\|REALM_SURFACE_CAP" world.js | head
