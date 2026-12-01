#!/bin/bash
set +e
echo "=== CONSUMER EE1657 BUILD+UNIT demo154 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1657/builds/demo154 || exit 1
python3 build3.py > /tmp/c1657-build-full.log 2>&1; echo "build_full_exit=$?"
tail -6 /tmp/c1657-build-full.log
python3 build3.py --lite > /tmp/c1657-build-lite.log 2>&1; echo "build_lite_exit=$?"
tail -8 /tmp/c1657-build-lite.log
sha256sum index.html lite.html
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
node test3.mjs > /tmp/c1657-unit.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/c1657-unit.log | tail -5; tail -3 /tmp/c1657-unit.log
echo "EXPECTED_UNIT=2363 (2319 demo153 + 11 exosand + 6 light + 9 water + 7 wind + 11 historic)"
echo "=== BUILD+UNIT DONE ==="
