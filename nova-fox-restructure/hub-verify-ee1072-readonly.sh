#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; date -Is
echo "=== HEAD ==="; git rev-parse HEAD; git rev-parse origin/exo
echo "expected_HEAD=33426b309d5df702b2db3170cbf9489c6425aa4e"
[ "$(git rev-parse HEAD)" = "33426b309d5df702b2db3170cbf9489c6425aa4e" ] && echo "HEAD_MATCH: yes" || echo "HEAD_MATCH: NO"
[ "$(git rev-parse origin/exo)" = "33426b309d5df702b2db3170cbf9489c6425aa4e" ] && echo "ORIGIN_MATCH: yes" || echo "ORIGIN_MATCH: NO"
echo "=== STATUS demo39 demo38 demo36 ==="; git status --porcelain -- builds/demo39 builds/demo38 builds/demo36; echo "(end status39_38_36)"
echo "=== STATUS demo21 ==="; git status --porcelain -- builds/demo21; echo "(end status21)"
echo "=== INDEX demo39 ==="; sha256sum builds/demo39/index.html; stat -c '%s' builds/demo39/index.html
echo "expected_sha=04f31f918e5e12de10b2e1e535e25e1c4cbf29b8b202754bfb1b00bebaa3733b expected_bytes=5086578"
echo "NF974_count=$(grep -o 'NF_SHIP_EE:974' builds/demo39/index.html | wc -l)"
echo "ALL_NF_TOKENS:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo39/index.html | sort | uniq -c
echo "=== COORDS game3.js ==="
grep -n 'gravityCoord' builds/demo39/game3.js | head -5
grep -n 'formCoord' builds/demo39/game3.js | head -5
grep -n 'ideaCoord' builds/demo39/game3.js | head -5
grep -n 'boardCoord\|1\.1\.1/1\.1\.2/1\.1\.1' builds/demo39/game3.js | head -10
grep -q 'gravityCoord.*1\.1\.1/1\.1\.5/1\.1\.1' builds/demo39/game3.js && echo "gravityCoord_OK: yes" || echo "gravityCoord_OK: NO"
grep -q 'formCoord.*1\.1\.1/1\.1\.6/1\.1\.1' builds/demo39/game3.js && echo "formCoord_OK: yes" || echo "formCoord_OK: NO"
grep -q 'ideaCoord.*1\.1\.1/1\.1\.7/1\.1\.1' builds/demo39/game3.js && echo "ideaCoord_OK: yes" || echo "ideaCoord_OK: NO"
grep -q '1\.1\.1/1\.1\.2/1\.1\.1' builds/demo39/game3.js && echo "boardCoord_OK: yes" || echo "boardCoord_OK: NO"
echo "=== DONE HUB ==="
