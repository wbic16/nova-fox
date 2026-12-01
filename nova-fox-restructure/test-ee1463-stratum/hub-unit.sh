#!/bin/bash
set +e
echo "=== TEST EE1463 UNIT START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo/builds/demo92 || exit 1
node test3.mjs > /tmp/unit-ee1463.log 2>&1; echo "unit_exit=$?"
cat /tmp/unit-ee1463.log | tail -20
echo "--- summary grep ---"
grep -E "passed|failed" /tmp/unit-ee1463.log | tail -10
echo "--- stratum checks ---"
grep -E "stratum:" /tmp/unit-ee1463.log
echo "stratum_count=$(grep -c 'stratum:' /tmp/unit-ee1463.log)"
echo "stratum_ok_count=$(grep -c 'ok .*stratum:' /tmp/unit-ee1463.log)"
echo "=== UNIT DONE ==="
