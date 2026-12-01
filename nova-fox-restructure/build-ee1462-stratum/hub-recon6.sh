#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
echo "=== game3 buildMonsterMesh 4600-4800 ==="; sed -n '4600,4800p' game3.js
echo "=== game3 hurt/morph ==="; grep -n "monsterHurt\|monsterMorph\|hurt.*kind\|morph" game3.js | head -40
echo "=== game3 320-360 sound ==="; sed -n '320,360p' game3.js
echo "=== game3 7200,7480 ctx ==="; sed -n '7205,7225p' game3.js; sed -n '7480,7500p' game3.js
echo "=== game3 4965-4985 scale ==="; sed -n '4965,4985p' game3.js
