#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo35 || exit 99
echo "=== riftEnd ==="; awk '/^function riftEnd/,/^}/' game3.js
echo "=== updatePlayer 2130,2210 ==="; sed -n '2130,2210p' game3.js
echo "=== frame loop 5215,5250 ==="; sed -n '5215,5250p' game3.js
echo "=== harness console section 1680,1900 ==="; sed -n '1680,1900p' cdp_test3.mjs
