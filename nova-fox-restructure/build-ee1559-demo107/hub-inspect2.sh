#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "--- state exposure 13040-13070 ---"
sed -n '13040,13070p' builds/demo105/game3.js
echo "--- familiarSeen exposure 13280,13295 ---"
sed -n '13280,13295p' builds/demo105/game3.js
echo "--- visionReveals 6985,7010 ---"
sed -n '6985,7010p' builds/demo105/game3.js
echo "--- monsterVisible world 2440,2460 ---"
sed -n '2440,2465p' builds/demo105/world.js
echo "--- hurtPlayer 6000,6060 ---"
sed -n '6000,6060p' builds/demo105/game3.js
echo "--- state def hp/dead/pos ---"
grep -n "hp:\|dead:\|pos:" builds/demo105/game3.js | head -30
sed -n '159,175p' builds/demo105/cdp_test3.mjs
echo "--- sub exposure ---"
grep -n "sub" builds/demo105/game3.js | grep -i "NOVA\|sub," | head
sed -n '13002,13005p' builds/demo105/game3.js
grep -n "monsterVisible" builds/demo105/game3.js | head
echo "=== INSPECT2 DONE ==="
