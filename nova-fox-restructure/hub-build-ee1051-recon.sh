#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; date -Is; node --version; python3 --version
echo "=== HEAD/STATUS ==="; git rev-parse HEAD; git branch --show-current; git log --oneline -5; git status --porcelain | head -40
echo "=== BUILDS ==="; ls builds/
echo "=== DEMO35 INVARIANTS ==="
sha256sum builds/demo35/index.html; stat -c '%s' builds/demo35/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo35/index.html | sort | uniq -c
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo35/game3.js | head
grep -n '9415\|NF_PORT\|const PORT' builds/demo35/cdp_test3.mjs | head -20
ls -la builds/demo35/ | head -60
echo "=== DEMO36/37 EXIST? ==="; ls -d builds/demo36 builds/demo37 builds/demo38 2>&1
echo "=== PORTS IN CDP FILES ==="
for d in builds/demo*/; do p=$(grep -oE '94[0-9][0-9]|93[0-9][0-9]' "$d/cdp_test3.mjs" 2>/dev/null | head -1); echo "$d $p"; done
echo "=== CONSOLE PROBE GREP game3 ==="
grep -n 'probe\|leash\|fold\|console' builds/demo35/game3.js | head -120
echo "=== CONSOLE PROBE GREP cdp ==="
grep -n 'probe\|slope\|straight\|veer' builds/demo35/cdp_test3.mjs | head -200
echo "=== FILES demo35 ==="; ls builds/demo35/*.js builds/demo35/*.mjs builds/demo35/*.html builds/demo35/*.py 2>/dev/null
echo "=== JENKINS LAST ==="
echo "(skip - token in trigger script)"
