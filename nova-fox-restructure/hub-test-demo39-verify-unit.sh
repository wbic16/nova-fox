#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; date -Is; node --version; uptime
echo "=== HEAD ==="; git rev-parse HEAD; git rev-parse origin/exo
echo "expected_HEAD=33426b309d5df702b2db3170cbf9489c6425aa4e"
[ "$(git rev-parse HEAD)" = "33426b309d5df702b2db3170cbf9489c6425aa4e" ] && echo "HEAD_MATCH: yes" || echo "HEAD_MATCH: NO"
[ "$(git rev-parse origin/exo)" = "33426b309d5df702b2db3170cbf9489c6425aa4e" ] && echo "ORIGIN_MATCH: yes" || echo "ORIGIN_MATCH: NO"
echo "=== STATUS demo39 demo38 demo36 ==="; git status --porcelain -- builds/demo39 builds/demo38 builds/demo36; echo "(end)"
echo "=== STATUS demo21 ==="; git status --porcelain -- builds/demo21; echo "(end)"
echo "=== INDEX demo39 ==="; sha256sum builds/demo39/index.html; stat -c '%s' builds/demo39/index.html
echo "expected_sha=04f31f918e5e12de10b2e1e535e25e1c4cbf29b8b202754bfb1b00bebaa3733b expected_bytes=5086578"
echo "NF974_count=$(grep -o 'NF_SHIP_EE:974' builds/demo39/index.html | wc -l)"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo39/index.html | sort | uniq -c
echo "=== COORDS ==="
grep -n 'gravityCoord\|formCoord\|ideaCoord\|boardCoord\|1\.1\.1/1\.1\.2/1\.1\.1' builds/demo39/game3.js builds/demo39/ideas.js builds/demo39/*.js 2>/dev/null | head -40
grep -q 'gravityCoord.*1\.1\.1/1\.1\.5/1\.1\.1' builds/demo39/game3.js && echo "gravityCoord_OK: yes" || echo "gravityCoord_OK: NO-check-other-files"
grep -q 'formCoord.*1\.1\.1/1\.1\.6/1\.1\.1' builds/demo39/game3.js && echo "formCoord_OK: yes" || echo "formCoord_OK: NO-check-other-files"
grep -q 'ideaCoord.*1\.1\.1/1\.1\.7/1\.1\.1' builds/demo39/game3.js && echo "ideaCoord_OK: yes" || echo "ideaCoord_OK: NO-check-other-files"
grep -rq '1\.1\.1/1\.1\.2/1\.1\.1' builds/demo39/game3.js builds/demo39/ideas.js && echo "boardCoord_OK: yes" || echo "boardCoord_OK: NO"
echo "=== CDP PORT (expect 9439) ==="; grep -n '9439' builds/demo39/cdp_test3.mjs | head
echo "=== UNIT ==="
cd /home/wbic16/nf-repo/builds/demo39
node test3.mjs > /tmp/demo39-test-unit.log 2>&1; echo "unit_exit=$?"
tail -n 30 /tmp/demo39-test-unit.log
echo "roadmap_ok_count=$(grep -c 'roadmap:' /tmp/demo39-test-unit.log || true)"
grep 'roadmap:' /tmp/demo39-test-unit.log || true
echo "form_lines=$(grep -c 'form:' /tmp/demo39-test-unit.log || true)"
grep 'form:' /tmp/demo39-test-unit.log || true
echo "idea_lines=$(grep -c 'idea:' /tmp/demo39-test-unit.log || true)"
grep 'idea:' /tmp/demo39-test-unit.log || true
echo "passed_failed_lines:"; grep -E 'passed|failed' /tmp/demo39-test-unit.log | tail -10
echo "FAIL_lines:"; grep 'FAIL' /tmp/demo39-test-unit.log || echo "none"
echo "=== AFTER UNIT INVARIANTS ==="
cd /home/wbic16/nf-repo; git rev-parse HEAD; git rev-parse origin/exo; sha256sum builds/demo39/index.html; stat -c '%s' builds/demo39/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo39/index.html | sort | uniq -c
git status --porcelain -- builds/demo39 builds/demo38 builds/demo36 builds/demo21; echo "(end after status)"
echo "=== DONE ==="
