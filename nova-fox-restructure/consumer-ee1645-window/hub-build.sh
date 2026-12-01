#!/bin/bash
set +e
echo "=== CONSUMER EE1645 BUILD+UNIT START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1645/builds/demo148 || exit 1
python3 build3.py > /tmp/c1645-build-full.log 2>&1; echo "build_full_exit=$?"
tail -6 /tmp/c1645-build-full.log
python3 build3.py --lite > /tmp/c1645-build-lite.log 2>&1; echo "build_lite_exit=$?"
tail -8 /tmp/c1645-build-lite.log
sha256sum index.html lite.html
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
node test3.mjs > /tmp/c1645-unit.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/c1645-unit.log | tail -5; tail -3 /tmp/c1645-unit.log
echo "=== BUILD+UNIT DONE ==="
