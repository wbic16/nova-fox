#!/bin/bash
cd ~/nf-item6/builds/demo67 || exit 1
python3 /tmp/hub-edit-item6.py && python3 /tmp/hub-test-item6.py || { echo EDIT_FAIL; exit 1; }
echo "--- node --check ---"
for f in world.js game3.js test3.mjs; do node --check $f && echo "CHECK_OK $f"; done
echo "--- build ---"
python3 build3.py > /tmp/demo67-build.log 2>&1; echo "BUILD_EXIT=$?"; tail -15 /tmp/demo67-build.log
stat -c '%s' index.html; sha256sum index.html _built_module3.mjs
grep -c NF_SHIP_EE index.html; grep -o "NF_SHIP_EE:[0-9]*" index.html | head -2
echo "--- unit ---"
timeout 900 node test3.mjs > /tmp/demo67-unit.log 2>&1; echo "UNIT_EXIT=$?"; grep -n "FAIL\|husk" /tmp/demo67-unit.log | head -40; tail -3 /tmp/demo67-unit.log
