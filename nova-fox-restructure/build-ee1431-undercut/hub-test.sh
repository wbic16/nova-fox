#!/bin/bash
set +e
cd ~/nf-repo/builds/demo85 || exit 9
echo "=== build3.py --lite ==="
python3 build3.py --lite > /tmp/demo85-build.log 2>&1; echo "build_exit=$?"
tail -20 /tmp/demo85-build.log
echo "=== index comparison ==="
ls -l index.html lite.html _built_module3.mjs
ls -l ../demo82/index.html ../demo82/lite.html
sha256sum index.html ../demo82/index.html
echo "NF demo85:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "narration markers demo85 vs demo82:"
grep -c 'NARRATION_AUDIO' index.html ../demo82/index.html
grep -o 'narration: [0-9]* beats embedded' /tmp/demo85-build.log; grep -i 'intro film' /tmp/demo85-build.log | head -3
node --check _built_module3.mjs && echo "check_built_module=OK"
echo "=== unit ==="
node test3.mjs > /tmp/demo85-unit.log 2>&1; echo "unit_exit=$?"
grep -E "passed, .* failed" /tmp/demo85-unit.log | tail -2
grep -n "FAIL" /tmp/demo85-unit.log | head -30
grep -A2 "== THE UNDERCUT ==" /tmp/demo85-unit.log | head -5
grep -c "ok - undercut:" /tmp/demo85-unit.log 2>/dev/null; grep "undercut:" /tmp/demo85-unit.log | grep -v "ok - " | head
