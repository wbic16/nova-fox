#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
for f in game3.js test3.mjs cdp_test3.mjs speedrun.js; do node --check $f || echo "SYNTAX FAIL: $f"; done
python3 -m py_compile build3.py && echo PY-OK
python3 build3.py
node test3.mjs 2>&1 | tail -1
node test3.mjs 2>&1 | grep '^FAIL' | head -8
