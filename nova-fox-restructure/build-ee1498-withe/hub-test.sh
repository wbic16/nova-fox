#!/bin/bash
set +e
cd ~/nf-repo/builds/demo96 || exit 9
python3 build3.py --lite > build-lite.log 2>&1; echo "build_exit=$?"
grep -i "narrat\|intro film\|index.html" build-lite.log | head -8
grep -c "NF_SHIP_EE:1494" index.html lite.html
node --check _built_module3.mjs && echo "check_built=OK"
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
ls -l index.html; sha256sum index.html
node test3.mjs > unit.log 2>&1; echo "unit_exit=$?"
tail -5 unit.log; grep "FAIL" unit.log | head -20
grep "passed" unit.log | tail -2
