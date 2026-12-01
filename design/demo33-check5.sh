#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
sed -n '994,1030p' $A/world.js
grep -n 'FAMILIAR_RANGE_CELLS =' $A/world.js
