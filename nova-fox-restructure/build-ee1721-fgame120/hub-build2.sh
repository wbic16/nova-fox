#!/bin/bash
set -u
cd ~/nf-build-ee1721/builds/demo165
echo "== build full =="
python3 build3.py > /tmp/build-full.log 2>&1; echo "build exit=$?"
tail -n 15 /tmp/build-full.log
echo "== build lite =="
python3 build3.py --lite > /tmp/build-lite.log 2>&1; echo "lite exit=$?"
tail -n 15 /tmp/build-lite.log
echo "== unit =="
node test3.mjs > /tmp/unit2.log 2>&1; echo "unit exit=$?"
tail -n 6 /tmp/unit2.log
grep -E "passed|failed" /tmp/unit2.log | tail -n 5
grep -iE "^  (FAIL|not ok)|failed" /tmp/unit2.log | head -n 30 || true
