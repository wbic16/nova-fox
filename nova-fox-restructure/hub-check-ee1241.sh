#!/bin/bash
# READ-ONLY verifier EE 1241 - re-check of Attempt 2 coordinator production.
# No edits, commits, pushes, builds, Jenkins triggers/restarts, staging.
set -u
echo "=== HOST/TIME/LOAD ==="; hostname; date -Is; date; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; uptime; echo "loadavg=$(cat /proc/loadavg)"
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
  if [ "$(git rev-parse HEAD)" = "cbbafe1da39f69b574e3899eebe30db800db13a3" ] && [ "$(git rev-parse origin/exo 2>/dev/null)" = "cbbafe1da39f69b574e3899eebe30db800db13a3" ]; then echo "exo_advanced_past_cbbafe1=NO"; else echo "exo_advanced_past_cbbafe1=YES_or_DIFFERS head=$(git rev-parse HEAD) origin=$(git rev-parse origin/exo 2>/dev/null)"; fi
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
  echo "expected: a2-move c380bf8 a2-load 3df3b76 a2-portal f156e2a a2-grav 46869e4 a2-monster c166396 a2-carve 6cc00f3 a2-skysso a95382b a2-harness 542d221 (prefixes)"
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
  echo "-- demo69 last activity (newest file) --"; find builds/demo69 -type f -printf '%T@ %TY-%Tm-%Td %TH:%TM:%TS %p\n' 2>/dev/null | sort -n | tail -5
else echo "NF_A2_CONSUMER_MISSING"; fi
echo "=== 4. ACTIVE PROCESSES (test3/cdp/build) ==="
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
if [ "${HIGHEST:-0}" -gt 35 ] 2>/dev/null; then echo "build_beyond_35=YES highest=$HIGHEST"; else echo "build_beyond_35=NO highest=${HIGHEST:-none}"; fi
echo "--- failure NAMES from highest and #35 logs ---"
for n in $HIGHEST 35; do
  L=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log
  if [ -f "$L" ]; then
    echo "## build $n log: size=$(stat -c %s "$L") lines=$(wc -l < "$L")"
    echo "-- FAIL/failure lines (unique, head 80) --"
    grep -Ei 'FAIL|FAILED|✗|✘|\[x\]|not ok' "$L" 2>/dev/null | head -80; echo "fail_grep_done_$n"
    echo "-- passed/failed summary lines --"
    grep -Ei '[0-9]+ passed|[0-9]+ failed|checks|results' "$L" 2>/dev/null | tail -20; echo "summary_done_$n"
  else echo "build $n log MISSING/INACCESSIBLE: $L"; ls -l "$L" 2>&1; fi
done
echo "--- queue via API (-g, token, read-only) ---"
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
if [ -n "${TOKEN:-}" ]; then
  curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration],lastCompletedBuild[number,result]" 2>&1 | head -c 2500; echo
  curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name],why]" 2>&1 | head -c 1500; echo
else echo "JENKINS_API_SKIPPED_NO_TOKEN"; fi
echo "=== 6. FIXTURE EVIDENCE F-GAME-1..6 newer than 2026-11-28 00:27 CST (=2026-11-28 06:22 UTC) ==="
echo "-- grep F-GAME in reasonable places, with mtimes --"
for d in /tmp /home/wbic16/nf-a2-consumer /home/wbic16/nf-repo; do
  if [ -d "$d" ]; then echo "searching $d"; grep -rIl 'F-GAME' "$d" --include='*.md' --include='*.txt' --include='*.log' --include='*.json' --include='*.out' 2>/dev/null | head -30; fi
done; echo "fixture_grep_done"
echo "-- files newer than threshold mentioning fixture/report in name --"
find /tmp /home/wbic16/nf-a2-consumer /home/wbic16/nf-repo -type f \( -iname '*fixture*' -o -iname '*F-GAME*' -o -iname '*report*' \) -newermt '2026-11-28 06:27:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | head -50; echo "fixture_find_done"
echo "-- any file newer than threshold under reports dirs --"
find /home/wbic16/nf-repo/reports /home/wbic16/nf-a2-consumer/reports /tmp -maxdepth 2 -type f -newermt '2026-11-28 06:27:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | head -50; echo "newer_find_done"
echo "=== 7. REBASE-NEEDED (hub copies) ==="
for f in /home/wbic16/nf-repo/DEV-LOOP-LOG.md /home/wbic16/DEV-LOOP-LOG.md /home/wbic16/nf-a2-consumer/DEV-LOOP-LOG.md; do if [ -f "$f" ]; then echo "found $f"; grep -n 'REBASE-NEEDED' "$f" | head -20; fi; done; echo "hub_log_grep_done"
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-repo --include='*.md' 2>/dev/null | head -20; echo "grep_repo_done (empty above = none in hub repo md files; local log not on hub = not checked hub-side beyond this)"
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-a2-consumer --include='*.md' 2>/dev/null | head -20; echo "grep_consumer_done"
echo "=== 8. AWSBOX STAGING via hub route ==="
timeout 40 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 < /dev/null 'echo STAGING; sha256sum ~/fox-phext-launch/site/index.html 2>&1; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html 2>&1 | sort | uniq -c; echo NF_COUNT=$(grep -o NF_SHIP_EE ~/fox-phext-launch/site/index.html 2>/dev/null | wc -l); sha256sum ~/fox-phext-launch/site/nova-fox-full.html 2>&1; stat -c "%s %y %n" ~/fox-phext-launch/site/nova-fox-full.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html 2>&1 | sort | uniq -c; ls -lt ~/fox-phext-launch/site/ 2>&1 | head -12' 2>&1; echo "awsbox_exit=$?"
echo "=== 4b. INVESTIGATOR / RIFT ACTIVITY since 2026-11-28 00:27 CST (=06:22 UTC) ==="
ps -eo pid,etime,lstart,cmd 2>/dev/null | grep -Ei 'investigat|rift|probe|demo69|demo68' | grep -v grep | head -40; echo "ps_investigator_done"
echo "-- /tmp files newer than 2026-11-28 06:27 UTC with rift/investigat/probe/demo69/demo68 in name --"
find /tmp -type f -newermt '2026-11-28 06:27:00 UTC' \( -iname '*rift*' -o -iname '*investigat*' -o -iname '*probe*' -o -iname '*demo69*' -o -iname '*demo68*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "tmp_rift_find_done"
echo "-- ALL /tmp files newer than 2026-11-28 06:27 UTC (head 80, sorted) --"
find /tmp -type f -newermt '2026-11-28 06:27:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "tmp_all_newer_done count=$(find /tmp -type f -newermt '2026-11-28 06:27:00 UTC' 2>/dev/null | wc -l)"
echo "-- consumer/repo files newer than 2026-11-28 06:27 UTC --"
find /home/wbic16/nf-a2-consumer /home/wbic16/nf-repo -type f -newermt '2026-11-28 06:27:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "worktree_newer_done"
echo "=== 5b. INVESTIGATOR VERDICT DETAIL (probe files in /tmp) ==="
for f in /tmp/probe-gesture69.mjs /tmp/probe-gesture68.mjs /tmp/probe-portal68.mjs /tmp/probe-portal69.mjs /tmp/probe-gesture69.log /tmp/probe-gesture68.log /tmp/probe-portal68.log /tmp/probe-portal69.log /tmp/j35.txt /tmp/j34.txt; do
  if [ -f "$f" ]; then stat -c '%s %y %n' "$f"; else echo "ABSENT $f"; fi
done
echo "-- any verdict/findings/investigator/result files in /tmp (any age, head 40) --"
ls -lt --time-style=full-iso /tmp/*verdict* /tmp/*finding* /tmp/*investigat* /tmp/*result* 2>/dev/null | head -40; echo "verdict_ls_done"
echo "-- probe/investigator files in /tmp newer than 2026-11-28 06:22 UTC (maxdepth 2) --"
find /tmp -maxdepth 2 -type f -newermt '2026-11-28 06:27:00 UTC' \( -iname '*probe*' -o -iname '*investigat*' -o -iname '*rift*' -o -iname '*verdict*' -o -iname '*finding*' -o -iname '*gesture*' -o -iname '*portal*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "probe_newer_done"
echo "-- tail /tmp/probe-gesture69.log (last 60 lines) --"
tail -60 /tmp/probe-gesture69.log 2>&1; echo "tail_gesture69_done"
echo "-- tails of other probe logs (last 40 lines each, if present) --"
for f in /tmp/probe-gesture68.log /tmp/probe-portal68.log /tmp/probe-portal69.log; do if [ -f "$f" ]; then echo "### $f"; tail -40 "$f" 2>&1; fi; done; echo "tail_other_probes_done"
echo "-- keyword grep across probe logs + j35/j34 (pace/defect/TypeError/truncat/verdict/conclusion) --"
grep -hEi 'verdict|conclusion|pace|defect|truncat|TypeError|of null|crossing|crossed|rift' /tmp/probe-gesture69.log /tmp/probe-gesture68.log /tmp/probe-portal68.log /tmp/probe-portal69.log 2>/dev/null | head -80; echo "probe_keyword_grep_done"
echo "-- j35.txt TypeError context --"
grep -n -B2 -A4 'TypeError' /tmp/j35.txt 2>/dev/null | head -60; echo "j35_typeerror_done"
echo "-- j35.txt tail (last 25 lines) --"
tail -25 /tmp/j35.txt 2>&1; echo "j35_tail_done"
echo "=== 9. LOAD ==="; cat /proc/loadavg; uptime
echo "=== DONE ==="
