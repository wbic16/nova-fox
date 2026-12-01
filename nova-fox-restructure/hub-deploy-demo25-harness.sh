#!/bin/bash
set -eu
cd /home/wbic16/nf-repo/builds/demo25
cp /home/wbic16/cdp_test3-demo25.mjs cdp_test3.mjs
node --check cdp_test3.mjs && echo "node --check OK"
grep -n 'NF_PORT' cdp_test3.mjs | head -n 2
echo "--- unit (direct run; unit suites may run directly) ---"
node test3.mjs > /tmp/demo25-unit.log 2>&1; echo "unit exit: $?"
tail -n 3 /tmp/demo25-unit.log
grep -c '  ok  idea:' /tmp/demo25-unit.log || true
echo "--- invariants ---"
sha256sum index.html; stat -c '%s' index.html
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
cd /home/wbic16/nf-repo; git status --porcelain -- builds/demo25 builds/demo23 builds/demo20
echo "=== DONE ==="
