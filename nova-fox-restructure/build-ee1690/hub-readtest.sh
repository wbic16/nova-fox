#!/bin/bash
set -u
tail -8 /tmp/test-1690.log
echo "== captain =="
grep -n "captain:" /tmp/test-1690.log
echo "== fails =="
grep -n "FAIL" /tmp/test-1690.log | head -40
echo "== summary grep =="
grep -n "passed" /tmp/test-1690.log | tail -5
