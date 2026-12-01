#!/bin/bash
set -u
D=~/nf-ship-ee1705/builds/demo162
echo "=== build3.py ==="; cat "$D/build3.py"
echo "=== sfx 400,470 ==="; sed -n '400,470p' "$D/game3.js"
echo "=== cuteMotion 5839,5870 ==="; sed -n '5839,5870p' "$D/game3.js"
echo "=== stance 630,665 ==="; sed -n '630,665p' "$D/world.js"
echo "=== fight tables 690,760 ==="; sed -n '690,760p' "$D/world.js"
