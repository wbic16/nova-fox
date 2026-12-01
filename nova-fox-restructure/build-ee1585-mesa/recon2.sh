#!/bin/bash
set +e
cd ~/nf-repo/builds/demo114 || exit 9
echo "=== world tables 385-400,505-565 ==="; sed -n '385,400p;505,565p' world.js
echo "=== riseKind 1370,1410 ==="; sed -n '1370,1410p' world.js
echo "=== kind lists ==="; grep -n "pillar" world.js | head -n 120
echo "=== game3 pillar ==="; grep -n "pillar" game3.js | head -n 120
echo "=== test pillar ==="; grep -n "pillar" test3.mjs | head -n 160
