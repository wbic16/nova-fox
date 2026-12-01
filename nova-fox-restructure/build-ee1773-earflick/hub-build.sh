#!/bin/bash
set -x
cd ~/nf-build-ee1773/builds/demo175 || exit 9
python3 /tmp/hub-edit-game-ee1773.py; echo "edit-game:$?"
node --check game3.js; echo "check-game:$?"
node --check test3.mjs; echo "check-test:$?"
grep -n '_lastSoundAt' game3.js
python3 build3.py > /tmp/ee1773-build.txt 2>&1; echo "build:$?"; tail -3 /tmp/ee1773-build.txt
python3 build3.py --lite > /tmp/ee1773-lite.txt 2>&1; echo "lite:$?"; tail -3 /tmp/ee1773-lite.txt
node test3.mjs > /tmp/ee1773-unit.txt 2>&1; echo "unit:$?"
grep -E 'passed|failed' /tmp/ee1773-unit.txt | tail -3
grep -n 'ear-flick' /tmp/ee1773-unit.txt
grep -n 'FAIL' /tmp/ee1773-unit.txt | head -20 || true
