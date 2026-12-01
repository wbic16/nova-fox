#!/bin/bash
set -u
echo "=== nf-e2e-22 still running? ==="
pgrep -af 'nf-e2e-22/harness.mjs' || echo "harness 22 NOT running"
pgrep -af 'remote-debugging-port=9463' | head -3 || echo "no chrome on 9463"
echo "=== e2e.log tail (build 22) ==="
tail -5 /tmp/nf-e2e-22/e2e.log 2>/dev/null
grep -E 'passed, [0-9]+ failed' /tmp/nf-e2e-22/e2e.log 2>/dev/null | tail -2
echo "=== fails in build 22 so far ==="
grep -c '^FAIL' /tmp/nf-e2e-22/e2e.log 2>/dev/null || true
grep '^FAIL' /tmp/nf-e2e-22/e2e.log 2>/dev/null | sed 's/ portal=.*//;s/ gestureLink.*//;s/ {.*//;s/ realm=.*//;s/ [0-9.]*$//' | head -30
echo "=== load ==="
uptime
