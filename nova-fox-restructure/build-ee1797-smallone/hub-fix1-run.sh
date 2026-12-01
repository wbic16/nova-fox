#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
python3 /tmp/hub-fix1.py
cp game3.js /tmp/game3-check.mjs && node --check /tmp/game3-check.mjs && echo "game3.js (as module) check OK"
python3 build3.py 2>&1 | tail -2
python3 build3.py --lite 2>&1 | tail -2
node --check _built_module3.mjs && echo "built module check OK"
echo "=== unit ==="
node test3.mjs 2>&1 | tail -2
node test3.mjs 2>&1 | grep "^FAIL" | head -10
sha256sum index.html lite.html world.js game3.js test3.mjs
grep -o "NF_SHIP_EE:[0-9]*" _built_module3.mjs | sort | uniq -c
