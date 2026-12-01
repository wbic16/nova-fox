#!/bin/bash
set -u
cd ~/nf-repo || exit 99
echo "=== HEAD ==="
git rev-parse HEAD
echo "=== STATUS demo20/21/23/25/27 ==="
git status --porcelain -- builds/demo20 builds/demo21 builds/demo23 builds/demo25 builds/demo27
echo "=== INDEX ==="
sha256sum builds/demo27/index.html
stat -c '%s %n' builds/demo27/index.html
echo "NF_SHIP_EE count:"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo27/index.html | sort | uniq -c
grep -c 'NF_SHIP_EE:974' builds/demo27/index.html || true
echo "=== COORDS game3.js ==="
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo27/game3.js | head -20
echo "=== UNIT ==="
cd builds/demo27
node test3.mjs > /tmp/demo27-test-unit.log 2>&1
echo "unit_exit=$?"
tail -20 /tmp/demo27-test-unit.log
grep -c 'idea:' /tmp/demo27-test-unit.log || true
grep -E 'passed|failed' /tmp/demo27-test-unit.log | tail -5
echo "=== JAPI FIND ==="
ls -l ~/hub-japi.sh /home/wbic16/hub-japi.sh 2>&1; find /home/wbic16 -maxdepth 2 -name 'hub-japi.sh' 2>/dev/null
cat ~/hub-japi.sh 2>/dev/null || cat /home/wbic16/hub-japi.sh 2>/dev/null || echo "no japi at home root"
echo "=== JENKINS SERVICE ==="
systemctl is-active jenkins 2>&1; systemctl show jenkins -p ActiveEnterTimestamp --value 2>&1 | head
ls /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ 2>&1 | tail -20
