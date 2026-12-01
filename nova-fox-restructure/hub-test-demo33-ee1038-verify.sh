#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; date -Is; node --version
echo "=== HEAD ==="; git rev-parse HEAD; git log --oneline -5; git branch --show-current
echo "contains c876a5f?"; git merge-base --is-ancestor c876a5f HEAD 2>&1 && echo "ANCESTOR_YES" || echo "ANCESTOR_NO_OR_UNKNOWN"
git show -s --oneline c876a5f 2>&1 | head
echo "=== STATUS demo33 ==="; git status --porcelain -- builds/demo33
echo "=== INDEX ==="; sha256sum builds/demo33/index.html; stat -c '%s %n' builds/demo33/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo33/index.html | sort | uniq -c
echo "NF974_count=$(grep -o 'NF_SHIP_EE:974' builds/demo33/index.html | wc -l)"
echo "=== COORDS ==="
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo33/game3.js | head -20
grep -o 'gravityCoord[^,]*' builds/demo33/index.html | head -3
grep -c '1.1.1/1.1.5/1.1.1' builds/demo33/index.html; grep -c '1.1.1/1.1.6/1.1.1' builds/demo33/index.html; grep -c '1.1.1/1.1.7/1.1.1' builds/demo33/index.html
echo "=== CDP PORT ==="; grep -n '9407' builds/demo33/cdp_test3.mjs | head
echo "=== UNIT ==="
cd /home/wbic16/nf-repo/builds/demo33
node test3.mjs > /tmp/demo33-ee1038-unit.log 2>&1; echo "unit_exit=$?"
cat /tmp/demo33-ee1038-unit.log
echo "--- unit counts ---"
grep -E 'passed|failed' /tmp/demo33-ee1038-unit.log | tail -10
echo "idea_ok=$(grep -c 'ok.*idea:' /tmp/demo33-ee1038-unit.log || true)"
echo "idea_total=$(grep -c 'idea:' /tmp/demo33-ee1038-unit.log || true)"
grep -i 'idea:' /tmp/demo33-ee1038-unit.log || true
echo "FAIL_lines:"; grep 'FAIL' /tmp/demo33-ee1038-unit.log || echo "none"
echo "=== AFTER UNIT INVARIANTS ==="
cd /home/wbic16/nf-repo; git rev-parse HEAD; sha256sum builds/demo33/index.html; stat -c '%s' builds/demo33/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo33/index.html | sort | uniq -c; git status --porcelain -- builds/demo33
echo "=== JENKINS PRE ==="
systemctl is-active jenkins; systemctl show jenkins -p ActiveEnterTimestamp --value
ls /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ 2>&1 | tail -20
