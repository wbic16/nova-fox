#!/bin/bash
set +e
echo "=== CONSUMER EE1701 UNIT demo160 ==="
cd ~/nf-consumer-ee1693/builds/demo160 || exit 1
node test3.mjs > /tmp/c1701-unit.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/c1701-unit.log | tail -3
echo "=== UNIT DONE ==="
