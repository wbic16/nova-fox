#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
echo "=== spawnMonster 2303-2400 ==="; sed -n '2303,2402p' world.js
echo "=== _realmSurfaceCount 2188-2230 ==="; sed -n '2188,2235p' world.js
echo "=== strikeMonster 2403-2500 ==="; sed -n '2403,2500p' world.js
