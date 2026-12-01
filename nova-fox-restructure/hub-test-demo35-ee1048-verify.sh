#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; date -Is; node --version; uptime
echo "=== HEAD ==="; git rev-parse HEAD
echo "expected_HEAD=1584c17c33d7cdc1b8f8dd54ca1382c55121a370"
[ "$(git rev-parse HEAD)" = "1584c17c33d7cdc1b8f8dd54ca1382c55121a370" ] && echo "HEAD_MATCH: yes" || echo "HEAD_MATCH: NO"
echo "=== STATUS demo35 ==="; git status --porcelain -- builds/demo35; echo "(end demo35 status)"
echo "=== STATUS demo20 demo33 ==="; git status --porcelain -- builds/demo20 builds/demo33; echo "(end)"
echo "=== STATUS demo21 ==="; git status --porcelain -- builds/demo21; echo "(end)"
echo "=== INDEX ==="; sha256sum builds/demo35/index.html; stat -c '%s' builds/demo35/index.html
echo "NF974_count=$(grep -o 'NF_SHIP_EE:974' builds/demo35/index.html | wc -l)"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo35/index.html | sort | uniq -c
echo "=== COORDS game3.js ==="
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo35/game3.js | head -20
grep -q 'gravityCoord.*1\.1\.1/1\.1\.5/1\.1\.1' builds/demo35/game3.js && echo "gravityCoord_OK: yes" || echo "gravityCoord_OK: NO"
grep -q 'formCoord.*1\.1\.1/1\.1\.6/1\.1\.1' builds/demo35/game3.js && echo "formCoord_OK: yes" || echo "formCoord_OK: NO"
grep -q 'ideaCoord.*1\.1\.1/1\.1\.7/1\.1\.1' builds/demo35/game3.js && echo "ideaCoord_OK: yes" || echo "ideaCoord_OK: NO"
echo "=== CDP PORT (expect 9415) ==="; grep -n '9415' builds/demo35/cdp_test3.mjs | head
echo "=== UNIT ==="
cd /home/wbic16/nf-repo/builds/demo35
node test3.mjs > /tmp/demo35-ee1048-unit.log 2>&1; echo "unit_exit=$?"
tail -n 20 /tmp/demo35-ee1048-unit.log
echo "idea_count_lines=$(grep -c 'idea:' /tmp/demo35-ee1048-unit.log || true)"
grep -i 'idea:' /tmp/demo35-ee1048-unit.log || true
echo "FAIL_lines:"; grep 'FAIL' /tmp/demo35-ee1048-unit.log || echo "none"
echo "=== AFTER UNIT INVARIANTS ==="
cd /home/wbic16/nf-repo; git rev-parse HEAD; sha256sum builds/demo35/index.html; stat -c '%s' builds/demo35/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo35/index.html | sort | uniq -c
git status --porcelain -- builds/demo35 builds/demo20 builds/demo33 builds/demo21; echo "(end after status)"
echo "=== JENKINS PRE ==="; systemctl is-active jenkins; ls /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ 2>&1 | tail -5
echo "LOG /tmp/demo35-ee1048-unit.log"
echo "=== DONE ==="
