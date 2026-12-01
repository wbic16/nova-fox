#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== INVARIANTS AFTER ==="; date '+hub: %F %T %Z'
HEAD=$(git rev-parse HEAD); echo "HEAD: $HEAD"; [ "$HEAD" = "6420f878cfc88cc73b269265eda5ac23c6b95d00" ] && echo "HEAD_MATCH: yes" || echo "HEAD_MATCH: NO"
cd builds/demo25; sha256sum index.html; stat -c '%s' index.html
ACTUAL_SHA=$(sha256sum index.html | awk '{print $1}'); ACTUAL_SIZE=$(stat -c '%s' index.html)
[ "$ACTUAL_SHA" = "0c6ebfa8841775581f78d5d3d83b76b7a9077656ca06cb6dfcff321c869eb86a" ] && echo "SHA_MATCH: yes" || echo "SHA_MATCH: NO"
[ "$ACTUAL_SIZE" = "5075105" ] && echo "SIZE_MATCH: yes" || echo "SIZE_MATCH: NO"
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
grep -n 'gravityCoord\|formCoord\|ideaCoord' game3.js | grep '1\.1\.1' || true
cd /home/wbic16/nf-repo; git status --porcelain -- builds/demo20 builds/demo21 builds/demo23 builds/demo25 || true
echo "=== DONE ==="
