#!/bin/bash
# Read-only verifier EE1274 - Nova Fox. Hub-side via fleet-ssh.sh only.
# No edits/commits/push/stamp/stage, no credential files, no Jenkins trigger.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
CUT='2026-11-28 10:25:00 UTC'
CUT_UNIX=$(date -u -d "$CUT" +%s 2>/dev/null)
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 04:25:00 CST cutoff_unix=$CUT_UNIX"
echo "--- live processes start ---"
ps aux 2>&1 | grep -E 'nf|fv-|demo69|demo70|build3' | grep -v grep | head -80; echo "ps_start_done empty_above=none"

echo "=== 1 ORIGIN/EXO ==="
cd ~/nf-repo 2>&1 || echo "ERROR_NO_NF_REPO"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
echo "expected_exo_ee1273=86ba3f945722af3d53f0864b5f2d038c31d00c4e"
echo "nf_repo_HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_local=$(git rev-parse origin/exo 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "--- commits since 86ba3f9 (if reachable in local clone) ---"
git log --format='%H %ci %s' 86ba3f945722af3d53f0864b5f2d038c31d00c4e..origin/exo 2>&1 | head -100; echo "since_86ba_done empty=none_or_unreachable"
git log --format='%H %ci %s' 86ba3f945722af3d53f0864b5f2d038c31d00c4e..HEAD 2>&1 | head -100; echo "since_86ba_HEAD_done"
echo "--- commits since cbbafe1 ---"
git log --format='%H %ci %s' cbbafe1..origin/exo 2>&1 | head -100; echo "since_cbb_origin_done empty=none"
git log --format='%H %ci %s' cbbafe1..HEAD 2>&1 | head -100; echo "since_cbb_HEAD_done empty=none"
echo "--- recent origin/exo log ---"
git log origin/exo -5 --format='%H %ci %s' 2>&1 | head -20
echo "--- recent HEAD log ---"
git log HEAD -5 --format='%H %ci %s' 2>&1 | head -20

echo "=== 2 A2 BRANCH TIPS vs EE1273 ==="
echo "expected: move=c380bf8 load=8d0dd54 portal=f156e2a grav=124b109 monster=c166396 carve=6cc00f3 skysso=22ec57f dial=65f7dcb polish=2b0b2d8 narr=a54c94d harness=c1c1749"
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do
  echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"
  git log -1 --format='commit_time %ci %H %s' "$b" 2>&1 | head -c 500; echo
done
echo "--- all branches ---"
git branch -a 2>&1 | head -80
echo "--- commits since cutoff 04:25 CST on any ref ---"
git log --all --since='2026-11-28 10:25:00 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_done empty_above=zero"
echo "--- range since EE1273 tip per branch ---"
for pair in "a2-move c380bf8" "a2-load 8d0dd54" "a2-portal f156e2a" "a2-grav 124b109" "a2-monster c166396" "a2-carve 6cc00f3" "a2-skysso 22ec57f" "a2-dial 65f7dcb" "a2-polish 2b0b2d8" "a2-narr a54c94d" "a2-harness c1c1749"; do
  set -- $pair; echo "RANGE $1 since $2:"; git log --format='%H %ci %s' $2..$1 2>&1 | head -20; echo "range_done_$1 empty=unchanged"
done

echo "=== 3 NF-REPO AND CONSUMER STATE ==="
echo "nf_repo_HEAD=$(git -C ~/nf-repo rev-parse HEAD 2>&1)"
echo "nf_repo_status_short:"; git -C ~/nf-repo status --porcelain 2>&1 | head -100; echo "nf_repo_status_end"
echo "nf_repo_worktree_list:"; git -C ~/nf-repo worktree list 2>&1; echo "nf_repo_worktree_count=$(git -C ~/nf-repo worktree list 2>&1 | wc -l)"
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-consumer branch --show-current 2>&1)"
echo "consumer_status_short:"; git -C ~/nf-a2-consumer status --porcelain 2>&1 | head -100; echo "consumer_status_end"
echo "consumer_worktree_list:"; git -C ~/nf-a2-consumer worktree list 2>&1; echo "consumer_worktree_count=$(git -C ~/nf-a2-consumer worktree list 2>&1 | wc -l)"
echo "--- consumer builds dir ---"
ls -ld ~/nf-a2-consumer/builds/demo69 ~/nf-a2-consumer/builds/demo70 2>&1
ls -lt ~/nf-a2-consumer/builds/ 2>&1 | head -30
for d in demo69 demo70; do
  p=~/nf-a2-consumer/builds/$d/index.html
  echo "CHECK $d $p"
  if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "NF_SHIP_EE_tokens_$d:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; else echo "ABSENT $p"; fi
  if [ -d ~/nf-a2-consumer/builds/$d ]; then echo "dir_stat_$d:"; stat -c '%y %n' ~/nf-a2-consumer/builds/$d; ls -la ~/nf-a2-consumer/builds/$d 2>&1 | head -20; fi
done
echo "expected_demo69_sha_ee1273=496b8d53010bac1ce839c0a8cd830a4a42ca64063a9723278922f4dbcbcd8445 expected_size=6024209 expected_token=NF_SHIP_EE:1207"
echo "--- any new demo tree in nf-repo/consumer ---"
ls -lt ~/nf-repo/builds/ 2>&1 | head -20; ls -lt ~/nf-a2-consumer/builds/ 2>&1 | head -20

echo "=== 4 JENKINS ON-DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  for n in 40 41 42 43; do
    if [ -d "$JDIR/builds/$n" ]; then echo "BUILD${n}_EXISTS"
      grep -oE '<(building|result|duration|timestamp)>[^<]*</[^>]+>' "$JDIR/builds/$n/build.xml" 2>&1 | head -10
      stat -c '%s %y %n' "$JDIR/builds/$n/build.xml" 2>&1
      if [ -f /tmp/nf-e2e-$n/e2e.log ]; then echo "e2e_tally_$n:"; grep -inE 'passed|failed' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -5; stat -c '%s %y %n' /tmp/nf-e2e-$n/e2e.log; fi
    else echo "BUILD${n}_ABSENT"; fi
  done
else echo "ERROR_JENKINS_JOB_DIR_NOT_FOUND $JDIR"; fi

echo "=== 5 REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -40; echo "REBASE_NF_REPO_DONE no_lines_above=zero"
for w in ~/nf-a2-*; do echo "WORKTREE $w"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -20; echo "done_$w"; done
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -40; echo "REBASE_HOME_MD_DONE no_lines_above=zero"

echo "=== 6 GROK MAIL ==="
grep -rln "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -20; echo "packet4_grep_done empty=zero"
grep -rn "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -20; echo "packet4_lines_done"
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do
  echo "DIR $d:"; ls -ld "$d" 2>&1
  if [ -d "$d" ]; then echo "newest_5:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -7
    echo "files_newer_than_cutoff:"; timeout 20 find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done_$d empty_above=zero"
  else echo "ERROR_DIR_MISSING $d"; fi
done

echo "=== 7 AWSBOX STAGING VIA HUB ROUTE ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -20
echo "awsbox_done prior sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e size_token_EE1207"

echo "=== 8 LIVE PROCESSES END ==="
ps aux 2>&1 | grep -E 'nf|fv-|demo69|demo70|build3' | grep -v grep | head -80; echo "ps_end_done empty_above=none"
ps aux 2>&1 | head -5

echo "=== 9 SNAPSHOT END / EE ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "load_end:"; cat /proc/loadavg; uptime
echo "=== DONE ==="
