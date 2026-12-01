#!/bin/bash
set -u
D=~/nf-ship-ee1705/builds/demo162
echo "=== world 490-600 ==="; sed -n '490,600p' "$D/world.js"
echo "=== world _monsterMove 2744,2850 ==="; sed -n '2744,2850p' "$D/world.js"
echo "=== world whistler+captain 4180,4375 ==="; sed -n '4180,4375p' "$D/world.js"
