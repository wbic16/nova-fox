#!/bin/bash
set +e
cd ~/nf-repo/builds/demo97 || exit 9
echo "=== role chain 2360-2385 ==="; sed -n '2360,2385p' world.js
echo "=== generic list contexts ==="; sed -n '1748,1758p' world.js; sed -n '1976,1988p' world.js; sed -n '1945,1962p' world.js; sed -n '2265,2275p' world.js
echo "=== stratum tests: role/stalker/pace ==="; sed -n '6564,6760p' test3.mjs | grep -n "stalker\|check(" | head -50
echo "=== bloom mesh branch ==="; sed -n '4770,4835p' game3.js
echo "=== hurt branch ==="; sed -n '330,375p' game3.js
echo "=== intros context ==="; sed -n '4838,4885p' game3.js
