#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
echo "=== hunt tick kind branches ==="; grep -n "huskSteps\|braceholdSteps\|flickerCycle\|FLICKER_\|snaredSteps\|_noteSeen\|PACK_SHARE" world.js | head -80
echo "=== snare def 3330-3365 ==="; sed -n '3330,3365p' world.js
echo "=== disengage block ==="; sed -n '1740,1820p' world.js
echo "=== guardian tick loc ==="; grep -n "guardianTick\|_guardian" world.js | head
echo "=== slope probe ==="; grep -n "slope\|SLOPE" world.js game3.js | head -40
echo "=== scar death ==="; grep -n "SCAR" world.js | head -20
echo "=== spit ranges ==="; grep -n "spit.*range\|range.*spit\|11\|shadow-spit" world.js | grep -i "spit\|range" | head -40
echo "=== game3 mesh loc ==="; grep -n "buildMonsterMesh" game3.js | head
echo "=== test sections ==="; grep -n "UNDERCUT\|BRACEHOLD" test3.mjs | head -20
echo "=== REALM_GEN 878-915 ==="; sed -n '878,915p' world.js
echo "=== GUMMY ==="; grep -n "GUMMY_REALMS" world.js
echo "=== PORTAL_ORDER ==="; grep -n "PORTAL_ORDER" game3.js | head -3; sed -n '4740,4760p' game3.js
