#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo21 || exit 99
echo "=== HOST ==="; hostname; node --version
python3 /home/wbic16/hub-edit-demo21.py; echo "edit exit: $?"
echo "=== DIFF vs demo20 (expect cdp_test3.mjs only) ==="
cd /home/wbic16/nf-repo && diff -rq builds/demo20 builds/demo21 || true
echo "=== NODE CHECK ==="
cd builds/demo21 && node --check cdp_test3.mjs; echo "node-check exit: $?"
echo "=== INDEX UNCHANGED ==="
sha256sum index.html /home/wbic16/nf-repo/builds/demo20/index.html
ls -l index.html; grep -c "NF_SHIP_EE:950" index.html || true
echo "=== UNIT ==="
node test3.mjs > /tmp/demo21-unit.log 2>&1; echo "unit exit: $?"
tail -n 5 /tmp/demo21-unit.log; grep -E "passed|failed" /tmp/demo21-unit.log | tail -n 5
echo "=== DONE ==="
