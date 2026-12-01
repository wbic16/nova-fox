#!/bin/bash
set +e
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; date -Is; hostname; pwd
cd ~/nf-repo || { echo "CD_FAIL nf-repo"; exit 1; }
echo "=== GIT ==="
git fetch origin exo 2>&1 | tail -3
echo "remote_exo_tip=$(git rev-parse origin/exo)"
echo "expected_tip=969e9c3c803c84004b827142083fe091925e7870"
echo "local_head=$(git rev-parse HEAD)"
git log --oneline -3 origin/exo
echo "=== DEMO73 FILE ==="
F=builds/demo73/index.html
ls -l "$F"
echo "bytes=$(stat -c %s "$F")"
echo "expected_bytes=6078363"
echo "sha256=$(sha256sum "$F" | awk '{print $1}')"
echo "expected_sha256=c4f3a22a4957059c6c3bab3a34cf5e587c8d72174171eccfaf8cb89d8442d633"
echo "nf_ship_ee_1319_count=$(grep -a -o 'NF_SHIP_EE:1319' "$F" | wc -l)"
echo "nf_ship_ee_any:"; grep -a -o 'NF_SHIP_EE:[0-9]*' "$F" | sort | uniq -c
echo "=== JENKINS JOB CONFIG (TREE usage) ==="
sudo grep -a -E 'TREE|WORKSPACE|cd |HARNESS' /var/lib/jenkins/jobs/nova-fox-e2e/config.xml 2>/dev/null | head -30
ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | tail -5
cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>/dev/null
echo "=== BASELINE 46 FAIL NAMES (on-disk console) ==="
for b in 46 50; do
  L=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$b/log
  echo "--- build $b log=$L exists=$([ -f $L ] && echo yes || echo no)"
  if [ -f "$L" ]; then grep -a "E2E-SUMMARY" "$L" | tail -2; echo "FAIL lines $b:"; grep -a "^.*FAIL  " "$L" | sed 's/.*FAIL  //' | head -20; fi
done
echo "=== UNIT ==="
cd ~/nf-repo/builds/demo73 || { echo "CD_FAIL demo73"; exit 1; }
ls -l test3.mjs index.html 2>/dev/null
node test3.mjs > /tmp/test73-unit.log 2>&1; EC=$?
echo "unit_exit_code=$EC"
tail -5 /tmp/test73-unit.log
grep -a -E "passed|failed" /tmp/test73-unit.log | tail -5
echo "=== DONE VERIFY ==="
