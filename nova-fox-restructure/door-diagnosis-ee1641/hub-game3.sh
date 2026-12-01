#!/bin/bash
set +e
D=~/nf-consumer-ee1638/builds/demo145
echo "=== TUNNEL_LEN / tunnelEndAt / tunnelProgress ==="
grep -n "TUNNEL_LEN\|function tunnelEndAt\|function tunnelProgress\|function ensureTunnelsForLink\|function doCross" $D/game3.js $D/world.js
sed -n '3580,3780p' $D/game3.js
echo "=== doCross ==="
awk '/^function doCross/,/^}/' $D/game3.js | head -n 160
grep -n "function doCross" $D/game3.js
