#!/bin/bash
set +e
cd ~/nf-repo/builds/demo100 || exit 1
echo "=== line numbers ==="
grep -n "phase: 1 +" world.js; grep -n "if (!m.engaged) m.phase" world.js; grep -n "spawnMonster(" world.js | head -3; grep -n "_monsterSeq" world.js | head -20
grep -n "foxVisionReveals(m, pcx" world.js; grep -n "export function foxVisionReveals" world.js; grep -n "FAMILIAR_RANGE_CELLS = " world.js
grep -n "function evalJs\|const evalJs\|async function evalJs" cdp_test3.mjs; sed -n '100,152p' cdp_test3.mjs
echo "=== cellOfBlock ==="; grep -n "function cellOfBlock\|cellOfBlock =" world.js game3.js | head; sed -n '1225,1235p' world.js
echo "=== sorted check names corrected ==="
sed -E 's/^\[[^]]*\] *//' /tmp/diag1539-107.txt | grep -E "^(ok|FAIL)" | sed -E 's/^(ok|FAIL) *//' | sort > /tmp/c107n.txt; sed -E 's/^\[[^]]*\] *//' /tmp/diag1539-108.txt | grep -E "^(ok|FAIL)" | sed -E 's/^(ok|FAIL) *//' | sort > /tmp/c108n.txt; wc -l /tmp/c107n.txt /tmp/c108n.txt; diff /tmp/c107n.txt /tmp/c108n.txt; echo "names_exit=$?"
echo "=== crossHome crossed=false counts ==="; grep -c "crossed=false" /tmp/diag1539-107.txt /tmp/diag1539-108.txt
echo "=== EE now ==="; date -Is; python3 -c "import time; n=int(time.time()); print((n-1795327200)//420+1)"
echo "=== DONE ==="
