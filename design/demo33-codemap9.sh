#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== BIND.jump / BIND.strike dispatch =="
grep -n 'BIND.jump\|BIND.strike\|BIND.equip\|BIND.flip\|tryJump\|doJump' $A/game3.js | head -15
echo "== vel.y impulse =="
grep -n 'vel.y = \|vel.y +=' $A/game3.js | head -12
echo "== hurtPlayer =="
grep -n 'function hurtPlayer' -A 25 $A/game3.js | head -32
echo "== monsterSpeed =="
grep -n 'monsterSpeed()' -A 6 $A/world.js | head -10
