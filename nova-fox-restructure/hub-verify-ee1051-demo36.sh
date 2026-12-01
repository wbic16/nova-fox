#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
sha256sum builds/demo36/index.html; stat -c '%s' builds/demo36/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo36/index.html | sort | uniq -c
grep -E 'gravityCoord|formCoord|ideaCoord' builds/demo36/game3.js | head -5
diff -rq builds/demo35 builds/demo36 || true
git status --porcelain | head
echo "=== Jenkins build 18 ==="
ls /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/18/ 2>/dev/null
grep -E 'Finished:|BUILD' /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/18/log 2>/dev/null | tail -3
tail -5 /tmp/demo36-ee1051b-console.log 2>/dev/null
grep -c 'idea door' /tmp/demo36-ee1051b-console.log 2>/dev/null || true
