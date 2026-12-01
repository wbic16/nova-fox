#!/bin/bash
set +e
cd ~/nf-repo/builds/demo77 || exit 1
echo "--- demo77 refs in harness ---"
grep -n "demo77\|demo76" cdp_test3.mjs | head -20
echo "--- NF_URL / NF_PORT / port lines ---"
grep -n "NF_URL\|NF_PORT\|NF_CHROME\|936\|port" cdp_test3.mjs | head -30
echo "--- monster fields: id usage in harness ---"
grep -n "monsters" cdp_test3.mjs | head -30
echo "--- monster object shape in game3.js/world.js ---"
grep -n "kind: \"surface\"\|kind: 'surface'" game3.js world.js | head -10
grep -n "id:" world.js | grep -i "monster\|spawn" | head -10
grep -n "function spawnMonster\|monsters.push\|monsters\.push" game3.js world.js | head -10
echo "--- any m.id / monster.id in game sources ---"
grep -n "\.id" game3.js | grep -i "monst\|m\.id" | head -10
grep -rn "sub.monsters" game3.js | head -10
echo "=== INSPECT DONE ==="
