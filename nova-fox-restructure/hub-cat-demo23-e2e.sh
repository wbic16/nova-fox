#!/bin/bash
set -u
echo "=== e2e log full (cat -n, truncated lines 400) ==="
cat /tmp/demo23-test-e2e.log | cut -c1-400
echo "=== wc ==="
wc -l /tmp/demo23-test-e2e.log /tmp/demo23-test-unit.log
echo "=== unit tail ==="
tail -n 3 /tmp/demo23-test-unit.log
