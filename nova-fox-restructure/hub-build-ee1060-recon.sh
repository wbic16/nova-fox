#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo 2>/dev/null || echo none)"
echo "=== builds list ==="
ls -d builds/demo* 2>/dev/null | tail -20
echo "=== demo36 invariants ==="
sha256sum builds/demo36/index.html; stat -c '%s' builds/demo36/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo36/index.html | sort | uniq -c
grep -E 'gravityCoord|formCoord|ideaCoord' builds/demo36/game3.js | head -5
echo "=== demo37 exists? ==="
if [ -e builds/demo37 ]; then echo DEMO37_EXISTS; ls -ld builds/demo37; git status --porcelain -- builds/demo37 | head; else echo DEMO37_ABSENT; fi
echo "=== git status ==="
git status --porcelain | head -20
echo "=== forms.js head stats ==="
wc -c builds/demo36/forms.js builds/demo36/test3.mjs builds/demo36/index.html
sha256sum builds/demo36/forms.js
echo "=== forms svgNaturalSize / frame bounds ==="
grep -n 'svgNaturalSize\|svgContent\|frameNeed\|formFit\|FORM_LIMITS\|function.*[Bb]ounds\|bounds' builds/demo36/forms.js | head -80
