#!/bin/bash
set +e
echo "=== CONSUMER PALE REGATE GATE COPY demo100 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo100 ]; then echo "DEMO100_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo99 builds/demo100; echo "cp_exit=$?"
diff -rq builds/demo99 builds/demo100; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo100_index_sha=$(sha256sum builds/demo100/index.html)"
echo "demo100_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo100/index.html | sort | uniq -c
echo "=== UNIT GATE on demo100 (pre-stamp) ==="
cd builds/demo100 || exit 1
node test3.mjs > /tmp/unit-pale.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-pale.log | tail -5; tail -3 /tmp/unit-pale.log
echo "=== BUILD DONE ==="
