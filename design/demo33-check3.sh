#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
grep -n '_playerVel\|_playerCell\|stalker\|_monsterStep\|monsterStep' $A/world.js | head -25
