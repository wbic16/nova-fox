#!/bin/bash
set -u
echo "=== hub tee log demo42 ==="
ls -l /tmp/nova-fox-e2e-demo42.log 2>&1; wc -l /tmp/nova-fox-e2e-demo42.log 2>&1; wc -c /tmp/nova-fox-e2e-demo42.log 2>&1
cat /tmp/nova-fox-e2e-demo42.log 2>&1
echo "=== END cat ==="
echo "counts ok=$(grep -c '  ok' /tmp/nova-fox-e2e-demo42.log) fail=$(grep -c '^FAIL' /tmp/nova-fox-e2e-demo42.log)"
grep -E 'passed.*failed' /tmp/nova-fox-e2e-demo42.log | tail -3
echo "=== chrome/node processes ==="; ps aux | grep -E 'cdp_test|chrome' | grep -v grep | head -20; echo "(end ps)"
echo "=== compare tee logs ==="; ls -l /tmp/nova-fox-e2e-demo4*.log /tmp/nova-fox-e2e-demo39.log 2>&1
for f in /tmp/nova-fox-e2e-demo41.log /tmp/nova-fox-e2e-demo40.log; do echo "--- $f ---"; wc -l "$f" 2>&1; grep -E 'passed.*failed' "$f" 2>&1 | tail -2; tail -5 "$f" 2>&1; done
