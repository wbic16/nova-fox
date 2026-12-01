#!/bin/bash
set +e
echo "=== CONSUMER EE1427 BUILD demo85 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo85 ]; then echo "DEMO85_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo82 builds/demo85; echo "cp_exit=$?"
diff -rq builds/demo82 builds/demo85; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo85_index_sha=$(sha256sum builds/demo85/index.html)"
echo "demo85_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo85/index.html | sort | uniq -c
echo "=== UNIT GATE on demo85 (pre-stamp) ==="
cd builds/demo85 || exit 1
node test3.mjs > /tmp/unit-ee1427.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1427.log | tail -5; tail -3 /tmp/unit-ee1427.log
echo "=== BUILD DONE ==="
