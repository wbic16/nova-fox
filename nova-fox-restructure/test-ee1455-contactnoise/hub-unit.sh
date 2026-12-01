#!/bin/bash
set +e
echo "=== TEST EE1455 UNIT START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo/builds/demo91 || exit 1
node test3.mjs > /tmp/unit-ee1455.log 2>&1; echo "unit_exit=$?"
cat /tmp/unit-ee1455.log | tail -20
echo "--- summary grep ---"
grep -E "passed|failed" /tmp/unit-ee1455.log | tail -10
echo "--- new pins ---"
grep -E "EE 1453" /tmp/unit-ee1455.log
echo "=== UNIT DONE ==="
