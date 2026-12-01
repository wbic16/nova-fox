#!/bin/bash
set +e
echo "=== CONSUMER EE1421 BUILD demo83 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo83 ]; then echo "DEMO83_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo82 builds/demo83; echo "cp_exit=$?"
diff -rq builds/demo82 builds/demo83; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo83_index_sha=$(sha256sum builds/demo83/index.html)"
echo "demo83_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo83/index.html | sort | uniq -c
echo "=== UNIT GATE on demo83 (pre-stamp) ==="
cd builds/demo83 || exit 1
node test3.mjs > /tmp/unit-ee1421.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1421.log | tail -5; tail -3 /tmp/unit-ee1421.log
echo "=== BUILD DONE ==="
