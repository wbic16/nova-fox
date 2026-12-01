#!/bin/bash
set +e
echo "=== CONSUMER BLOOM CONSUMER GATE COPY demo98 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo98 ]; then echo "DEMO97_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo97 builds/demo98; echo "cp_exit=$?"
diff -rq builds/demo97 builds/demo98; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo98_index_sha=$(sha256sum builds/demo98/index.html)"
echo "demo98_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo98/index.html | sort | uniq -c
echo "=== UNIT GATE on demo98 (pre-stamp) ==="
cd builds/demo98 || exit 1
node test3.mjs > /tmp/unit-bloom1511.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-bloom1511.log | tail -5; tail -3 /tmp/unit-bloom1511.log
echo "=== BUILD DONE ==="
