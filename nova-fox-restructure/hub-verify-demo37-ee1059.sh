#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
sha256sum builds/demo37/index.html builds/demo37/forms.js builds/demo36/index.html
stat -c '%s %n' builds/demo37/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo37/index.html | sort | uniq -c
grep -E 'gravityCoord|formCoord|ideaCoord' builds/demo37/game3.js | head -5
echo "=== diff demo36 vs demo37 ==="
diff -rq builds/demo36 builds/demo37 || true
echo "=== git status ==="
git status --porcelain | head
echo "=== unit ==="
cd builds/demo37 && node test3.mjs 2>&1 | tail -3
