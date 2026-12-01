#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 1
node test3.mjs > /tmp/demo82-unit1418.log 2>&1
echo "unit_exit=$?"
tail -5 /tmp/demo82-unit1418.log
grep -E "passed|failed" /tmp/demo82-unit1418.log | tail -3
cd ~/nf-repo
echo "--- diff numstat ---"
diff -u builds/demo81/cdp_test3.mjs builds/demo82/cdp_test3.mjs | grep -c '^+' 
diff -u builds/demo81/cdp_test3.mjs builds/demo82/cdp_test3.mjs | grep -c '^-'
git status --porcelain | head -20
