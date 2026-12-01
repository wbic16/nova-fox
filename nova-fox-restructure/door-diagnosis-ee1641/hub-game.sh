#!/bin/bash
set +e
D=~/nf-consumer-ee1638/builds/demo145
echo "=== grep transit/rift/cross in game3.js ==="
grep -n "transit\|riftLink\|portalState\|crosses\|standing\|corridor" $D/game3.js | head -n 250
echo "=== grep rift in world.js ==="
grep -n "transit\|rift\|corridor\|subspace" $D/world.js | head -n 120
