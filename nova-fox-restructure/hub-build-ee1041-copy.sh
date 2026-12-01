#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "=== pre-copy demo33 verify ==="
git rev-parse HEAD
sha256sum builds/demo33/index.html; stat -c '%s' builds/demo33/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo33/index.html | sort | uniq -c
git status --porcelain -- builds/demo33; echo "(demo33 clean if empty above)"
if [ -e builds/demo35 ]; then echo "DEMO35_EXISTS_ABORT"; exit 3; fi
cp -a builds/demo33 builds/demo35
echo "=== post-copy demo35 verify ==="
sha256sum builds/demo35/index.html; stat -c '%s' builds/demo35/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo35/index.html | sort | uniq -c
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo35/game3.js | head -4
grep -n '9407' builds/demo35/cdp_test3.mjs | head -3
cd builds/demo35 && node test3.mjs > /tmp/demo35-pre-unit.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/demo35-pre-unit.log
