#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; date -Is; echo "unix_now=$(date +%s)"
echo "EE_AT_VERIFY=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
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
echo "=== AWSBOX via hub route (read-only) ==="
ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'echo STAGED; sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %n" ~/fox-phext-launch/site/index.html; echo STAGED_TOKENS; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo STAGED_NF1046_count=$(grep -o "NF_SHIP_EE:1046" ~/fox-phext-launch/site/index.html | wc -l); echo WEBROOT; sha256sum /sites/web/fox.phext.io/index.html; stat -c "%s %n" /sites/web/fox.phext.io/index.html; echo WEBROOT_TOKENS; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c; echo WEBROOT_NF1037_count=$(grep -o "NF_SHIP_EE:1037" /sites/web/fox.phext.io/index.html | wc -l)'
echo "awsbox_ssh_exit=$?"
echo "expected_staged_sha=7b4f00e761173bc26aeefe96d6aeb9a4d0be08868396b58c913c9c787438e3bf expected_staged_bytes=1688448 expected_staged_token=NF_SHIP_EE:1046x1"
echo "expected_webroot_sha=17f90b299f42bd1a5e4d4c9a487a23b75a0d23c9a0745cfc5a808021a7d3550e expected_webroot_token=NF_SHIP_EE:1037x1"
echo "=== DONE HUB ==="
