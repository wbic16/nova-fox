#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
echo "=== strikeMonster body ==="; sed -n '2400,2560p' world.js
echo "=== guardianStrikeDamage ==="; grep -n "guardianStrikeDamage\|guardianPhase" world.js | head; sed -n '555,650p' world.js
echo "=== monsterVisible ==="; sed -n '2420,2480p' world.js
