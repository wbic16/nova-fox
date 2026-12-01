#!/bin/bash
set -u
cd /home/wbic16/nf-repo
echo "=== diff demo35 vs demo36 (names) ==="; diff -rq builds/demo35 builds/demo36 || true
echo "=== node --check ==="; node --check builds/demo36/cdp_test3.mjs && echo CHECK_OK
echo "=== unit ==="; cd builds/demo36 && node test3.mjs > /tmp/demo36-unit.log 2>&1; echo "unit_exit=$?"; tail -3 /tmp/demo36-unit.log; grep -c 'idea:' /tmp/demo36-unit.log || true
cd /home/wbic16/nf-repo
echo "=== invariants demo36 ==="; sha256sum builds/demo36/index.html; stat -c '%s' builds/demo36/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo36/index.html | sort | uniq -c
grep -n '9423' builds/demo36/cdp_test3.mjs | head -2
echo "=== git status ==="; git status --porcelain | head
