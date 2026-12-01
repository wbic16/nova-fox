#!/bin/bash
set +e
echo "=== RECON EE1395 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "HEAD:$(git rev-parse HEAD)"
echo "EXPECTED:92682420128ac7fb9410793a499fb5cd679754cf"
git log --oneline -3
echo "--- demo78 present ---"
ls -d builds/demo78 2>&1
echo "--- index sha ---"
sha256sum builds/demo78/index.html 2>&1
echo "EXPECTED_SHA:38eebf39618291f09853dd09b8232868293125e567eab525d312224985720b3f"
echo "--- NF_SHIP_EE count ---"
grep -o "NF_SHIP_EE:1390" builds/demo78/index.html 2>/dev/null | wc -l
grep -o "NF_SHIP_EE:[0-9]*" builds/demo78/index.html 2>/dev/null | sort | uniq -c
echo "--- tracked dirty count ---"
git status --porcelain | grep -v '^??' | wc -l
echo "--- full status short ---"
git status --porcelain | head -30
echo "=== UNIT ==="
cd ~/nf-repo/builds/demo78 || exit 1
node test3.mjs > /tmp/unit-ee1395.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1395.log | tail -5
tail -5 /tmp/unit-ee1395.log
echo "=== RECON+UNIT DONE ==="
