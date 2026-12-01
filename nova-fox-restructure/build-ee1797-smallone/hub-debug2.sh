#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "--- game3 landmarks"
grep -n 'if (kind === "bouncer")\|if (kind === "smallone")\|g.userData.mats = mats\|THREE.PointLight\|function buildMonsterMesh' game3.js | head -20
echo "--- world landmarks"
grep -n "THE SMALL ONE (F-GAME-90\|THE BRACEHOLD: its own pace\|THE BOUNCER (F-GAME-90" world.js
grep -n "smallOneFlinchPoseAt" world.js
