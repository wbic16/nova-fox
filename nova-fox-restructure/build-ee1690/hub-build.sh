#!/bin/bash
set -u
cd ~/nf-build-ee1690/builds/demo159
echo "== build full =="
python3 build3.py; echo "build_exit:$?"
echo "== build lite =="
python3 build3.py --lite; echo "lite_exit:$?"
sha256sum index.html _built_module3.mjs lite.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" game3.js | sort | uniq -c
grep -c "NF_SHIP_EE:" index.html || true
ls assets/
