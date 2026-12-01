#!/bin/bash
set +e
cd ~/nf-repo/builds/demo99 || exit 9
echo "=== ACTIONS ==="; sed -n '540,556p' world.js
echo "=== MESH bracehold ==="; sed -n '4719,4870p' game3.js
echo "=== realm ids ==="; grep -n '"ni-knight"\|id: "ni-knight"\|ni-knight' world.js | head -n 40
grep -n 'REALMS =' world.js; sed -n '80,110p' world.js
echo "=== stalker movement test stratum/reach sections ==="; sed -n '7486,7720p' test3.mjs
