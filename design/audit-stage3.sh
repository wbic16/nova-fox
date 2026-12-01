#!/bin/bash
# Stage 3: demo19 status + editor/vision bindings in shipped sources
set -u
cd ~/nf-repo || exit 1
echo "=== demo19 index markers ==="
for m in "nf.scheme" "AWEF" "Controls:"; do printf "%-14s %s\n" "$m" "$(grep -c -F "$m" builds/demo19/index.html || true)"; done
ls -l builds/demo19/index.html
sha256sum builds/demo19/index.html
echo "=== demo19 game3.js scheme lines ==="
grep -n "nf.scheme" builds/demo19/game3.js | head -5
echo "=== any scheme report anywhere in repo ==="
find . -iname "*scheme*" | head
echo "=== form editor open path (demo20 sources) ==="
grep -n -i "formeditor\|form editor\|openFormEditor\|editForm" builds/demo20/game3.js | head -8
echo "=== fox vision toggle (demo20) ==="
grep -n -i "foxvision\|fox vision" builds/demo20/game3.js | head -6
echo "=== shop open (demo20) ==="
grep -n -i "openshop\|shopopen\|toggleShop" builds/demo20/game3.js | head -6
echo "=== console commands list (demo20) ==="
grep -n "rift-straight" builds/demo20/game3.js | head -3
echo "=== testclient checks ==="
ls engine/testclient/
grep -n "name:" engine/testclient/checks.mjs | head -30
