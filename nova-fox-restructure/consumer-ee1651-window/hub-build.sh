#!/bin/bash
set +e
echo "=== CONSUMER EE1651 BUILD+UNIT ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1651/builds/demo153 || exit 1
python3 build3.py > /tmp/c1651-build-full.log 2>&1; echo "build_full_exit=$?"
tail -6 /tmp/c1651-build-full.log
python3 build3.py --lite > /tmp/c1651-build-lite.log 2>&1; echo "build_lite_exit=$?"
tail -8 /tmp/c1651-build-lite.log
sha256sum index.html lite.html
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
node test3.mjs > /tmp/c1651-unit.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/c1651-unit.log | tail -5; tail -3 /tmp/c1651-unit.log
cp /tmp/c1651-unit.log /tmp/c1651-unit-full-copy.log
echo "=== BUILD+UNIT DONE ==="
