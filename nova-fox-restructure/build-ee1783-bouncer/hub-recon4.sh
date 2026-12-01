#!/bin/bash
set -u
cd /tmp/nf176w || exit 1
sec(){ echo; echo "##### $1 #####"; }
sec "MONSTER_INTROS tail + introKindKey 6075,6135"; sed -n '6075,6135p' game3.js
sec "monsterWorldPos + cuteMotion 6160,6215"; sed -n '6160,6215p' game3.js
sec "syncLongEars + syncPrince 6410,6510"; sed -n '6410,6510p' game3.js
sec "syncMonsterMeshes dispatch 6600,6700"; sed -n '6600,6700p' game3.js
sec "game3 imports from world"; grep -n "from \"./world.js\"\|from './world.js'\|import {" game3.js | head -5
grep -n "princeBranchSnapPanDeg\|PRINCE_BRANCH_SNAP_HZ" game3.js | head -5
sec "build3.py how it assembles"; sed -n '1,60p' ../nf176w-nonexist 2>/dev/null; ls
