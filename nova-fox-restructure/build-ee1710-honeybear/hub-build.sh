#!/bin/bash
set -u
cd ~/nf-build-ee1710/builds/demo163
echo "== build full =="
python3 build3.py; echo "build_exit:$?"
echo "== build lite =="
python3 build3.py --lite; echo "lite_exit:$?"
sha256sum index.html _built_module3.mjs lite.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" game3.js | sort | uniq -c
ls assets/
echo "== unit =="
node test3.mjs > /tmp/test-1710.log 2>&1; echo "test_exit:$?"
tail -3 /tmp/test-1710.log
grep -n "FAIL" /tmp/test-1710.log | head -30 || true
echo "== honeybear lines =="
grep -n "honeybear:" /tmp/test-1710.log | head -40
grep -c "ok  honeybear:" /tmp/test-1710.log || true
