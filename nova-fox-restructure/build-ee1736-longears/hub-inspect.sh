#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
echo "=== world.js size / pillar ==="; wc -l world.js game3.js test3.mjs; grep -n "pillar\|PILLAR" world.js | head -n 120
echo "=== game3 pillar ==="; grep -n "pillar\|PILLAR" game3.js | head -n 120
echo "=== test pillar ==="; grep -n "pillar" test3.mjs | head -n 80
