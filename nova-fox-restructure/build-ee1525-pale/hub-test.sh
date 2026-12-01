#!/bin/bash
set +e
cd ~/nf-repo/builds/demo99 || exit 9
python3 build3.py --lite > demo99-build.log 2>&1; echo "build_exit=$?"
cat demo99-build.log
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
node --check _built_module3.mjs && echo "check_built=OK"
node test3.mjs > demo99-unit.log 2>&1; echo "unit_exit=$?"
tail -n 5 demo99-unit.log
grep -n "FAIL" demo99-unit.log | head -n 40
ls -l index.html; sha256sum index.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
sha256sum ../demo98/index.html ../demo98/build3.py build3.py
diff -q ../demo98/build3.py build3.py && echo "build3py_identical=YES"
