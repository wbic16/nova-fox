#!/bin/bash
set +e
echo "=== CONSUMER EE1466 GATE COPY demo93 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo93 ]; then echo "DEMO93_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo92 builds/demo93; echo "cp_exit=$?"
diff -rq builds/demo92 builds/demo93; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo93_index_sha=$(sha256sum builds/demo93/index.html)"
echo "demo93_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo93/index.html | sort | uniq -c
echo "=== UNIT GATE on demo93 (pre-stamp) ==="
cd builds/demo93 || exit 1
node test3.mjs > /tmp/unit-ee1466.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1466.log | tail -5; tail -3 /tmp/unit-ee1466.log
echo "=== BUILD DONE ==="
