#!/bin/bash
set +e
echo "=== UNIT EE1567 demo109 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo/builds/demo109 || exit 1
node test3.mjs > /tmp/unit-demo109.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/unit-demo109.txt
echo "--- summary greps ---"
grep -E "passed|failed" /tmp/unit-demo109.txt | tail -5
wc -l /tmp/unit-demo109.txt
echo "=== UNIT DONE ==="
