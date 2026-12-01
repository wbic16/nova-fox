#!/bin/bash
set +e
echo "=== CONSUMER REACH GATE COPY demo99 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo99 ]; then echo "DEMO99_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo98 builds/demo99; echo "cp_exit=$?"
diff -rq builds/demo98 builds/demo99; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo99_index_sha=$(sha256sum builds/demo99/index.html)"
echo "demo99_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | sort | uniq -c
echo "=== UNIT GATE on demo99 (pre-stamp) ==="
cd builds/demo99 || exit 1
node test3.mjs > /tmp/unit-reach1522.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-reach1522.log | tail -5; tail -3 /tmp/unit-reach1522.log
echo "=== BUILD DONE ==="
