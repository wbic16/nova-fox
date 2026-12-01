#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN=$(git rev-parse origin/exo)"
sha256sum builds/demo38/index.html; stat -c '%s' builds/demo38/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo38/index.html | sort | uniq -c
if [ -e builds/demo39 ]; then echo DEMO39_EXISTS_ABORT; exit 3; fi
cp -a builds/demo38 builds/demo39
echo "=== demo39 verify ==="
sha256sum builds/demo39/index.html; stat -c '%s' builds/demo39/index.html
grep -c '9439' builds/demo38/cdp_test3.mjs || echo "9439 unused in demo38 (good)"
ls builds/demo39 | head -40
