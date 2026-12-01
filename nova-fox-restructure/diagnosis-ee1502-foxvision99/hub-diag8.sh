#!/bin/bash
set +e
cd ~/nf-repo || exit 1
grep -n "cellOfBlock" builds/demo96/world.js | head -5
grep -n -A3 "function cellOfBlock\|const cellOfBlock\|cellOfBlock = " builds/demo96/world.js builds/demo96/game3.js | head -20
echo "--- guardian spawn at scroll creation 1355-1370 ---"
sed -n '1350,1372p' builds/demo96/world.js
echo "--- withe rise chain context 1352-1362 ---"
grep -n "witheRises" builds/demo96/world.js
