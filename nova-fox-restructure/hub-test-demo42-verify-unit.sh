#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
EXPHEAD=7d2ec4ae16cff8d6752efd51c0360ce542630a20
EXPSHA=ce03600a2765e6f01bb0c2323c9e23e978fee18dcbccc298c28adfe655013265
echo "=== HOST ==="; hostname; date -Is; node --version; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "=== HEAD ==="; git rev-parse HEAD; git rev-parse origin/exo
[ "$(git rev-parse HEAD)" = "$EXPHEAD" ] && echo "HEAD_MATCH: yes" || echo "HEAD_MATCH: NO"
[ "$(git rev-parse origin/exo)" = "$EXPHEAD" ] && echo "ORIGIN_MATCH: yes" || echo "ORIGIN_MATCH: NO"
echo "=== STATUS demo42 demo41 demo39 ==="; git status --porcelain -- builds/demo42 builds/demo41 builds/demo39; echo "(end)"
echo "=== STATUS demo21 ==="; git status --porcelain -- builds/demo21; echo "(end)"
echo "=== INDEX demo42 ==="; sha256sum builds/demo42/index.html; stat -c '%s' builds/demo42/index.html
echo "expected_sha=$EXPSHA expected_bytes=7222576"
[ "$(sha256sum builds/demo42/index.html | awk '{print $1}')" = "$EXPSHA" ] && echo "INDEX_SHA_MATCH: yes" || echo "INDEX_SHA_MATCH: NO"
[ "$(stat -c '%s' builds/demo42/index.html)" = "7222576" ] && echo "INDEX_BYTES_MATCH: yes" || echo "INDEX_BYTES_MATCH: NO"
echo "NF1081_count=$(grep -o 'NF_SHIP_EE:1081' builds/demo42/index.html | wc -l)"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo42/index.html | sort | uniq -c
echo "=== FORMS ==="; sha256sum builds/demo42/forms.js
[ "$(sha256sum builds/demo42/forms.js | awk '{print $1}')" = "24fbde198bd7e867f0d4fe01a94794808da41a03c8718b2ba2add53d0e35da70" ] && echo "FORMS_SHA_MATCH: yes" || echo "FORMS_SHA_MATCH: NO"
echo "=== COORDS ==="
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo42/game3.js | head -20
grep -q 'gravityCoord.*1\.1\.1/1\.1\.5/1\.1\.1' builds/demo42/game3.js && echo "gravityCoord_OK: yes" || echo "gravityCoord_OK: NO"
grep -q 'formCoord.*1\.1\.1/1\.1\.6/1\.1\.1' builds/demo42/game3.js && echo "formCoord_OK: yes" || echo "formCoord_OK: NO"
grep -q 'ideaCoord.*1\.1\.1/1\.1\.7/1\.1\.1' builds/demo42/game3.js && echo "ideaCoord_OK: yes" || echo "ideaCoord_OK: NO"
echo "=== CDP PORT expect 9455 ==="; grep -n '9455' builds/demo42/cdp_test3.mjs | head
echo "=== UNIT ==="
cd /home/wbic16/nf-repo/builds/demo42
node test3.mjs > /tmp/demo42-test-unit.log 2>&1; echo "unit_exit=$?"
tail -n 40 /tmp/demo42-test-unit.log
echo "form_count=$(grep -c 'form:' /tmp/demo42-test-unit.log || true)"
grep 'form:' /tmp/demo42-test-unit.log || true
echo "form_G1_lines:"; grep 'form: G1' /tmp/demo42-test-unit.log || true
echo "form_G1_count=$(grep -c 'form: G1' /tmp/demo42-test-unit.log || true)"
echo "roadmap_lines:"; grep 'roadmap:' /tmp/demo42-test-unit.log || true
echo "idea_lines:"; grep 'idea' /tmp/demo42-test-unit.log || true
echo "passed_failed:"; grep -E 'passed|failed' /tmp/demo42-test-unit.log | tail -10
echo "FAIL_lines:"; grep 'FAIL' /tmp/demo42-test-unit.log || echo "none"
echo "=== AFTER UNIT INVARIANTS ==="
cd /home/wbic16/nf-repo; git rev-parse HEAD; git rev-parse origin/exo; sha256sum builds/demo42/index.html; stat -c '%s' builds/demo42/index.html; sha256sum builds/demo42/forms.js
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo42/index.html | sort | uniq -c
git status --porcelain -- builds/demo42 builds/demo41 builds/demo39 builds/demo21; echo "(end after status)"
echo "UNIT_LOG=/tmp/demo42-test-unit.log"
echo "=== DONE ==="
