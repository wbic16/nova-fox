#!/bin/bash
set +e
echo "=== UNIT EE1559 demo107 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo/builds/demo107 || exit 1
node test3.mjs > /tmp/unit-demo107.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/unit-demo107.txt
echo "--- summary greps ---"
grep -E "passed|failed" /tmp/unit-demo107.txt | tail -5
wc -l /tmp/unit-demo107.txt
echo "=== UNIT DONE ==="
