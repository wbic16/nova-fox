#!/bin/bash
set -u
echo "=== HOST/TIME ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; uptime
echo "=== EXO HEAD ==="
cd /home/wbic16/nf-repo || { echo NF_REPO_MISSING; exit 0; }
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
git log --oneline -8 origin/exo
echo "--- branches recent ---"
git branch -a 2>/dev/null | head -40
git log --all --oneline --since='2026-11-27 11:35' 2>/dev/null | head -20
echo "--- consumer42 ---"
if [ -d /home/wbic16/nf-consumer42 ]; then cd /home/wbic16/nf-consumer42; echo "consumer42_HEAD=$(git rev-parse HEAD)"; git status --porcelain=v1 -b | head -20; if [ -f builds/demo55/index.html ]; then sha256sum builds/demo55/index.html builds/demo55/lite.html; stat -c '%s %n' builds/demo55/index.html builds/demo55/lite.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo55/index.html | sort | uniq -c; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo55/lite.html | sort | uniq -c; fi; ls -lt builds/ 2>/dev/null | head -20; fi
echo "=== PRODUCER AREAS nf-env ==="
ls -lt --time-style=full-iso /home/wbic16/nf-env/ 2>/dev/null | head -40
echo "--- areas ---"
ls -lt --time-style=full-iso /home/wbic16/nf-env/areas/ 2>/dev/null | head -60
for d in f12fixes w2door w3keys w4gear w5-shiplog w1-narr t1-place t3lite consumer55 mp1 mp-1 multiplayer; do echo "--- find $d ---"; find /home/wbic16/nf-env -maxdepth 3 -iname "*$d*" -printf '%T@ %TY-%Tm-%TdT%TH:%TM:%TS %p\n' 2>/dev/null | sort -nr | head -20; done
echo "--- nf-* top mtimes ---"
ls -dlt --time-style=full-iso /home/wbic16/nf-* 2>/dev/null | head -30
echo "--- recent files nf-env (last 30m) ---"
find /home/wbic16/nf-env -type f -mmin -30 -printf '%TY-%Tm-%TdT%TH:%TM %p\n' 2>/dev/null | sort | tail -40
echo "=== JENKINS ==="
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
for JOB in nova-fox-e2e nova-fox-e2e-p2dig-probe55 nova-fox-e2e-gdial-probe nova-fox-e2e-t1place-probe nova-fox-e2e-t3lite; do
  echo "--- $JOB ---"
  curl -s -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,result,building,timestamp],builds[number,result,building]{0,3}"; echo
done
echo "=== QUEUE ==="
curl -s -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name],why]"; echo
echo "=== AWSBOX STAGING (via hub ssh) ==="
timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'echo STAGING; sha256sum ~/fox-phext-launch/site/index.html 2>&1; stat -c "%s %n" ~/fox-phext-launch/site/index.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html 2>&1 | sort | uniq -c; ls -lt ~/fox-phext-launch/site/ 2>&1 | head -20; echo WEBROOT; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>&1 | sort | uniq -c; sha256sum /sites/web/fox.phext.io/index.html 2>&1; stat -c "%s %n" /sites/web/fox.phext.io/index.html 2>&1' 2>&1; echo "awsbox_exit=$?"
echo "=== DONE ==="
