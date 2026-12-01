#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; date -Is; node --version
echo "=== HEAD ==="; git rev-parse HEAD; git log --oneline -3; git status --porcelain | head -30
echo "=== BUILDS ==="; ls builds/
echo "=== DEMO33 INVARIANTS ==="
sha256sum builds/demo33/index.html; stat -c '%s' builds/demo33/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo33/index.html | sort | uniq -c
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo33/game3.js | head
grep -n '9407\|NF_PORT\|const PORT' builds/demo33/cdp_test3.mjs | head -20
echo "=== PORTS IN CDP FILES ==="
for d in builds/demo*/; do p=$(grep -o '94[0-9][0-9]\|93[0-9][0-9]' "$d/cdp_test3.mjs" 2>/dev/null | head -1); echo "$d $p"; done
echo "=== LISTENING PORTS 93xx-94xx ==="
ss -ltn 2>/dev/null | grep -E ':9[34][0-9][0-9]' || echo none
echo "=== DEMO33 STATUS ==="; git status --porcelain -- builds/demo33; echo "(clean if empty)"
