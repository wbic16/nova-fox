#!/bin/bash
# READ-ONLY verifier EE 1236b - re-check of Attempt 2 coordinator production.
# No edits, commits, pushes, builds, Jenkins triggers/restarts, staging.
set -u
echo "=== HOST/TIME/LOAD ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; uptime; echo "loadavg=$(cat /proc/loadavg)"
echo "=== 1. EXO HEAD (~/nf-repo) ==="
if [ -d /home/wbic16/nf-repo ]; then
  cd /home/wbic16/nf-repo || echo CD_FAIL
  echo "local_HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
  git log -1 --format='HEAD_subject=%s HEAD_time=%ci' HEAD
  git fetch origin exo 2>&1; echo "fetch_exit=$?"
  echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
  git log -1 --format='origin_subject=%s origin_time=%ci' origin/exo 2>&1
  echo "--- ls-remote exo ---"; timeout 30 git ls-remote origin refs/heads/exo 2>&1; echo "lsremote_exit=$?"
  echo "baseline_cbbafe1da39f69b574e3899eebe30db800db13a3"
  if [ "$(git rev-parse HEAD)" = "cbbafe1da39f69b574e3899eebe30db800db13a3" ]; then echo "exo_advanced_past_cbbafe1=NO"; else echo "exo_advanced_past_cbbafe1=YES_or_DIFFERS head=$(git rev-parse HEAD)"; fi
  echo "--- origin/exo log -5 ---"; git log --oneline -5 origin/exo 2>&1
else echo "NF_REPO_MISSING"; fi
echo "=== 2. BRANCH TIPS (nf-repo) ==="
if [ -d /home/wbic16/nf-repo ]; then
  cd /home/wbic16/nf-repo
  for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-harness; do
    if git show-ref --verify --quiet "refs/heads/$b" 2>/dev/null; then
      echo "$b = $(git rev-parse refs/heads/$b) | $(git log -1 --format='%ci | %s' refs/heads/$b)"
    elif git show-ref --verify --quiet "refs/remotes/origin/$b" 2>/dev/null; then
      echo "$b (origin only) = $(git rev-parse refs/remotes/origin/$b) | $(git log -1 --format='%ci | %s' refs/remotes/origin/$b)"
    else
      echo "$b MISSING"
    fi
  done
  echo "--- worktree list ---"; git worktree list 2>&1
fi
echo "=== 3. CONSUMER WORKTREE ~/nf-a2-consumer ==="
if [ -d /home/wbic16/nf-a2-consumer ]; then
  cd /home/wbic16/nf-a2-consumer
  echo "HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
  git log -1 --format='%ci | %s' HEAD
  echo "--status-short--"; git status --short 2>&1 | head -60; echo "status_done"
  if [ -f builds/demo69/index.html ]; then
    sha256sum builds/demo69/index.html; stat -c '%s %y %n' builds/demo69/index.html
    echo "--NF_SHIP_EE occurrences--"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo69/index.html | sort | uniq -c; echo "NF_SHIP_EE_total_count=$(grep -o 'NF_SHIP_EE' builds/demo69/index.html | wc -l)"
  else echo "demo69/index.html MISSING"; ls -la builds/demo69/ 2>&1 | head -30; fi
  if [ -f builds/demo69/cdp_test3.mjs ]; then sha256sum builds/demo69/cdp_test3.mjs; stat -c '%s %y %n' builds/demo69/cdp_test3.mjs; else echo "cdp_test3.mjs MISSING"; fi
  echo "-- demo69 listing --"; ls -lt --time-style=full-iso builds/demo69/ 2>/dev/null | head -40
else echo "NF_A2_CONSUMER_MISSING"; fi
echo "=== 4. ACTIVE PROCESSES (resume #3 re-run?) ==="
ps -eo pid,etime,lstart,cmd 2>/dev/null | grep -Ei 'test3\.mjs|cdp_test3|build3\.py|nova-fox|jenkins' | grep -v grep | grep -v 'chrome.*--type=' | head -60; echo "ps_filtered_done"
echo "-- node/python specifically --"
ps -eo pid,etime,cmd 2>/dev/null | grep -E 'node |python3? ' | grep -Ei 'test3|cdp|build3|demo69|consumer' | grep -v grep | head -30; echo "ps_node_done"
echo "-- demo69 mtimes --"
stat -c '%y %s %n' /home/wbic16/nf-a2-consumer/builds/demo69/index.html /home/wbic16/nf-a2-consumer/builds/demo69/cdp_test3.mjs /home/wbic16/nf-a2-consumer/builds/demo69/game3.js /home/wbic16/nf-a2-consumer/builds/demo69/test3.mjs 2>&1
ls -lt --time-style=full-iso /tmp/*consumer* /tmp/*test3* /tmp/sky-* 2>/dev/null | head -20; echo "tmp_done"
echo "=== 5. JENKINS nova-fox-e2e (local files) ==="
echo "nextBuildNumber=$(cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>&1)"
ls -lt /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>&1 | head -12
HIGHEST=$(ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1); echo "highest_build_dir=$HIGHEST"
for n in $HIGHEST 35 34; do
  f=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/build.xml
  if [ -f "$f" ]; then echo "build $n:"; grep -o '<result>[^<]*</result>' "$f" | head -1; grep -o '<timestamp>[0-9]*</timestamp>' "$f" | head -1; grep -o '<duration>[0-9]*</duration>' "$f" | head -1; grep -o '<building>[^<]*</building>' "$f" | head -1; echo "log_tail_counts:"; grep -Eo '[0-9]+ passed|[0-9]+ failed' /var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log 2>/dev/null | tail -6; tail -3 /var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log 2>/dev/null; fi
done
if [ "${HIGHEST:-0}" -gt 34 ] 2>/dev/null; then echo "build_beyond_34=YES highest=$HIGHEST"; else echo "build_beyond_34=NO highest=${HIGHEST:-none}"; fi
echo "--- queue via API (-g, token, read-only) ---"
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
if [ -n "${TOKEN:-}" ]; then
  curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration]" 2>&1 | head -c 2000; echo
  curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name],why]" 2>&1 | head -c 1500; echo
fi
echo "=== 6. REBASE-NEEDED (hub copies) ==="
for f in /home/wbic16/nf-repo/DEV-LOOP-LOG.md /home/wbic16/DEV-LOOP-LOG.md /home/wbic16/nf-a2-consumer/DEV-LOOP-LOG.md; do if [ -f "$f" ]; then echo "found $f"; grep -n 'REBASE-NEEDED' "$f" | head -20; fi; done; echo "hub_log_grep_done"
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-repo --include='*.md' 2>/dev/null | head -20; echo "grep_repo_done (empty above = none in hub repo md files; local log not on hub = not checked hub-side beyond this)"
echo "=== 7. AWSBOX STAGING via hub route ==="
timeout 40 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'echo STAGING; sha256sum ~/fox-phext-launch/site/index.html 2>&1; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html 2>&1 | sort | uniq -c; echo NF_COUNT=$(grep -o NF_SHIP_EE ~/fox-phext-launch/site/index.html 2>/dev/null | wc -l); sha256sum ~/fox-phext-launch/site/nova-fox-full.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html 2>&1 | sort | uniq -c; ls -lt ~/fox-phext-launch/site/ 2>&1 | head -12' 2>&1; echo "awsbox_exit=$?"
echo "=== 8. LOAD ==="; cat /proc/loadavg; uptime
echo "=== DONE ==="
