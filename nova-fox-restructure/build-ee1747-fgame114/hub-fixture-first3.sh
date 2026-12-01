#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171
python3 build3.py --lite > /tmp/build-lite-prefix.log 2>&1; echo "build_lite_exit=$?"
tail -4 /tmp/build-lite-prefix.log
ls assets/1743/ | head -5
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "== full unit suite on UNFIXED world.js (fixture-first) =="
node test3.mjs > /tmp/unit-prefix.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/unit-prefix.log
echo "== fgame114 lines =="
grep -n "fgame114" /tmp/unit-prefix.log
echo "== summary =="
grep -n "passed\|failed" /tmp/unit-prefix.log | tail -3
