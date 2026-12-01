#!/bin/bash
set +e
echo "=== CONSUMER CLASSIFYSTROKE GATE COPY demo96 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo96 ]; then echo "DEMO96_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo95 builds/demo96; echo "cp_exit=$?"
diff -rq builds/demo95 builds/demo96; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo96_index_sha=$(sha256sum builds/demo96/index.html)"
echo "demo96_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | sort | uniq -c
echo "=== UNIT GATE on demo96 (pre-stamp) ==="
cd builds/demo96 || exit 1
node test3.mjs > /tmp/unit-classify.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-classify.log | tail -5; tail -3 /tmp/unit-classify.log
echo "=== BUILD DONE ==="
