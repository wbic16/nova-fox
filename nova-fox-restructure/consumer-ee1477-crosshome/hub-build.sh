#!/bin/bash
set +e
echo "=== CONSUMER EE1477 GATE COPY demo94 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo94 ]; then echo "DEMO94_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo93 builds/demo94; echo "cp_exit=$?"
diff -rq builds/demo93 builds/demo94; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo94_index_sha=$(sha256sum builds/demo94/index.html)"
echo "demo94_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo94/index.html | sort | uniq -c
echo "=== UNIT GATE on demo94 (pre-stamp) ==="
cd builds/demo94 || exit 1
node test3.mjs > /tmp/unit-ee1477.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1477.log | tail -5; tail -3 /tmp/unit-ee1477.log
echo "=== BUILD DONE ==="
