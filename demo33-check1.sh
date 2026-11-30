#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
grep -n 'rel' $A/world.js | sed -n '1,20p'
echo ---
sed -n "$(grep -n 'function tunnelBlockAt' $A/world.js | cut -d: -f1),+16p" $A/world.js
