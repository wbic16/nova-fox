#!/bin/bash
# READ-ONLY verifier EE 1244. No edits/commits/pushes/triggers/restarts/staging writes.
set -u
echo "=== TIME / EE / LOAD (start) ==="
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
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-harness a2-dial a2-harness2; do
echo "--- all a2-* refs ---"; git for-each-ref --format="%(refname) %(objectname)" "refs/heads/a2-*" "refs/remotes/origin/a2-*" 2>&1 | head -40
  if git show-ref --verify --quiet "refs/heads/$b"; then echo "$b $(git rev-parse --short refs/heads/$b) $(git rev-parse refs/heads/$b)";
  elif git show-ref --verify --quiet "refs/remotes/origin/$b"; then echo "$b origin-only $(git rev-parse --short refs/remotes/origin/$b) $(git rev-parse refs/remotes/origin/$b)";
  else echo "$b MISSING"; fi
done
echo "--- worktree list ---"; git worktree list 2>&1
echo "=== 3. CONSUMER ~/nf-a2-consumer ==="
if [ -d /home/wbic16/nf-a2-consumer ]; then
  cd /home/wbic16/nf-a2-consumer; echo "HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"; git log -1 --format='%ci %s' HEAD
  echo "--status-short--"; git status --short 2>&1 | head -80; echo "status_done"
  if [ -f builds/demo69/index.html ]; then sha256sum builds/demo69/index.html; stat -c '%s %y %n' builds/demo69/index.html; echo "NF_values:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo69/index.html | sort | uniq -c; echo "NF_total=$(grep -o NF_SHIP_EE builds/demo69/index.html | wc -l)"; else echo "demo69_index_MISSING"; fi
  echo "--newest demo69 files--"; find builds/demo69 -type f -printf '%T@ %TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort -n | tail -8
else echo CONSUMER_MISSING; fi
echo "=== 4. DIAL WORKTREE ~/nf-a2-dial ==="
if [ -d /home/wbic16/nf-a2-dial ]; then
  cd /home/wbic16/nf-a2-dial; echo "HEAD=$(git rev-parse HEAD 2>&1) branch=$(git branch --show-current 2>&1)"; git log -1 --format='%ci %s' HEAD 2>&1
  echo "--status-short--"; git status --short 2>&1 | head -100; echo "status_done"
  echo "--log -3--"; git log --oneline -3 2>&1
  echo "--demo trees in dial worktree--"; ls -d builds/demo* 2>/dev/null | tail -20; find . -maxdepth 3 -type d -name 'demo*' 2>/dev/null | head -20
  echo "--files changed vs merge-base with origin/exo (name-status, head 80)--"
  BASE=$(git merge-base HEAD origin/exo 2>/dev/null || git merge-base HEAD exo 2>/dev/null || echo "")
  echo "dial_base=$BASE"
  if [ -n "$BASE" ]; then git diff --name-status "$BASE" HEAD 2>&1 | head -80; echo "--diff stat--"; git diff --stat "$BASE" HEAD 2>&1 | tail -20; echo "--working tree diff names--"; git diff --name-status 2>&1 | head -40; git diff --stat 2>&1 | tail -10; fi
else echo DIAL_WORKTREE_MISSING; fi
echo "-- /tmp/dial-audit listing --"; ls -lt --time-style=full-iso /tmp/dial-audit/ 2>&1 | head -40
echo "-- /tmp/a2dial-* files --"; ls -lt --time-style=full-iso /tmp/a2dial-* 2>&1 | head -20; for f in /tmp/a2dial-*; do [ -f "$f" ] && { echo "--- $f stat ---"; stat -c '%s %y %n' "$f"; }; done
echo "-- A2-DIAL producer report / build log tails (last 60 lines each) --"
for f in /tmp/dial-audit/*GDIAL-PRODUCER-REPORT.md /tmp/dial-audit/*PRODUCER* /tmp/a2dial-build.log /tmp/a2dial-*.log /tmp/*dial*report* /tmp/*DIAL* /home/wbic16/nf-a2-dial/builds/demo*/GDIAL-PRODUCER-REPORT.md; do
  [ -f "$f" ] || continue; echo "===== TAIL60 $f ====="; tail -60 "$f" 2>&1; echo "===== END $f ====="
done
echo "dial_report_tail_done"
# also any report found via find, dedup by listing names first
find /tmp -maxdepth 2 -type f \( -iname '*dial*report*' -o -iname '*dial*.log' \) -printf '%p\n' 2>/dev/null | head -20
echo "=== 5. JENKINS nova-fox-e2e read-only ==="
echo "nextBuildNumber_file=$(cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>&1)"
ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -5
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r' || true)
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no_or_unreadable_as_wbic16)"
BASE="http://100.88.154.1:8080"
if [ -n "${TOKEN:-}" ]; then
  echo "--job api--"; curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration],lastCompletedBuild[number,result,timestamp,duration]" 2>&1 | head -c 3000; echo
else
  echo "API_SKIPPED_no_token_as_wbic16; fallback build dirs:"
  H=$(ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1); echo "highest=$H"
  for n in $(ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -3); do echo "--build $n--"; f=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/build.xml; [ -f "$f" ] && { grep -o '<result>[^<]*</result>' "$f" | head -1; grep -o '<duration>[0-9]*</duration>' "$f" | head -1; grep -o '<timestamp>[0-9]*</timestamp>' "$f" | head -1; }; [ -f "/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log" ] && grep -Eo '[0-9]+ passed|[0-9]+ failed' "/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log" 2>/dev/null | tail -4; done
fi
echo "=== 6. REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-repo --include='*.md' 2>/dev/null | head -20; echo "grep_nf-repo_done"
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-a2-consumer --include='*.md' 2>/dev/null | head -20; echo "grep_consumer_done"
echo "=== 7. PROBE FILES ==="
for f in /tmp/probe-portal69.log /tmp/probe-portal68.log /tmp/probe-gesture69.log /tmp/probe-gesture68.log /tmp/probe-gesture69b.log /tmp/probe-veer69.log /tmp/probe-veer68.log; do
  echo "===== PROBE $f ====="
  if [ -f "$f" ]; then stat -c '%s %y %n' "$f"; echo "--pass/fail lines (tail grep)--"; grep -E 'passed|failed' "$f" 2>/dev/null | tail -10; echo "--tail 25--"; tail -25 "$f" 2>&1; else echo "ABSENT $f"; fi
done
echo "-- /tmp newer than 2026-11-28 06:43 UTC matching probe*/dial*/verdict*/finding*/F-GAME* --"
find /tmp -maxdepth 3 -type f -newermt '2026-11-28 06:43:00 UTC' \( -iname 'probe*' -o -iname 'dial*' -o -iname '*verdict*' -o -iname '*finding*' -o -iname 'F-GAME*' -o -iname '*a2dial*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100; echo "find_newer_done"
echo "-- F-GAME hits (filenames only) --"; grep -rIl 'F-GAME' /tmp /home/wbic16/nf-a2-consumer /home/wbic16/nf-repo 2>/dev/null | head -30; echo "fgame_done"
echo "=== 7b. VEER + HARNESS FOLLOW-UP ==="
for f in /tmp/probe-veer69.log /tmp/probe-veer69.mjs; do echo "===== $f ====="; if [ -f "$f" ]; then stat -c '%s %y %n' "$f"; tail -80 "$f" 2>&1; else echo "ABSENT $f"; fi; done
echo "-- worktrees list again + harness worktree --"
ls -d /home/wbic16/nf-a2-* 2>/dev/null
for d in /home/wbic16/nf-a2-harness /home/wbic16/nf-a2-harness2; do if [ -d "$d" ]; then echo "-- $d --"; cd "$d"; echo "HEAD=$(git rev-parse HEAD 2>&1) branch=$(git branch --show-current 2>&1)"; git log --oneline -3 2>&1; git status --short 2>&1 | head -40; fi; done
echo "-- /tmp files newer than 2026-11-28 06:50 UTC --"
find /tmp -maxdepth 2 -type f -newermt '2026-11-28 06:50:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "find_tmp_newer_done"
echo "=== 8. PROCESSES demo69|demo68|demo70|test3|cdp|probe|dial ==="
ps -eo pid,etime,lstart,cmd 2>/dev/null | grep -Ei 'demo69|demo68|demo70|test3|cdp|probe|dial' | grep -v grep | head -80; echo "ps_done"
cat /proc/loadavg; uptime
echo "=== 9. AWSBOX STAGING via hub ==="
timeout 40 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo NF_total=$(grep -o NF_SHIP_EE ~/fox-phext-launch/site/index.html | wc -l); if [ -f ~/fox-phext-launch/site/nova-fox-full.html ]; then sha256sum ~/fox-phext-launch/site/nova-fox-full.html; stat -c "%s %y %n" ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | sort | uniq -c; else echo nova-fox-full.html_ABSENT; fi' 2>&1; echo "awsbox_exit=$?"
echo "=== TIME/EE end ==="; TZ=America/Chicago date '+CST %Y-%m-%d %H:%M:%S %Z'; NOW2=$(date +%s); echo "now_unix=$NOW2 EE=$(( (NOW2 - 1795327200) / 420 + 1 ))"; cat /proc/loadavg
echo "=== DONE ==="
