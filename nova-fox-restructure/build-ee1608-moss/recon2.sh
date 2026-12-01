#!/bin/bash
cd ~/nf-repo/builds/demo126 || exit 9
echo "########## game3 monsterHurt/morph 330,430"
sed -n '330,430p' game3.js
echo "########## game3 buildMonsterMesh head + eye 4900,4960"
sed -n '4900,4960p' game3.js
echo "########## game3 mesh mesa branch + intros + introKindKey 5320,5440"
sed -n '5320,5440p' game3.js
echo "########## grep mesa in game3 (rift-carry lists etc)"
grep -n '"mesa"' game3.js | head -40
