#!/bin/bash
set -u
D=~/nf-ship-ee1685/builds/demo158
echo "=== _guardianTick 3348-3560 ==="; sed -n '3348,3560p' "$D/world.js"
echo "=== _monsterMove 2700-2950 ==="; sed -n '2700,2950p' "$D/world.js"
