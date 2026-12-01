#!/bin/bash
set -u
D=~/nf-ship-ee1717/builds/demo164
echo "=== game3 standFeetY/surfaceStandY/riftEnd ==="
grep -n "standFeetY\|surfaceStandY\|function riftEnd\|function openRift\|function tunnelEndSpec\|function transitStep\|function beginTransit\|ensureTunnelsForLink\|function riftStep" $D/game3.js
echo "=== world groundHeightAt/tunnelProgress/tunnelBlockAt/TUNNEL ==="
grep -n "groundHeightAt\|function tunnelProgress\|function tunnelBlockAt\|TUNNEL_LEN\|function heightAt\|makeTunnel" $D/world.js | head -n 80
echo "--- standFeetY context ---"
sed -n '8600,8760p' $D/game3.js
echo "--- tunnelEndSpec ---"
sed -n '3830,3900p' $D/game3.js
echo "--- transitStep ---"
sed -n '8840,9100p' $D/game3.js
