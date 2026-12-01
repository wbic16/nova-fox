#!/bin/bash
# Read-only verifier EE1273 - Nova Fox. Hub-side via fleet-ssh.sh only.
# No edits/commits/push/stamp/stage, no credential files, no Jenkins API, no fixture/e2e re-runs.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
CUT='2026-11-28 10:19:10 UTC'
CUT_UNIX=$(date -u -d "$CUT" +%s 2>/dev/null)
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 04:19:10 CST cutoff_unix=$CUT_UNIX"

echo "=== 1 EXO / NF-REPO / CONSUMER HEADS ==="
cd ~/nf-repo 2>&1 || echo "ERROR_NO_NF_REPO"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
echo "expected_exo=86ba3f945722af3d53f0864b5f2d038c31d00c4e"
echo "nf_repo_HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_local=$(git rev-parse origin/exo 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "status_porcelain_nf_repo:"; git status --porcelain 2>&1 | head -60; echo "status_end_nf_repo"
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-consumer branch --show-current 2>&1)"
echo "consumer_status:"; git -C ~/nf-a2-consumer status --porcelain 2>&1 | head -60; echo "consumer_status_end"

echo "=== 2 A2 BRANCH TIPS vs EE1272 FINAL ==="
echo "expected: a2-move=c380bf8 a2-load=8d0dd54 a2-portal=f156e2a a2-grav=124b109 a2-monster=c166396 a2-carve=6cc00f3 a2-skysso=22ec57f a2-dial=65f7dcb a2-polish=2b0b2d8 a2-narr=a54c94d a2-harness=c1c1749"
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do
  echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"
  git log -1 --format='commit_time %ci %H %s' "$b" 2>&1 | head -c 400; echo
done
echo "--- commits since cutoff on any branch ---"
git log --all --since='2026-11-28 10:19:10 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_done empty_above=zero"
echo "--- range since EE1272 tip per branch ---"
for pair in "a2-move c380bf8" "a2-load 8d0dd54" "a2-portal f156e2a" "a2-grav 124b109" "a2-monster c166396" "a2-carve 6cc00f3" "a2-skysso 22ec57f" "a2-dial 65f7dcb" "a2-polish 2b0b2d8" "a2-narr a54c94d" "a2-harness c1c1749"; do
  set -- $pair; echo "RANGE $1 since $2:"; git log --format='%H %ci %s' $2..$1 2>&1 | head -20; echo "range_done_$1 empty=unchanged"
done
echo "worktree_list:"; git worktree list 2>&1

echo "=== 3 REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -40; echo "REBASE_WORKTREES_DONE no_lines_above=zero"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -40; echo "REBASE_HOME_MD_DONE no_lines_above=zero"

echo "=== 4 JENKINS nova-fox-e2e ON-DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  for n in 40 41 42; do
    if [ -d "$JDIR/builds/$n" ]; then echo "BUILD${n}_EXISTS"
      grep -oE '<(building|result|duration|timestamp)>[^<]*</[^>]+>' "$JDIR/builds/$n/build.xml" 2>&1 | head -10
      stat -c '%s %y %n' "$JDIR/builds/$n/build.xml" 2>&1
    else echo "BUILD${n}_ABSENT"; fi
  done
else echo "ERROR_JENKINS_JOB_DIR_NOT_FOUND $JDIR"; ls -ld /var/lib/jenkins/jobs/ 2>&1 | head -20; fi
echo "--- tmp e2e logs 40/41/42 ---"
for n in 40 41 42; do
  if [ -d /tmp/nf-e2e-$n ]; then echo "tmp_nf_e2e_$n EXISTS"; ls -la --time-style=full-iso /tmp/nf-e2e-$n/ 2>&1 | head -30
    if [ -f /tmp/nf-e2e-$n/e2e.log ]; then
      echo "e2e_stat_$n:"; stat -c '%s %y %n' /tmp/nf-e2e-$n/e2e.log
      echo "e2e_tally_$n:"; grep -inE 'passed|failed' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -20
      echo "e2e_FAIL_lines_$n:"; grep -E 'FAIL' /tmp/nf-e2e-$n/e2e.log 2>&1 | head -120; echo "e2e_FAIL_end_$n"
      echo "e2e_all_check_summary_$n:"; grep -inE 'FAIL|PASS' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -120; echo "summary_end_$n"
    else echo "e2e_log_${n}_ABSENT"; fi
  else echo "tmp_nf_e2e_$n ABSENT"; fi
done
echo "--- newest e2e growth check ---"
GROWN=""
for gn in 42 41 40; do if [ -f /tmp/nf-e2e-$gn/e2e.log ]; then GROWN=$gn; break; fi; done
if [ -n "$GROWN" ]; then
  echo "newest_e2e_log=/tmp/nf-e2e-$GROWN/e2e.log"
  stat -c 'growth1 %s %y %n' /tmp/nf-e2e-$GROWN/e2e.log; sleep 5; stat -c 'growth2 %s %y %n' /tmp/nf-e2e-$GROWN/e2e.log; echo "growth_done compare sizes/mtimes above"
  if [ -f "$JDIR/builds/$GROWN/log" ]; then echo "jenkins${GROWN}_log_stat:"; stat -c '%s %y %n' "$JDIR/builds/$GROWN/log"; grep -inE 'passed|failed' "$JDIR/builds/$GROWN/log" 2>&1 | tail -15; echo "jenkins_growth_FAIL:"; grep -E 'FAIL' "$JDIR/builds/$GROWN/log" 2>&1 | head -120; echo "jenkins_growth_FAIL_end"; fi
else echo "no_e2e_log_for_growth_check"; fi

echo "=== 5 F-GAME FIXTURES F1-F6 ==="
echo "--- live fv processes ---"; ps aux 2>&1 | grep -E 'fv-' | grep -v grep | head -40; echo "ps_fv_done empty_above=no_live_fv"
ps aux 2>&1 | grep -E 'fv-run|fv-f[0-9]|fv-recon' | grep -v grep | head -40; echo "ps_fv2_done"
echo "--- fv files newer than cutoff ---"
timeout 30 find ~ /tmp -maxdepth 3 -type f -newermt "$CUT" \( -iname '*fv*' -o -iname '*fixture*' -o -iname '*F-GAME*' -o -iname '*verdict*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "fv_newer_done empty_above=zero"
echo "--- persisted verdict grep fv-* ---"
grep -rn -E 'PASS ::|FAIL ::|RESULT|ALL-PASS|FAILURES=' ~/fv-* 2>/dev/null | head -80; echo "fv_verdict_done empty=zero_persisted"
echo "--- verdict-named / F-GAME-named files ---"
timeout 30 find ~ /tmp -maxdepth 4 \( -iname '*verdict*' -o -iname '*F-GAME*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "verdict_names_done empty=zero"
grep -rn 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' 2>/dev/null | head -40; echo "fgame_tmp_done"
grep -rn 'F-GAME' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -40; echo "fgame_repo_done"

echo "=== 6 GROK PACKET 4 ==="
grep -rln "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -20; echo "packet4_grep_done empty=zero"
grep -rn "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -20; echo "packet4_lines_done"
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do
  echo "DIR $d:"; ls -ld "$d" 2>&1
  if [ -d "$d" ]; then echo "newest_5:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -7
    echo "files_newer_than_cutoff:"; timeout 20 find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done_$d empty_above=zero"
  else echo "ERROR_DIR_MISSING $d"; fi
done

echo "=== 7 CONSUMER DEMO69 ==="
p=~/nf-a2-consumer/builds/demo69/index.html
if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "expected_sha=496b8d53010bac1ce839c0a8cd830a4a42ca64063a9723278922f4dbcbcd8445 expected_size=6024209"; echo "NF_SHIP_EE_tokens:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; grep -o 'NF_SHIP_EE[^< ]*' "$p" 2>&1 | sort | uniq -c | head -20; else echo "ERROR_MISSING $p"; fi

echo "=== 8 AWSBOX VIA HUB ROUTE ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -20
echo "awsbox_done prior sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token_EE1207"

echo "=== 9 SNAPSHOT END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2"
echo "load_end:"; cat /proc/loadavg; uptime
echo "=== DONE ==="
