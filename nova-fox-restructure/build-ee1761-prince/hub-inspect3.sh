#!/bin/bash
cd ~/nf-build-ee1761/builds/demo173 || exit 9
grep -n 'syncCaptain\|syncHoneybear\|syncLongEars\|syncMonsterMeshes' game3.js
grep -n 'HONEYBEAR_\|CAPTAIN_HEAD\|export const.*_MS\|cold\|COLD_REALM\|breath' world.js | head -60
grep -n 'isBlind\|blind\|fox.*facing\|player.*yaw\|facing' world.js | head -60
sed -n '4600,4760p' world.js
