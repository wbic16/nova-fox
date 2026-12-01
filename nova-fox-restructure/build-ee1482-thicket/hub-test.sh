#!/bin/bash
set +e
cd ~/nf-repo/builds/demo94 || exit 9
python3 build3.py --lite > build-lite.log 2>&1; echo "build_exit=$?"
tail -5 build-lite.log
grep -c "NF_SHIP_EE:1477" index.html lite.html
node --check _built_module3.mjs && echo "check_built=OK"
ls -l index.html; sha256sum index.html
node test3.mjs > unit.log 2>&1; echo "unit_exit=$?"
tail -5 unit.log; grep -c "FAIL" unit.log || true
grep "passed\|failed" unit.log | tail -3
