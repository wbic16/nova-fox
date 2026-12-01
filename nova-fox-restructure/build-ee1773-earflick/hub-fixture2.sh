#!/bin/bash
set -x
ls -l /tmp/hub-edit-test-ee1773.py /tmp/hub-edit-game-ee1773.py
cd ~/nf-build-ee1773/builds/demo175 || exit 9
python3 /tmp/hub-edit-test-ee1773.py; echo "edit-test:$?"
node --check test3.mjs; echo "check-test:$?"
node test3.mjs > /tmp/ee1773-fixture-unit.txt 2>&1; echo "fixture-unit-exit:$?"
grep -E 'passed|failed' /tmp/ee1773-fixture-unit.txt | tail -3
grep -n 'ear-flick' /tmp/ee1773-fixture-unit.txt
