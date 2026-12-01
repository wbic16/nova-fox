#!/bin/bash
set -u
cd ~/nf-build-ee1679/builds/demo157 || exit 1
node test3.mjs > /tmp/unit-t1680.log 2>&1
EC=$?
echo "unit_exit=$EC"
tail -30 /tmp/unit-t1680.log
echo "--- summary grep ---"
grep -iE 'passed|failed|[0-9]+ ok' /tmp/unit-t1680.log | tail -20
