#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo21 || exit 99
python3 /home/wbic16/hub-edit-demo21b.py; echo "edit exit: $?"
node --check cdp_test3.mjs; echo "node-check exit: $?"
node test3.mjs > /tmp/demo21-unit2.log 2>&1; echo "unit exit: $?"
grep -E "passed|failed" /tmp/demo21-unit2.log | tail -n 3
sha256sum index.html; grep -c "NF_SHIP_EE:950" index.html || true
cd /home/wbic16/nf-repo && diff -rq builds/demo20 builds/demo21 || true
echo "=== DONE ==="
