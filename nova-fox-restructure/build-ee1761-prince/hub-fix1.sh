#!/bin/bash
set -x
cd ~/nf-build-ee1761 || exit 9
cp builds/demo172/world.js builds/demo173/world.js
sha256sum builds/demo173/world.js
python3 ~/hub-edit-world-ee1761.py; echo "world-edit:$?"
cd builds/demo173 || exit 9
node --check world.js; echo "check-world:$?"
node --check game3.js; echo "check-game:$?"
node --check test3.mjs; echo "check-test:$?"
python3 build3.py > /tmp/prince-build.txt 2>&1; echo "build:$?"; tail -2 /tmp/prince-build.txt
python3 build3.py --lite > /tmp/prince-lite.txt 2>&1; echo "lite:$?"; tail -2 /tmp/prince-lite.txt
node test3.mjs > /tmp/prince-unit.txt 2>&1; echo "unit:$?"
grep -E 'passed|failed' /tmp/prince-unit.txt | tail -5
grep 'prince:' /tmp/prince-unit.txt | head -40
grep -n 'FAIL' /tmp/prince-unit.txt | head -40
tail -3 /tmp/prince-unit.txt
