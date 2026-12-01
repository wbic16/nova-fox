#!/bin/bash
# Read-only verifier EE1275 - Nova Fox. Runs ON aletheia-core.
# No edits/commits/push/stamp/stage, no credential files, no Jenkins trigger.
# Only write-free ops except: git fetch origin exo (explicitly allowed, read-only).
set +e
CUT='2026-11-28 10:32:00 UTC'
CUT_UNIX=$(date -u -d "$CUT" +%s 2>/dev/null)
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"
echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"
echo "EE_NOW_START=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 04:32:00 CST cutoff_unix=$CUT_UNIX"

echo "=== 8a LIVE PROCESSES START ==="
ps aux 2>&1 | grep -E 'nf|fv-|demo69|demo70|build3|consumer|jenkins|node|python' | grep -v grep | head -100; echo "ps_start_done empty_above=none_matching"
echo "--- full ps head ---"
ps aux 2>&1 | head -20

echo "=== 2 ORIGIN/EXO AFTER FETCH ==="
cd ~/nf-repo 2>&1 || echo "ERROR_NO_NF_REPO"
echo "git_fetch:"; git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_full=$(git rev-parse origin/exo 2>&1)"
echo "nf_repo_HEAD=$(git rev-parse HEAD 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "--- commits since d53e173396cc6e6ceeef0067864e542b9bd6d612 on origin/exo ---"
git log --format='%H %ci %s' d53e173396cc6e6ceeef0067864e542b9bd6d612..origin/exo 2>&1 | head -100; echo "since_d53_origin_done empty_above=zero"
echo "--- commits since d53e173 on HEAD ---"
git log --format='%H %ci %s' d53e173396cc6e6ceeef0067864e542b9bd6d612..HEAD 2>&1 | head -100; echo "since_d53_HEAD_done empty_above=zero"
echo "--- recent origin/exo log -8 ---"
git log origin/exo -8 --format='%H %ci %s' 2>&1 | head -20
echo "--- recent HEAD log -8 ---"
git log HEAD -8 --format='%H %ci %s' 2>&1 | head -20
echo "--- nf-repo status ---"
git -C ~/nf-repo status 2>&1 | head -40
echo "nf_repo_status_porcelain:"; git -C ~/nf-repo status --porcelain 2>&1 | head -100; echo "nf_repo_status_end empty_above=clean"

echo "=== 3 A2 BRANCH TIPS vs EE1274 ==="
echo "expected_ee1274: a2-move=c380bf8 a2-load=8d0dd54 a2-portal=f156e2a a2-grav=124b109 a2-monster=c166396 a2-carve=6cc00f3 a2-skysso=22ec57f a2-dial=65f7dcb a2-polish=2b0b2d8 a2-narr=a54c94d a2-harness=c1c1749 a2-consumer=d53e173"
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness a2-consumer; do
  echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"
  git log -1 --format='commit_time %ci %H %s' "$b" 2>&1 | head -c 600; echo
done
echo "--- all local branches ---"
git branch -a 2>&1 | head -100
echo "--- commits since cutoff 2026-11-28 04:32 CST (10:32 UTC) on any ref ---"
git log --all --since='2026-11-28 10:32:00 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_done empty_above=zero"
echo "--- per-branch range since EE1274 tip ---"
for pair in "a2-move c380bf8" "a2-load 8d0dd54" "a2-portal f156e2a" "a2-grav 124b109" "a2-monster c166396" "a2-carve 6cc00f3" "a2-skysso 22ec57f" "a2-dial 65f7dcb" "a2-polish 2b0b2d8" "a2-narr a54c94d" "a2-harness c1c1749" "a2-consumer d53e173"; do
  set -- $pair; echo "RANGE $1 since $2:"; git log --format='%H %ci %s' $2..$1 2>&1 | head -20; echo "range_done_$1 empty=unchanged"
done
echo "--- all refs for-each-ref ---"
git for-each-ref --format='%(refname) %(objectname) %(committerdate:iso8601)' 2>&1 | head -60

echo "=== 4 CONSUMER WORKTREE ==="
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-consumer branch --show-current 2>&1)"
echo "consumer_status:"; git -C ~/nf-a2-consumer status 2>&1 | head -40
echo "consumer_status_porcelain:"; git -C ~/nf-a2-consumer status --porcelain 2>&1 | head -100; echo "consumer_status_end empty_above=clean"
echo "worktree_list:"; git -C ~/nf-repo worktree list 2>&1; echo "worktree_count=$(git -C ~/nf-repo worktree list 2>&1 | wc -l)"
p=~/nf-a2-consumer/builds/demo69/index.html
echo "CHECK demo69 $p"
if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "NF_SHIP_EE_tokens_demo69:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; else echo "ABSENT $p"; fi
echo "--- consumer builds dir listing ---"
ls -lt ~/nf-a2-consumer/builds/ 2>&1 | head -30
ls -ld ~/nf-a2-consumer/builds/demo69 ~/nf-a2-consumer/builds/demo70 2>&1

echo "=== 5 JENKINS ON-DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -30
  for n in 40 41 42 43; do
    if [ -d "$JDIR/builds/$n" ]; then echo "BUILD${n}_EXISTS"
      grep -oE '<(building|result|duration|timestamp)>[^<]*</[^>]+>' "$JDIR/builds/$n/build.xml" 2>&1 | head -10
      stat -c '%s %y %n' "$JDIR/builds/$n/build.xml" 2>&1
      ls -la "$JDIR/builds/$n" 2>&1 | head -20
    else echo "BUILD${n}_ABSENT"; fi
  done
  echo "--- build40 detail ---"
  if [ -d "$JDIR/builds/40" ]; then
    grep -aE 'result|building' "$JDIR/builds/40/build.xml" 2>&1 | head -10
    if [ -f "$JDIR/builds/40/log" ]; then echo "build40_log_tail:"; tail -30 "$JDIR/builds/40/log" 2>&1 | head -40; fi
    if [ -f /tmp/nf-e2e-40/e2e.log ]; then echo "e2e_tally_40:"; grep -inE 'passed|failed|total' /tmp/nf-e2e-40/e2e.log 2>&1 | tail -10; stat -c '%s %y %n' /tmp/nf-e2e-40/e2e.log; else echo "NO_TMP_E2E40_LOG"; ls -la /tmp/nf-e2e-40/ 2>&1 | head -10; fi
  fi
else echo "ERROR_JENKINS_JOB_DIR_NOT_FOUND $JDIR"; ls -ld /var/lib/jenkins/jobs/ 2>&1 | head -20; fi

echo "=== 7 REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -60; echo "REBASE_NF_REPO_DONE no_lines_above=zero"
for w in ~/nf-a2-*; do echo "WORKTREE $w"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -30; echo "done_$w no_lines_above_worktree=zero"; done
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -60; echo "REBASE_HOME_MD_DONE no_lines_above=zero"
echo "--- also check DEV-LOOP style files on hub if present ---"
ls ~/DEV-LOOP-LOG.md ~/nf-repo/*.md 2>&1 | head -20

echo "=== 6 GROK PACKET 4 / MAIL ==="
grep -rln "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -30; echo "packet4_files_done empty_above=zero"
grep -rn "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -30; echo "packet4_lines_done empty_above=zero"
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do
  echo "DIR $d:"
  ls -ld "$d" 2>&1
  if [ -d "$d" ]; then
    echo "newest_5:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -7
    echo "newest_file_stat:"; ls -t "$d" 2>/dev/null | head -1 | while read f; do stat -c '%y %s %n' "$d/$f" 2>&1; done
    echo "files_newer_than_cutoff:"; timeout 20 find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done empty_above=zero"
    echo "total_files=$(ls -1 "$d" 2>/dev/null | wc -l)"
  else echo "ERROR_DIR_MISSING $d"; fi
done

echo "=== 9 AWSBOX STAGING VIA HUB ROUTE (read-only, same method as EE1274) ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -20
echo "awsbox_done"

echo "=== 8b LIVE PROCESSES END ==="
ps aux 2>&1 | grep -E 'nf|fv-|demo69|demo70|build3|consumer' | grep -v grep | head -80; echo "ps_end_done empty_above=none_matching"

echo "=== 1b SNAPSHOT END / EE ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "load_end:"; cat /proc/loadavg; uptime
echo "=== DONE ==="
