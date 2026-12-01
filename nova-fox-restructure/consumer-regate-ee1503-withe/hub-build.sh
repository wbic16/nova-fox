#!/bin/bash
set +e
echo "=== CONSUMER WITHE RE-GATE GATE COPY demo97 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head=$(git rev-parse HEAD)"
if [ -e builds/demo97 ]; then echo "DEMO96_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo96 builds/demo97; echo "cp_exit=$?"
diff -rq builds/demo96 builds/demo97; echo "diff_exit=$? (0+no output = identical copy)"
echo "demo97_index_sha=$(sha256sum builds/demo97/index.html)"
echo "demo97_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo97/index.html | sort | uniq -c
echo "=== UNIT GATE on demo97 (pre-stamp) ==="
cd builds/demo97 || exit 1
node test3.mjs > /tmp/unit-regatewithe.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-regatewithe.log | tail -5; tail -3 /tmp/unit-regatewithe.log
echo "=== BUILD DONE ==="
