#!/bin/bash
set +e
echo "=== CONSUMER EE1438 UNIT GATE START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo/builds/demo86 || exit 1
node test3.mjs > /tmp/unit-ee1438.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1438.log | tail -5; tail -3 /tmp/unit-ee1438.log
echo "=== UNIT GATE DONE ==="
