#!/bin/bash
set +e
echo "=== CONSUMER EE1456 GATE COPY demo92 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo92 ]; then echo "DEMO92_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo91 builds/demo92; echo "cp_exit=$?"
diff -rq builds/demo91 builds/demo92; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo92_index_sha=$(sha256sum builds/demo92/index.html)"
echo "demo92_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo92/index.html | sort | uniq -c
echo "=== UNIT GATE on demo92 (pre-stamp) ==="
cd builds/demo92 || exit 1
node test3.mjs > /tmp/unit-ee1456.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1456.log | tail -5; tail -3 /tmp/unit-ee1456.log
echo "=== BUILD DONE ==="
