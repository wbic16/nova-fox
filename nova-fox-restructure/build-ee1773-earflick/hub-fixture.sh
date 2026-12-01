#!/bin/bash
set -x
cd ~/nf-build-ee1773/builds/demo175 || exit 9
python3 build3.py > /tmp/ee1773-fix-build.txt 2>&1; echo "build:$?"; tail -3 /tmp/ee1773-fix-build.txt
python3 build3.py --lite > /tmp/ee1773-fix-lite.txt 2>&1; echo "lite:$?"; tail -3 /tmp/ee1773-fix-lite.txt
node test3.mjs > /tmp/ee1773-pristine-unit.txt 2>&1; echo "pristine-unit:$?"; grep -E 'passed|failed' /tmp/ee1773-pristine-unit.txt | tail -3
python3 ~/hub-edit-test-ee1773.py; echo "edit-test:$?"
node --check test3.mjs; echo "check-test:$?"
node test3.mjs > /tmp/ee1773-fixture-unit.txt 2>&1; echo "fixture-unit-exit:$?"
grep -E 'passed|failed' /tmp/ee1773-fixture-unit.txt | tail -3
grep -n 'ear-flick writer' /tmp/ee1773-fixture-unit.txt
grep -n 'FAIL\|not ok' /tmp/ee1773-fixture-unit.txt | head -20
