#!/bin/bash
set -eu
cd ~/nf-build-ee1690
python3 /tmp/hub-fix1-1690.py
node --check builds/demo159/world.js && echo world-ok
node --check builds/demo159/game3.js && echo game-ok
node --check builds/demo159/test3.mjs && echo test-ok
cd builds/demo159
python3 build3.py > /tmp/build1-1690.log 2>&1; echo "build:$?"; tail -2 /tmp/build1-1690.log
python3 build3.py --lite > /tmp/build2-1690.log 2>&1; echo "lite:$?"; tail -2 /tmp/build2-1690.log
sha256sum index.html _built_module3.mjs lite.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
node test3.mjs > /tmp/test2-1690.log 2>&1; echo "test_exit:$?"
tail -3 /tmp/test2-1690.log
grep -n "FAIL" /tmp/test2-1690.log | head -20 || true
grep -c "ok  captain:" /tmp/test2-1690.log || true
