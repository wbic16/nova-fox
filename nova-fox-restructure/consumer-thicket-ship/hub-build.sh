#!/bin/bash
set +e
echo "=== CONSUMER THICKET GATE COPY demo95 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo95 ]; then echo "DEMO95_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo94 builds/demo95; echo "cp_exit=$?"
diff -rq builds/demo94 builds/demo95; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo95_index_sha=$(sha256sum builds/demo95/index.html)"
echo "demo95_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo95/index.html | sort | uniq -c
echo "=== UNIT GATE on demo95 (pre-stamp) ==="
cd builds/demo95 || exit 1
node test3.mjs > /tmp/unit-thicket.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-thicket.log | tail -5; tail -3 /tmp/unit-thicket.log
echo "=== BUILD DONE ==="
