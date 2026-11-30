#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== logCoord usage =="
grep -n 'logCoord\|BACKEND.log' $A/game3.js | head -15
echo "== outbox line format =="
sed -n '1195,1265p' $A/game3.js
