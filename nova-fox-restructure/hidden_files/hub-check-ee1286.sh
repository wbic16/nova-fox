#!/bin/bash
# Read-only verifier EE1286 - Nova Fox dev loop. Runs ON aletheia-core.
# No edits/commits/push/merge/stamp/stage, no credential files, no Jenkins API/trigger.
# Only git fetch origin exo (allowed).
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
BASE=d53e173396cc6e6ceeef0067864e542b9bd6d612
CUT='2026-11-28 11:49:00 UTC'
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"
echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"
echo "EE_NOW_START=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 05:49:00 CST base=$BASE"
echo "expected_ee1285: origin_exo=$BASE nf_gfix=26f2b1f demo71_sha=0cdd0e421db4a3e83d283f8685016f884c7119657c987078df5080904b97ce79 awsbox_sha=4f1fe9875d354689dc950a553f6cda6050ec1700624bb27d99996baea44dcafc awsbox_ee=1273 nextBuild=42 build41_running"

echo "=== 2 ORIGIN/EXO AFTER FETCH + NF-REPO + NF-GFIX ==="
cd ~/nf-repo 2>&1 || echo "ERROR_NO_NF_REPO"
echo "git_fetch:"; git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_full=$(git rev-parse origin/exo 2>&1)"
echo "nf_repo_HEAD=$(git rev-parse HEAD 2>&1) branch=$(git branch --show-current 2>&1)"
echo "commits_since_base_on_origin_exo:"
git log --format='%H %ci %s' $BASE..origin/exo 2>&1 | head -20; echo "since_base_done empty_above=zero"
echo "commits_since_cutoff_any_ref:"
git log --all --since='2026-11-28 11:49:00 UTC' --format='%H %ci %d %s' 2>&1 | head -60; echo "since_cutoff_done empty_above=zero"
echo "nf_repo_status:"; git -C ~/nf-repo status --porcelain 2>&1 | head -40; echo "nf_repo_status_end empty_above=clean"
echo "--- NF-GFIX ---"
echo "nf_gfix_HEAD=$(git -C ~/nf-gfix rev-parse HEAD 2>&1) branch=$(git -C ~/nf-gfix branch --show-current 2>&1)"
echo "nf_gfix_status:"; git -C ~/nf-gfix status --porcelain 2>&1 | head -60; echo "nf_gfix_status_end empty_above=clean"
git -C ~/nf-gfix log --format='%H %ci %s' $BASE..HEAD 2>&1 | head -20; echo "gfix_ahead_done"
echo "worktree_list:"; git -C ~/nf-repo worktree list 2>&1

echo "=== 2b ALL BRANCH TIPS g*/a2-* ==="
git for-each-ref --format='%(refname) %(objectname)' refs/heads/ 2>&1 | grep -E 'g7-|g8-|g9-|g10|g13-|g14-|gfix|a2-' | sort
echo "branch_tips_done"
for w in ~/nf-g7 ~/nf-g8 ~/nf-g9 ~/nf-g10 ~/nf-g10b ~/nf-g13 ~/nf-g14 ~/nf-a2-carve ~/nf-a2-consumer ~/nf-a2-dial ~/nf-a2-grav ~/nf-a2-harness ~/nf-a2-load ~/nf-a2-monster ~/nf-a2-move ~/nf-a2-narr ~/nf-a2-polish ~/nf-a2-portal ~/nf-a2-skysso; do
  if [ -d "$w" ]; then echo "WT $w HEAD=$(git -C "$w" rev-parse HEAD 2>&1) branch=$(git -C "$w" branch --show-current 2>&1) status_lines=$(git -C "$w" status --porcelain 2>&1 | wc -l)"; git -C "$w" status --porcelain 2>&1 | head -20; else echo "WT $w ABSENT"; fi
done
echo "wt_tips_done"

echo "=== 3 REBASE-NEEDED EXPLICIT COUNTS ==="
total=0
echo "count_nf_repo=$(grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | wc -l)"
for w in ~/nf-g* ~/nf-a2-*; do if [ -d "$w" ]; then c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "REBASE $w count=$c"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -10; total=$((total+c)); fi; done
echo "REBASE_TOTAL_NF_G_AND_A2=$total"
echo "REBASE_HOME_MD_TOTAL=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20; echo "rebase_done"

echo "=== 4 JENKINS ON-DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list_tail:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -8
  for n in 40 41 42; do
    if [ -d "$JDIR/builds/$n" ]; then
      echo "BUILD${n}_EXISTS"
      grep -oE '<(building|result|duration|timestamp)>[^<]*</[^>]+>' "$JDIR/builds/$n/build.xml" 2>&1 | head -10
      stat -c '%s %y %n' "$JDIR/builds/$n/build.xml" "$JDIR/builds/$n/log" 2>&1
      echo "--- BUILD${n} log summary lines ---"
      grep -aE 'E2E-BEGIN|E2E-SUMMARY|passed|failed' "$JDIR/builds/$n/log" 2>&1 | head -20
      echo "--- BUILD${n} FAIL lines verbatim ---"
      grep -a 'FAIL' "$JDIR/builds/$n/log" 2>&1 | head -40; echo "build${n}_fail_grep_done"
      echo "--- BUILD${n} log tail -15 ---"
      tail -15 "$JDIR/builds/$n/log" 2>&1
    else echo "BUILD${n}_ABSENT"; fi
  done
  echo "tmp_e2e_dirs:"; ls -d /tmp/nf-e2e-40 /tmp/nf-e2e-41 /tmp/nf-e2e-42 2>&1
  for t in /tmp/nf-e2e-41; do if [ -f "$t/e2e.log" ]; then echo "--- $t/e2e.log summary ---"; grep -aE 'E2E-SUMMARY|passed|failed' "$t/e2e.log" | head -10; grep -a 'FAIL' "$t/e2e.log" | head -40; stat -c '%s %y %n' "$t/e2e.log"; fi; done
else echo "ERROR_JENKINS_JOB_DIR_NOT_FOUND $JDIR"; fi
echo "jenkins_live_procs:"; ps aux 2>&1 | grep -E 'nf-e2e|cdp_test3|harness\.mjs' | grep -v grep | head -20; echo "jenkins_procs_done empty_above=none_running"

echo "=== 5 DEMO71 IN NF-GFIX + DEMO69 IDENTITY ==="
D71=~/nf-gfix/builds/demo71/index.html
if [ -f "$D71" ]; then sha256sum "$D71"; stat -c '%s %y %n' "$D71"; echo "demo71_nf_ship:"; grep -o 'NF_SHIP_EE:[0-9]*' "$D71" | sort | uniq -c; else echo "DEMO71_INDEX_ABSENT"; fi
echo "demo69_expected_sha=0aaf7829da13fe4d5b33bbd06e3f073ab5f7fe92a2b96080bcd78e0bb7cdf6a4 (from ee1285 script section 11)"
for w in ~/nf-gfix ~/nf-repo; do if [ -f "$w/builds/demo69/index.html" ]; then echo "DEMO69 $w $(sha256sum "$w/builds/demo69/index.html" 2>&1)"; stat -c '%s %y' "$w/builds/demo69/index.html"; fi; done

echo "=== 6 FIXTURE VERIFICATION EVIDENCE NEWER THAN CUTOFF ==="
echo "files_newer_in_nf:"
timeout 40 find ~/nf-* -maxdepth 4 -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "nf_newer_done empty_above=zero"
echo "fixture_named_files_newer:"
timeout 40 find ~/nf-* ~ -maxdepth 3 -type f -newermt "$CUT" \( -iname '*fixture*' -o -iname '*fv-*' -o -iname '*verif*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "fixture_newer_done empty_above=zero"
echo "verdict_grep_F_GROK_F_GAME:"
grep -rn 'F-GROK-7\|F-GROK-8\|F-GROK-9\|F-GROK-10\|F-GROK-11\|F-GROK-12\|F-GROK-13\|F-GROK-14\|F-GAME-3\|F-GAME-4\|F-GAME-5' ~/nf-gfix --exclude-dir=.git --include='*.md' --include='*.log' --include='*.txt' 2>/dev/null | grep -iE 'pass|fail|verdict|result' | head -60; echo "verdict_grep_done empty_above=zero"
echo "home_files_newer:"
timeout 20 find ~ -maxdepth 2 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "home_newer_done empty_above=zero"

echo "=== 7 GROK PACKET 4 ==="
for d in /chat/grok/inbox /chat/grok/outbox /chat/penelope/inbox; do
  echo "--- MAILDIR $d ---"
  if [ -d "$d" ]; then
    ls -lt "$d" 2>&1 | head -8
    echo "packet4_grep_count=$(grep -rl 'Packet 4' "$d" 2>/dev/null | wc -l)"
    grep -rn 'Packet 4' "$d" 2>/dev/null | head -20; echo "packet4_grep_done empty_above=zero"
    echo "files_newer_than_cutoff:"
    timeout 20 find "$d" -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -30; echo "mail_newer_done empty_above=zero"
  else echo "MAILDIR_ABSENT $d"; fi
done

echo "=== 8 AWSBOX STAGING VIA HUB ROUTE ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | grep -v cargo | head -10
echo "awsbox_done"

echo "=== 9 SNAPSHOT END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "load_end:"; cat /proc/loadavg; uptime
echo "=== DONE ==="
