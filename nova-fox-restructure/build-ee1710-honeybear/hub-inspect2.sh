#!/bin/bash
set -u
D=~/nf-ship-ee1705/builds/demo162
echo "== surface game3 =="; grep -n "surface\|glimmer\|Glimmer" "$D"/game3.js | head -120
echo "== whistler/captain world markers =="; grep -n "WHISTLER_\|whistler\|CAPTAIN_\|captain" "$D"/world.js | head -100
echo "== buildMonsterMesh / sync =="; grep -n "buildMonsterMesh\|syncMonsterMeshes\|syncWhistler\|syncCaptain" "$D"/game3.js | head -40
