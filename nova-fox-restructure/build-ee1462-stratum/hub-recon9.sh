#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
grep -n "trust" world.js | head -40
grep -n "id: \"trust\"\|trust-fall\|Trust Fall" world.js game3.js | head -20
echo "=== stalker ==="; grep -n "stalker" world.js | head -40
sed -n '1780,1875p' world.js
