#!/bin/bash
set +e
echo "=== UNIT EE1576 demo111 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo/builds/demo111 || exit 1
node test3.mjs > /tmp/unit-demo111.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/unit-demo111.txt
grep -E "passed|failed" /tmp/unit-demo111.txt | tail -5
echo "=== UNIT DONE ==="
