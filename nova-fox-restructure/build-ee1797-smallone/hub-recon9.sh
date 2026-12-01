#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### all plain m.kind bouncer lines"
grep -n 'm.kind === "bouncer"' world.js
echo "##### monsterVisible body"
sed -n '3329,3350p' world.js
echo "##### _fightTick call sites"
grep -n "_fightTick" world.js
echo "##### role usage in world"
grep -n 'role ===\|role !==\|"hunter"\|"stalker"' world.js | grep -v "kind ===" | head -20
echo "##### noteSeen"
grep -n "_noteSeen" world.js | head -3
sed -n "$(grep -n '_noteSeen(m' world.js | head -1 | cut -d: -f1),+12p" world.js
echo "##### GAME imports of BOUNCER from world"
grep -n "BOUNCER_SPRING_HZ\|bouncerArcAt" game3.js | head -5
grep -n "from \"./world.js\"" game3.js
echo "##### GAME morph sfx function 400-415"
sed -n '400,415p' game3.js
echo "##### GAME shared sync scale/rotation context 6740,6760"
sed -n '6740,6760p' game3.js
echo "##### WORLD exports check: is world.js a module with named exports only?"
grep -n "export function monsterActionInterval\|export function monsterFightStage" world.js
