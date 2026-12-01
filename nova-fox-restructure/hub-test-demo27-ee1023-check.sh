#!/bin/bash
set -u
echo "=== TIME ==="; date '+hub local: %F %T %Z'; date -u '+utc: %F %T %Z'; hostname; uptime; node --version
python3 -c "import time; now=int(time.time()); print('EE_calc', (now-1795327200)//420+1)" || true
cd /home/wbic16/nf-repo || exit 99
echo "=== INVARIANTS BEFORE ==="
HEAD=$(git rev-parse HEAD); echo "HEAD: $HEAD"
[ "$HEAD" = "630cf54f8ca2f4ff84e5cdd005e95b6d01732f96" ] && echo "HEAD_MATCH: yes" || echo "HEAD_MATCH: NO"
cd /home/wbic16/nf-repo/builds/demo27 || exit 99
ACTUAL_SHA=$(sha256sum index.html | awk '{print $1}'); ACTUAL_SIZE=$(stat -c '%s' index.html)
echo "sha256: $ACTUAL_SHA"; echo "size: $ACTUAL_SIZE"
[ "$ACTUAL_SHA" = "0c6ebfa8841775581f78d5d3d83b76b7a9077656ca06cb6dfcff321c869eb86a" ] && echo "SHA_MATCH: yes" || echo "SHA_MATCH: NO"
[ "$ACTUAL_SIZE" = "5075105" ] && echo "SIZE_MATCH: yes" || echo "SIZE_MATCH: NO"
echo "NF_SHIP_EE lines:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "NF_SHIP_EE_974_count: $(grep -o 'NF_SHIP_EE:974' index.html | wc -l)"
echo "NF_SHIP_EE_total_count: $(grep -o 'NF_SHIP_EE:[0-9]*' index.html | wc -l)"
grep -n 'gravityCoord\|formCoord\|ideaCoord' game3.js | grep '1\.1\.1' || true
grep -q 'gravityCoord.*1\.1\.1/1\.1\.5/1\.1\.1' game3.js && echo "gravityCoord_OK: yes" || echo "gravityCoord_OK: NO"
grep -q 'formCoord.*1\.1\.1/1\.1\.6/1\.1\.1' game3.js && echo "formCoord_OK: yes" || echo "formCoord_OK: NO"
grep -q 'ideaCoord.*1\.1\.1/1\.1\.7/1\.1\.1' game3.js && echo "ideaCoord_OK: yes" || echo "ideaCoord_OK: NO"
echo "=== UNIT ==="
node test3.mjs > /tmp/demo27-test-unit.log 2>&1; echo "unit_exit: $?"
tail -n 30 /tmp/demo27-test-unit.log
grep -E "passed|failed" /tmp/demo27-test-unit.log | tail -n 10 || true
echo "unit_idea_ok_count: $(grep -c '  ok  idea:' /tmp/demo27-test-unit.log || true)"
echo "unit_idea_lines:"; grep -i 'idea:' /tmp/demo27-test-unit.log || true
echo "unit_FAIL_lines:"; grep 'FAIL' /tmp/demo27-test-unit.log || echo "no FAIL lines"
ls -l /tmp/demo27-test-unit.log
echo "=== JENKINS STABILITY ==="
systemctl show jenkins -p SubState -p ActiveState -p ActiveEnterTimestamp -p ExecMainStartTimestamp -p MainPID || true
ENTER=$(systemctl show jenkins -p ActiveEnterTimestamp --value 2>/dev/null)
ENTER_EPOCH=$(date -d "$ENTER" +%s 2>/dev/null || echo 0); NOW=$(date +%s)
echo "jenkins_up_seconds: $((NOW-ENTER_EPOCH))"; echo "jenkins_up_minutes: $(( (NOW-ENTER_EPOCH)/60 ))"
for W in 30 60; do
  SINCE=$(date -d "$W minutes ago" '+%Y-%m-%d %H:%M:%S'); echo "--- journal last $W min since: $SINCE ---"
  sudo journalctl -u jenkins --since "$SINCE" --no-pager 2>/dev/null | grep -E 'Stopped|Started|Stopping|Starting|Failed' || echo "none"
  echo "journal_stop_start_count_${W}min: $(sudo journalctl -u jenkins --since "$SINCE" --no-pager 2>/dev/null | grep -cE 'Stopped|Started|Stopping|Starting' || true)"
done
echo "--- journal start timestamps last 60min epoch list ---"
sudo journalctl -u jenkins --since "60 minutes ago" --no-pager -o short-unix 2>/dev/null | grep -E 'Started|Stopped' || echo none
echo "--- journal last 25 lines ---"
sudo journalctl -u jenkins -n 25 --no-pager 2>/dev/null | tail -n 25
echo "--- cdp processes ---"
pgrep -af 'cdp_test3' || echo "no cdp_test3 running"
ps aux | grep -E 'cdp_test3|jenkins' | grep -v grep || true
echo "--- queue ---"
echo "queue_exists:"; sudo ls -l /var/lib/jenkins/queue.xml 2>/dev/null || echo unreadable
sudo cat /var/lib/jenkins/queue.xml 2>/dev/null | head -c 3000; echo
echo "--- demo27 job builds ---"
sudo ls -1 /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ 2>/dev/null | sort -n || echo "job dir unreadable"
for d in /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/[0-9]*; do [ -d "$d" ] || continue; n=$(basename "$d"); echo "demo27 build $n: result=$(sudo grep -o '<result>[A-Z]*</result>' $d/build.xml 2>/dev/null | head -n1)"; sudo grep -E '^Finished:|Building in workspace' $d/log 2>/dev/null | head -n2 || true; done
echo "=== INVARIANTS AFTER ==="
cd /home/wbic16/nf-repo; echo "HEAD after: $(git rev-parse HEAD)"
cd builds/demo27; echo "sha after: $(sha256sum index.html | awk '{print $1}') size after: $(stat -c '%s' index.html)"
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
cd /home/wbic16/nf-repo
echo "--- git status demo20/23/25/27 ---"; git status --porcelain -- builds/demo20 builds/demo23 builds/demo25 builds/demo27 || true; echo "(end)"
echo "--- git status demo21 ---"; git status --porcelain -- builds/demo21 || true; echo "(end)"
echo "--- git status full head ---"; git status --porcelain | head -n 80 || true
echo "=== DONE ==="
