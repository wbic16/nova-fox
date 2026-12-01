#!/bin/bash
set +e
cd ~/nf-repo/builds/demo103 || exit 9
echo "=== UNIT demo103 EE1551 ==="
date -Is; python3 -c "import time; n=int(time.time()); print('EE_NOW', (n-1795327200)//420+1)"
node test3.mjs > /tmp/nf-ee1551-unit.txt 2>&1; echo "unit_exit=$?"
tail -25 /tmp/nf-ee1551-unit.txt
echo "--- counts ---"
grep -E "passed|failed|PASS|FAIL" /tmp/nf-ee1551-unit.txt | tail -10
echo "pillar_checks=$(grep -c 'pillar:' /tmp/nf-ee1551-unit.txt)"
echo "=== DONE ==="
