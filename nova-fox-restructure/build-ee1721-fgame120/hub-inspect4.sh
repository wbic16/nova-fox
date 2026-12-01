#!/bin/bash
set -u
D=~/nf-ship-ee1717/builds/demo164
echo "--- IP-1 pins ---"
sed -n '3530,3570p' $D/test3.mjs
echo "--- tunnel pins ---"
sed -n '3570,3700p' $D/test3.mjs
echo "--- F-GAME-60 pins ---"
sed -n '12790,12830p' $D/test3.mjs
echo "--- transit pin 4020 ---"
sed -n '4015,4040p' $D/test3.mjs
echo "--- game import tunnel ---"
grep -n "tunnelProgress\|TUNNEL_LEN" $D/game3.js | head -n 20
grep -n "groundHeightAt\|heightAt" $D/game3.js | sed -n '1,10p'
sed -n '3760,3800p' $D/test3.mjs
