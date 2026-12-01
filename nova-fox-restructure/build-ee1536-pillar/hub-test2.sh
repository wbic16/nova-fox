#!/bin/bash
set +e
cd ~/nf-repo/builds/demo100 || exit 9
python3 build3.py --lite > /tmp/demo100-build.log 2>&1; echo "build_exit=$?"
cat /tmp/demo100-build.log
ls -l index.html lite.html _built_module3.mjs 2>&1
sha256sum index.html; wc -c index.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -c "NF_SHIP_EE" index.html || true
node --check world.js && echo check_world_OK
node --check game3.js && echo check_game3_OK
node --check test3.mjs && echo check_test3_OK
node --check _built_module3.mjs && echo check_built_OK
node test3.mjs > /tmp/demo100-unit.log 2>&1; echo "unit_exit=$?"
tail -n 30 /tmp/demo100-unit.log
grep -c "^ok\|passed" /tmp/demo100-unit.log | head
grep -i "pillar" /tmp/demo100-unit.log | head -n 60
cp /tmp/demo100-build.log demo100-build.log; cp /tmp/demo100-unit.log demo100-unit.log
ls -l demo100-build.log demo100-unit.log
