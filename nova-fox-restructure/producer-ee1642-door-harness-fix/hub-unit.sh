#!/bin/bash
set +e
echo "=== PRODUCER EE1642 UNIT (demo147) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-producer-ee1642-doorfix/builds/demo147 || exit 1
node --check test3.mjs; echo "test3_check=$?"
node test3.mjs > /tmp/p1642/unit147.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/p1642/unit147.log
grep -E "passed|failed" /tmp/p1642/unit147.log | tail -3
echo "=== UNIT DONE ==="
