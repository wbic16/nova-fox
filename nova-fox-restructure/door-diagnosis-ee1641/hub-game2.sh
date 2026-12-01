#!/bin/bash
set +e
D=~/nf-consumer-ee1638/builds/demo145
echo "=== game3.js 7800-8300 rift open / beginTransit ==="
sed -n '7800,8300p' $D/game3.js
echo "=== game3.js 8380-8560 transitStep/endTransit/riftStep ==="
sed -n '8380,8560p' $D/game3.js
