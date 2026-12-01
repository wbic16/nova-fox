#!/bin/bash
set +e
echo "=== EE1808 UNIT demo180 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) load=$(cat /proc/loadavg)"
cd ~/nf-consumer-ee1805/builds/demo180 || exit 1
node test3.mjs > /tmp/c1808-unit.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/c1808-unit.log | tail -3
echo "=== UNIT DONE ==="
