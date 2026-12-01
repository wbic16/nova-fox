#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo99
echo "===realmSurfaceCount / cap / pack / shared lists==="
grep -n "_realmSurfaceCount\|REALM_SURFACE_CAP\|_noteSeen\|FAMILIAR_RANGE\|DISENGAGE\|REENGAGE\|PURSUIT_CAP\|SNARE" "$T/world.js" | head -80
sed -n '1730,1820p' "$T/world.js"
echo "---1880-2000---"
sed -n '1880,2000p' "$T/world.js"
echo "---2200-2290---"
sed -n '2200,2290p' "$T/world.js"
echo "===TUNNEL / surface branches==="
grep -n "TUNNEL_BLOCKS\|patchField" "$T/world.js" | head -20
sed -n '3030,3055p' "$T/world.js"
sed -n '3850,3900p' "$T/world.js"
sed -n '4060,4090p' "$T/world.js"
echo "===snare / burst==="
grep -n "burst\|flicker" "$T/world.js" | head -60
