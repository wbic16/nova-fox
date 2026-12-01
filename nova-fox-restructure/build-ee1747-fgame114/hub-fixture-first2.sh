#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171
python3 build3.py > /tmp/build-prefix.log 2>&1; echo "build_exit=$?"
tail -5 /tmp/build-prefix.log
ls assets/
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "== full unit suite on UNFIXED world.js =="
node test3.mjs > /tmp/unit-prefix.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/unit-prefix.log
echo "== fgame114 lines =="
grep -n "fgame114" /tmp/unit-prefix.log
echo "== FAIL count =="
grep -c "^  FAIL\|^FAIL\|not ok" /tmp/unit-prefix.log || true
grep -n "passed" /tmp/unit-prefix.log | tail -3
