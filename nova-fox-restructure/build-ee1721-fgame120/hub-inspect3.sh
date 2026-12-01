#!/bin/bash
set -u
D=~/nf-ship-ee1717/builds/demo164
echo "--- test imports/head ---"
sed -n '1,120p' $D/test3.mjs
echo "--- tunnel pins 3573-3680 in file? search ---"
grep -n "tunnelProgress\|transitStep\|beginTransit\|tunnelEndSpec\|standFeetY\|groundHeightAt" $D/test3.mjs | head -n 120
