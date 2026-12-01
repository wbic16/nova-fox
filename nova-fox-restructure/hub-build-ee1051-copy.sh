#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "=== pre-copy demo35 verify ==="
git rev-parse HEAD
sha256sum builds/demo35/index.html; stat -c '%s' builds/demo35/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo35/index.html | sort | uniq -c
git status --porcelain -- builds/demo35; echo "(demo35 clean if empty above)"
git status --porcelain -- builds/demo21; echo "(demo21 pre-existing edit above - preserve)"
if [ -e builds/demo36 ]; then echo "DEMO36_EXISTS_ABORT"; exit 3; fi
cp -a builds/demo35 builds/demo36
echo "=== post-copy demo36 verify ==="
sha256sum builds/demo36/index.html; stat -c '%s' builds/demo36/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo36/index.html | sort | uniq -c
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo36/game3.js | head -4
echo "=== chrome candidates ==="
ls -d ~/.cache/ms-playwright/chromium-*/chrome-linux/chrome 2>/dev/null || ls ~/.cache/ms-playwright/ 2>/dev/null
echo "=== jenkins job env hints ==="
ls /tmp/*.log | head
grep -rn 'NF_CHROME' builds/demo36/cdp_test3.mjs | head -5
