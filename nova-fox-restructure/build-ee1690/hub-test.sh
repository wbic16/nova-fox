#!/bin/bash
set -u
cd ~/nf-build-ee1690/builds/demo159
node test3.mjs > /tmp/test-1690.log 2>&1; echo "test_exit:$?"
tail -20 /tmp/test-1690.log
echo "== captain lines =="
grep -n "captain:" /tmp/test-1690.log | head -40
grep -c "FAIL" /tmp/test-1690.log || true
grep -n "THE CAPTAIN" /tmp/test-1690.log | head
