#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
python3 /tmp/hub-edit-world.py && python3 /tmp/hub-edit-game.py
node --check world.js && echo "world.js check OK"
node --check game3.js && echo "game3.js check OK"
node --check test3.mjs && echo "test3.mjs check OK"
python3 build3.py 2>&1 | tail -2
python3 build3.py --lite 2>&1 | tail -2
echo "=== unit ==="
node test3.mjs 2>&1 | tail -2
node test3.mjs 2>&1 | grep "^FAIL" | head -30
