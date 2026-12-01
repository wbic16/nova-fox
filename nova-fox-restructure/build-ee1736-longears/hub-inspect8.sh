#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
echo "=== sfx 430-500 ==="; sed -n '430,500p' game3.js
echo "=== syncCaptain+Honeybear 6080-6300 ==="; sed -n '6080,6300p' game3.js
echo "=== syncMonsterMeshes call area 6380-6420 ==="; sed -n '6380,6420p' game3.js
echo "=== game world imports ==="; grep -n "honeybearHeadD\|HONEYBEAR_TOTAL_H" game3.js | head -5; grep -n "from \"./world.js\"" game3.js; sed -n '/from ".\/world.js"/=' game3.js | head
