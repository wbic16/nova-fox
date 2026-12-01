#!/bin/bash
# READ-ONLY verifier EE 1242. No edits/commits/pushes/triggers/restarts/staging writes.
set -u
echo "=== 8. TIME / EE / LOAD (start) ==="
hostname; TZ=America/Chicago date '+CST %Y-%m-%d %H:%M:%S %Z'; date -Is; date -u -Is
NOW=$(date +%s); echo "now_unix=$NOW EE=$(( (NOW - 1795327200) / 420 + 1 ))"
cat /proc/loadavg; uptime
echo "=== 1. EXO HEAD ~/nf-repo ==="
cd /home/wbic16/nf-repo 2>/dev/null || { echo NF_REPO_MISSING; exit 0; }
echo "local_HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "--- ls-remote exo ---"; timeout 30 git ls-remote origin refs/heads/exo 2>&1; echo "lsremote_exit=$?"
echo "claim_merge=86ba3f945722af3d53f0864b5f2d038c31d00c4e baseline=cbbafe1da39f69b574e3899eebe30db800db13a3"
echo "--- origin/exo log -8 ---"; git log --oneline -8 origin/exo 2>&1
echo "--- is 86ba3f9 ancestor of origin/exo? ---"; if git cat-file -e 86ba3f945722af3d53f0864b5f2d038c31d00c4e 2>/dev/null; then git merge-base --is-ancestor 86ba3f945722af3d53f0864b5f2d038c31d00c4e origin/exo && echo "ancestor_YES" || echo "ancestor_NO"; git log -1 --format='%H %ci %s' 86ba3f945722af3d53f0864b5f2d038c31d00c4e 2>&1; else echo "merge_commit_object_ABSENT_locally"; fi
echo "=== 2. BRANCH TIPS ==="
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-harness; do
  if git show-ref --verify --quiet "refs/heads/$b"; then echo "$b $(git rev-parse --short refs/heads/$b) $(git rev-parse refs/heads/$b)";
  elif git show-ref --verify --quiet "refs/remotes/origin/$b"; then echo "$b origin-only $(git rev-parse --short refs/remotes/origin/$b) $(git rev-parse refs/remotes/origin/$b)";
  else echo "$b MISSING"; fi
done
git worktree list 2>&1
echo "=== 3. CONSUMER ~/nf-a2-consumer ==="
if [ -d /home/wbic16/nf-a2-consumer ]; then
  cd /home/wbic16/nf-a2-consumer; echo "HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"; git log -1 --format='%ci %s' HEAD
  echo "--status-short--"; git status --short 2>&1 | head -80; echo "status_done"
  if [ -f builds/demo69/index.html ]; then sha256sum builds/demo69/index.html; stat -c '%s %y %n' builds/demo69/index.html; echo "NF_values:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo69/index.html | sort | uniq -c; echo "NF_total=$(grep -o NF_SHIP_EE builds/demo69/index.html | wc -l)"; else echo "demo69_index_MISSING"; fi
  echo "--newest demo69 files--"; find builds/demo69 -type f -printf '%T@ %TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort -n | tail -8
else echo CONSUMER_MISSING; fi
echo "=== 4. JENKINS nova-fox-e2e read-only ==="
echo "nextBuildNumber_file=$(cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>&1)"
ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -5
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r' || true)
# token may be in sudo-readable file; try without sudo first, note presence only
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no_or_unreadable_as_wbic16)"
BASE="http://100.88.154.1:8080"
if [ -n "${TOKEN:-}" ]; then
  echo "--job api--"; curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration],lastCompletedBuild[number,result,timestamp,duration]" 2>&1 | head -c 3000; echo
  echo "--queue api--"; curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name],why]" 2>&1 | head -c 2000; echo
else
  echo "API_SKIPPED_no_token_as_wbic16; fallback build dirs:"
  H=$(ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1); echo "highest=$H"
  for n in $H; do f=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/build.xml; [ -f "$f" ] && { grep -o '<result>[^<]*</result>' "$f" | head -1; grep -o '<duration>[0-9]*</duration>' "$f" | head -1; grep -Eo '[0-9]+ passed|[0-9]+ failed' /var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log 2>/dev/null | tail -4; }; done
fi
echo "=== 5. REBASE-NEEDED + PROBE/DIAL/F-GAME newer than 2026-11-28 00:34 CST (=06:34 UTC) ==="
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-repo --include='*.md' 2>/dev/null | head -20; echo "grep_nf-repo_done"
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-a2-consumer --include='*.md' 2>/dev/null | head -20; echo "grep_consumer_done"
ls -lt --time-style=full-iso /home/wbic16/nf-repo/*.md /home/wbic16/nf-a2-consumer/*.md 2>/dev/null | head -20
echo "-- /tmp newer than threshold matching patterns --"
find /tmp -maxdepth 3 -type f -newermt '2026-11-28 06:34:00 UTC' \( -iname 'probe-portal*' -o -iname 'probe-gesture*' -o -iname 'F-GAME*' -o -iname '*dial*' -o -iname '*verdict*' -o -iname '*finding*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100; echo "find_probe_newer_done"
echo "-- specific probe files (any age) --"
for f in /tmp/probe-portal69.log /tmp/probe-portal68.log /tmp/probe-gesture69.log /tmp/probe-gesture68.log /tmp/probe-gesture69b.log; do [ -f "$f" ] && stat -c '%s %y %n' "$f" || echo "ABSENT $f"; done
echo "-- dial files in /tmp and repos --"
find /tmp /home/wbic16/nf-repo /home/wbic16/nf-a2-consumer -maxdepth 4 -type f -iname '*dial*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | tail -40; echo "dial_find_done"
grep -rIl 'dial' /tmp --include='*.log' --include='*.txt' --include='*.md' --include='*.out' 2>/dev/null | head -20; echo "dial_grep_tmp_done"
echo "-- F-GAME hits --"; grep -rIl 'F-GAME' /tmp /home/wbic16/nf-a2-consumer /home/wbic16/nf-repo 2>/dev/null | head -20; echo "fgame_done"
echo "-- ALL /tmp files newer than threshold (head 60) --"; find /tmp -maxdepth 2 -type f -newermt '2026-11-28 06:34:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "all_newer_count=$(find /tmp -type f -newermt '2026-11-28 06:34:00 UTC' 2>/dev/null | wc -l)"
echo "=== 6. PROCESSES demo69/demo68/test3/cdp/probe ==="
ps -eo pid,etime,lstart,cmd 2>/dev/null | grep -Ei 'demo69|demo68|test3|cdp|probe' | grep -v grep | head -60; echo "ps_done"
cat /proc/loadavg; uptime
echo "=== 7. AWSBOX STAGING via hub ==="
timeout 40 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo NF_total=$(grep -o NF_SHIP_EE ~/fox-phext-launch/site/index.html | wc -l)' 2>&1; echo "awsbox_exit=$?"
echo "=== 8b. TIME/EE end ==="; TZ=America/Chicago date '+CST %Y-%m-%d %H:%M:%S %Z'; NOW2=$(date +%s); echo "now_unix=$NOW2 EE=$(( (NOW2 - 1795327200) / 420 + 1 ))"; cat /proc/loadavg
echo "=== DONE ==="
