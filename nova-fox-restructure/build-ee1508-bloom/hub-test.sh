#!/bin/bash
set +e
cd ~/nf-repo/builds/demo97 || exit 9
python3 build3.py --lite > build-lite.log 2>&1; echo "build_exit=$?"
grep -i "narrat\|intro film\|index.html" build-lite.log | head -8
grep -c "NF_SHIP_EE:1504" index.html lite.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
node --check _built_module3.mjs && echo "check_built=OK"
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
ls -l index.html; sha256sum index.html
node test3.mjs > unit.log 2>&1; echo "unit_exit=$?"
tail -5 unit.log; grep "FAIL" unit.log | head -20
grep "passed" unit.log | tail -2
grep "== THE BLOOM ==" -A 60 unit.log | head -70
cd ~/nf-repo && diff -rq builds/demo96 builds/demo97 2>/dev/null | grep -v "^Only in builds/demo97: assets" | head -20
sha256sum builds/demo96/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | sort | uniq -c
