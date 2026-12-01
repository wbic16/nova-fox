#!/bin/bash
set -u
echo "=== HOST/TIME ==="; hostname; date -Is; echo "unix_now=$(date +%s)"; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; uptime
echo "=== TASK1: nf-repo fetch/status ==="
cd /home/wbic16/nf-repo || { echo "NF_REPO_MISSING"; exit 0; }
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "HEAD=$(git rev-parse HEAD)"
echo "origin/exo=$(git rev-parse origin/exo)"
echo "--- log origin/exo last 10 ---"; git log --oneline -10 origin/exo
echo "--- branch/status ---"; git status --porcelain=v1 -b | head -60; echo "(end status)"
echo "--- worktrees ---"; git worktree list 2>&1
echo "--- untracked demo55 in nf-repo? ---"; ls -d builds/demo55 builds/demo56 builds/demo43 builds/demo42 2>/dev/null; echo "---"
echo "=== nf-consumer42 ==="
if [ -d /home/wbic16/nf-consumer42 ]; then
  cd /home/wbic16/nf-consumer42 && echo "consumer42 HEAD=$(git rev-parse HEAD 2>&1)" && git status --porcelain=v1 -b 2>&1 | head -30; ls -d builds/demo55 2>/dev/null && ls -l builds/demo55/index.html builds/demo55/test3.mjs 2>&1 | head
else echo "nf-consumer42 ABSENT"; fi
echo "=== other worktrees/areas ==="; ls -d /home/wbic16/nf-* /home/wbic16/*consumer* 2>/dev/null; ls /tmp/*consumer55* /tmp/*demo55* 2>/dev/null | head -20
echo "=== TASK2: Jenkins nova-fox-e2e #24 ==="
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/tmp/sudoerr.txt | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(cat /root/ldap-credentials.txt 2>>/tmp/sudoerr.txt | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//'); fi
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no) token_len=${#TOKEN}"; echo "sudoerr:"; cat /tmp/sudoerr.txt 2>/dev/null | head -5
ls -l /home/wbic16/hub-japi.sh ~/hub-japi.sh /usr/local/bin/hub-japi.sh 2>/dev/null; find /home/wbic16 -maxdepth 2 -name 'hub-japi.sh' 2>/dev/null | head -3
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e"
echo "--- job api ---"; curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,result,building],builds[number,result,building]{0,6}" ; echo
echo "--- build 24 api ---"; curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/24/api/json" > /tmp/ee1128-b24-api.json; cat /tmp/ee1128-b24-api.json | head -c 3000; echo
echo "--- build 24 params ---"; curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/24/api/json?tree=actions[parameters[name,value]],result,building,duration,timestamp,displayName"; echo
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/24/consoleText" > /tmp/ee1128-b24-console.txt; echo "console_lines=$(wc -l < /tmp/ee1128-b24-console.txt) console_bytes=$(wc -c < /tmp/ee1128-b24-console.txt)"
echo "--- console head 30 ---"; head -30 /tmp/ee1128-b24-console.txt
echo "--- console FAIL lines ---"; grep -n 'FAIL' /tmp/ee1128-b24-console.txt || echo "NO_FAIL_LINES"
echo "--- console counts ---"; grep -E 'passed|failed|ok /|FAIL' /tmp/ee1128-b24-console.txt | tail -20
echo "ok_count=$(grep -c '  ok' /tmp/ee1128-b24-console.txt || true) fail_count=$(grep -c 'FAIL' /tmp/ee1128-b24-console.txt || true)"
echo "--- console tail 40 ---"; tail -40 /tmp/ee1128-b24-console.txt
echo "=== TASK4: demo55 unit (consumer42 worktree if clean) ==="
if [ -d /home/wbic16/nf-consumer42/builds/demo55 ]; then
  cd /home/wbic16/nf-consumer42/builds/demo55 && echo "demo55 files:" && ls -l index.html lite.html test3.mjs 2>&1 | head && grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c && sha256sum index.html && timeout 300 node test3.mjs > /tmp/ee1128-demo55-unit.log 2>&1; echo "unit_exit=$?"; tail -5 /tmp/ee1128-demo55-unit.log; grep -E 'passed|failed' /tmp/ee1128-demo55-unit.log | tail -3
else echo "SKIP_UNIT: no nf-consumer42/builds/demo55"; fi
echo "=== TASK6c: file overlap Item5 vs demo55/T2 ==="
cd /home/wbic16/nf-repo
echo "--- commits ---"; git log --oneline 7faf5dd..origin/exo 2>&1 | head -25
echo "--- 762ca44 stat (demo55 composition) ---"; git show --stat --oneline 762ca446eef26454f25ce2e95af8663b0412372d 2>&1 | head -40
echo "--- 66d0170 stat (Item5) ---"; git show --stat --oneline 66d01703a1f28e52743a0931dfbba0178956a480 2>&1 | head -20
echo "--- post-66d0170 commits (T2?) ---"; git log --oneline 66d01703a1f28e52743a0931dfbba0178956a480..origin/exo 2>&1 | head -10
for c in $(git rev-list 66d01703a1f28e52743a0931dfbba0178956a480..origin/exo 2>/dev/null); do echo "--- $c ---"; git show --stat --oneline $c | head -20; done
echo "--- tunnelServesLink presence ---"
for t in demo42 demo43 demo55 demo56; do for wt in /home/wbic16/nf-repo /home/wbic16/nf-consumer42; do if [ -f $wt/builds/$t/world.js ]; then echo "$wt $t world=$(grep -c tunnelServesLink $wt/builds/$t/world.js 2>/dev/null) game=$(grep -c tunnelServesLink $wt/builds/$t/game3.js 2>/dev/null)"; fi; done; done
git show origin/exo:builds/demo55/world.js 2>/dev/null | grep -c tunnelServesLink; echo "demo55@exo world tunnelServesLink count above"
git show origin/exo:builds/demo56/world.js 2>/dev/null | grep -c tunnelServesLink; echo "demo56@exo world count above (if tree exists)"
echo "=== TASK5: awsbox staging read-only via hub ==="
timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'echo STAGED; sha256sum ~/fox-phext-launch/site/index.html 2>&1; stat -c "%s" ~/fox-phext-launch/site/index.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html 2>&1 | sort | uniq -c; ls ~/fox-phext-launch/site/ 2>&1 | head; echo WEBROOT; sha256sum /sites/web/fox.phext.io/index.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>&1 | sort | uniq -c' 2>&1; echo "awsbox_ssh_exit=$?"
echo "=== DONE ==="
