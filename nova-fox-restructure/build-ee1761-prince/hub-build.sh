#!/bin/bash
set -x
cd ~/nf-build-ee1761 || exit 9
python3 ~/hub-edit-world-ee1761.py; echo "world-edit:$?"
python3 ~/hub-edit-game-ee1761.py; echo "game-edit:$?"
python3 ~/hub-edit-test-ee1761.py; echo "test-edit:$?"
cd builds/demo173 || exit 9
node --check world.js; echo "check-world:$?"
node --check game3.js; echo "check-game:$?"
node --check test3.mjs; echo "check-test:$?"
python3 build3.py > /tmp/prince-build.txt 2>&1; echo "build:$?"; tail -3 /tmp/prince-build.txt
python3 build3.py --lite > /tmp/prince-lite.txt 2>&1; echo "lite:$?"; tail -3 /tmp/prince-lite.txt
node test3.mjs > /tmp/prince-unit.txt 2>&1; echo "unit:$?"
grep -E 'passed|failed' /tmp/prince-unit.txt | tail -5
grep -n 'prince:' /tmp/prince-unit.txt | head -40
grep -n 'FAIL\|not ok' /tmp/prince-unit.txt | head -40
tail -5 /tmp/prince-unit.txt
