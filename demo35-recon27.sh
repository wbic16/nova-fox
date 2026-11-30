#!/bin/bash
A=/home/wbic16/nf-env/areas/demo35/engine/integration
S=$(grep -n '_guardianTick' $A/world.js | head -1 | cut -d: -f1)
sed -n "${S},$((S+95))p" $A/world.js
