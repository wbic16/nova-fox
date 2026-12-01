#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== ensureTunnelsForLink 3427-3560 ==="
sed -n '3427,3560p' game3.js
echo "=== transit update: grep state.transit in game3 ==="
grep -n "state.transit" game3.js | head -30
