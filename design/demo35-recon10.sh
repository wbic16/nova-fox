#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== monster mesh creation 2440-2545 ====="
sed -n '2440,2545p' $A/game3.js
echo "===== BINDING_ACTIONS ====="
grep -n 'BINDING_ACTIONS' $A/game3.js | head -3
