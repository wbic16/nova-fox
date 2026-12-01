#!/bin/bash
set +e
cd ~/nf-repo/builds/demo101 || exit 9
echo "=== UNIT demo101 EE1543 ==="
date -Is
node test3.mjs > /tmp/nf-ee1543-unit.txt 2>&1; echo "unit_exit=$?"
tail -25 /tmp/nf-ee1543-unit.txt
echo "--- counts ---"
grep -E "passed|failed|PASS|FAIL" /tmp/nf-ee1543-unit.txt | tail -10
echo "pillar_checks=$(grep -c 'pillar:' /tmp/nf-ee1543-unit.txt)"
echo "=== DONE ==="
