#!/bin/bash
set +e
echo "=== CONSUMER EE1638 BUILD+UNIT START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1638/builds/demo145 || exit 1
python3 build3.py > /tmp/c1638-build-full.log 2>&1; echo "build_full_exit=$?"
tail -6 /tmp/c1638-build-full.log
python3 build3.py --lite > /tmp/c1638-build-lite.log 2>&1; echo "build_lite_exit=$?"
tail -8 /tmp/c1638-build-lite.log
sha256sum index.html lite.html
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "assets_dirs:"; ls assets/ | tail -3; echo "assets_cur_count=$(find assets/$(ls assets | grep -E '^[0-9]+$' | tail -1) -type f 2>/dev/null | wc -l)"
node test3.mjs > /tmp/c1638-unit.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/c1638-unit.log | tail -5; tail -3 /tmp/c1638-unit.log
echo "=== BUILD+UNIT DONE ==="
