#!/bin/bash
set +e
cd ~/nf-repo/builds/demo92 || exit 9
echo "=== build3.py --lite ==="
python3 build3.py --lite > /tmp/demo92-build.log 2>&1; echo "build_exit=$?"
tail -20 /tmp/demo92-build.log
echo "=== index ==="
ls -l index.html lite.html _built_module3.mjs
sha256sum index.html
echo "NF demo92:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c; grep -o 'NF_SHIP_EE:[0-9]*' lite.html | sort | uniq -c
grep -o 'narration: [0-9]* beats embedded' /tmp/demo92-build.log; grep -i 'intro film' /tmp/demo92-build.log | head -3
node --check world.js && echo check_world=OK
node --check game3.js && echo check_game3=OK
node --check test3.mjs && echo check_test3=OK
node --check _built_module3.mjs && echo check_built=OK
echo "=== unit ==="
node test3.mjs > /tmp/demo92-unit.log 2>&1; echo "unit_exit=$?"
grep -E "passed, .* failed" /tmp/demo92-unit.log | tail -2
grep -n "FAIL" /tmp/demo92-unit.log | head -30
echo "stratum_ok=$(grep -c 'ok - stratum:' /tmp/demo92-unit.log)"; grep "stratum:" /tmp/demo92-unit.log | grep -v "ok - " | head
