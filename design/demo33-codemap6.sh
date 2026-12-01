#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== gravity read-back =="
grep -n 'grav|\|reconcileGravity\|applyGrav' $A/game3.js | head -15
echo "== chart line parsing =="
grep -n 'split("|")\|split(.|.)\|parseLine\|logRows\|chartLines' $A/game3.js | head -20
echo "== sub.log definition (world.js) =="
grep -n 'log(op' -A 8 $A/world.js | head -14
echo "== marks =="
grep -n 'playerMark\|marks\b' $A/game3.js | head -15
