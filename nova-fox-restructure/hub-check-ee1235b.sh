#!/bin/bash
set -u
echo "=== FOLLOWUP TIME ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; cat /proc/loadavg
cd /home/wbic16/nf-repo || exit 1
echo "exo_HEAD=$(git rev-parse HEAD)"
timeout 30 git ls-remote origin refs/heads/exo 2>&1
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-skysso a2-carve a2-harness a2-consumer; do echo "$b = $(git rev-parse refs/heads/$b 2>/dev/null || echo MISSING) | $(git log -1 --format='%ci | %s' refs/heads/$b 2>/dev/null)"; done
for d in /home/wbic16/nf-a2-consumer /home/wbic16/nf-a2-skysso /home/wbic16/nf-a2-harness; do echo "--- WT $d ---"; ( cd "$d" && echo "HEAD=$(git rev-parse HEAD)" && git status --porcelain=v1 | head -20 ); done
echo "--- skysso demo69 cylinder count in its worktree ---"
grep -c 'CylinderGeometry' /home/wbic16/nf-a2-skysso/builds/demo69/game3.js 2>/dev/null || echo no_game3
echo "--- consumer demo69 shas ---"
sha256sum /home/wbic16/nf-a2-consumer/builds/demo69/cdp_test3.mjs /home/wbic16/nf-a2-consumer/builds/demo69/index.html 2>/dev/null
grep -o 'NF_SHIP_EE:[0-9]*' /home/wbic16/nf-a2-consumer/builds/demo69/index.html | sort | uniq -c
echo "--- active non-chromium work processes ---"
ps -eo pid,etime,cmd 2>/dev/null | grep -Ei 'consumer-|skysso|carve|harness|build3|test3|cdp_test|jenkins' | grep -v grep | grep -v chrome | head -30; echo ps_done
ls -lt --time-style=full-iso /tmp/sky-* /tmp/*consumer* /home/wbic16/consumer-*.sh /home/wbic16/a2skysso-*.sh 2>/dev/null | head -25
echo "--- jenkins api (-g) ---"
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration]" 2>&1 | head -c 2000; echo
curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/queue/api/json" 2>&1 | head -c 1000; echo
cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>&1
ls -lt /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>&1 | head -6
echo "=== DONE ==="
