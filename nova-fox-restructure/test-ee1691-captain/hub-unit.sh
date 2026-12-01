#!/bin/bash
set -u
cd ~/nf-build-ee1690/builds/demo159 || exit 1
node test3.mjs > /tmp/unit-t1691.log 2>&1
EC=$?
echo "unit_exit=$EC"
tail -30 /tmp/unit-t1691.log
echo "--- summary grep ---"
grep -iE 'passed|failed' /tmp/unit-t1691.log | tail -20
echo "--- captain pins ---"
grep -c "captain:" /tmp/unit-t1691.log || true
grep "captain:" /tmp/unit-t1691.log | head -40
echo "captain_ok_count: $(grep -c 'ok.*captain:' /tmp/unit-t1691.log || true)"
