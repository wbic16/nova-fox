#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
echo "=== stepBack + settle callers ==="; grep -n "_monsterStepBack\|_monsterSettle" world.js
echo "=== stepBack body ==="; sed -n '2905,2960p' world.js
echo "=== captain world block 4300-4405 ==="; sed -n '4300,4405p' world.js
echo "=== pillar mesh 5795-5895 ==="; sed -n '5795,5900p' game3.js
