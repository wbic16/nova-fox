#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
echo "=== world 670-700 ==="; sed -n '670,700p' world.js
echo "=== world 2350-2500 ==="; sed -n '2350,2500p' world.js
echo "=== game 6460,6680 strike ==="; sed -n '6460,6680p' game3.js
