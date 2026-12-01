#!/bin/bash
set +e
cd ~/nf-repo/builds/demo97 || exit 9
echo "=== stratum section tail (pace/stalker/flute/visibility/carry) ==="
awk 'NR>=6740 && NR<=6920' test3.mjs
echo "=== hunt stalker step context ==="; sed -n '1820,1845p' world.js
echo "=== plain density ==="; grep -n '"plain"' world.js; grep -n 'plain:' world.js | head
