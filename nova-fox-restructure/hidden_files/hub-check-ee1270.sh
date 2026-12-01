#!/bin/bash
# Read-only verifier EE1270 - Nova Fox. Hub-side via fleet-ssh.sh only.
# No edits/commits/push/stamp/stage, no credential files, no Jenkins API, no fixture/e2e re-runs.
# Local wrapper: if not on aletheia-core, re-executes itself on the hub via fleet-ssh.sh bash -s.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
CUT='2026-11-28 10:02:49 UTC'
CUT_UNIX=1795860169
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 04:02:49 CST cutoff_unix=$CUT_UNIX"

echo "=== 1 EXO / NF-REPO ==="
cd ~/nf-repo 2>&1 || echo "ERROR_NO_NF_REPO"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
echo "expected_exo=86ba3f945722af3d53f0864b5f2d038c31d00c4e"
echo "HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_local=$(git rev-parse origin/exo 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "status_porcelain:"; git status --porcelain 2>&1 | head -60; echo "status_end"

echo "=== 2 A2 BRANCH TIPS vs EE1269 ==="
echo "expected: a2-move=c380bf8 a2-load=3df3b76 a2-portal=f156e2a a2-grav=46869e4 a2-monster=c166396 a2-carve=6cc00f3 a2-skysso=22ec57f a2-dial=65f7dcb a2-polish=2b0b2d8 a2-narr=a54c94d a2-harness=c1c1749"
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do
  echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"
  git log -1 --format='commit_time %ci %H %s' "$b" 2>&1 | head -c 400; echo
done
echo "--- commits since cutoff on any branch ---"
git log --all --since='2026-11-28 10:02:49 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_done empty_above=zero"
echo "--- range since EE1269 tip per branch ---"
for pair in "a2-move c380bf8" "a2-load 3df3b76" "a2-portal f156e2a" "a2-grav 46869e4" "a2-monster c166396" "a2-carve 6cc00f3" "a2-skysso 22ec57f" "a2-dial 65f7dcb" "a2-polish 2b0b2d8" "a2-narr a54c94d" "a2-harness c1c1749"; do
  set -- $pair; echo "RANGE $1 since $2:"; git log --format='%H %ci %s' $2..$1 2>&1 | head -20; echo "range_done_$1 empty=unchanged"
done
echo "worktree_list:"; git worktree list 2>&1
echo "branch_list_a2:"; git branch --list 'a2-*' --format='%(refname:short) %(objectname)' 2>&1

echo "=== 3 REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -40; echo "REBASE_WORKTREES_DONE no_lines_above=zero"
ls ~/DEV-LOOP-LOG.md ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md 2>&1
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -40; echo "REBASE_HOME_MD_DONE no_lines_above=zero_note_boilerplate_if_any"

echo "=== 4 ALL WORKTREE STATUS ==="
for d in ~/nf-repo ~/nf-a2-* ~/nf-a2-consumer; do
  if [ -d "$d" ] && { [ -d "$d/.git" ] || [ -f "$d/.git" ]; }; then
    echo "--- WT $d HEAD=$(git -C $d rev-parse HEAD 2>&1) branch=$(git -C $d branch --show-current 2>&1)"
    git -C "$d" status --porcelain 2>&1 | head -40; echo "wt_status_end $d"
  fi
done
ls -d ~/nf-a2-* 2>&1

echo "=== 5 F-GAME FIXTURES F1-F6 ==="
echo "--- live fv processes ---"; ps aux 2>&1 | grep -E 'fv-run|fv-f[0-9]|fv-recon|nf-fv-|nf-dbg' | grep -v grep | head -40; echo "ps_fv_done empty_above=no_live_fv"
echo "--- fv files in home ---"; ls -lt --time-style=full-iso ~/fv-* 2>&1 | head -40
echo "--- fv files edited since cutoff ---"
timeout 30 find ~ /tmp -maxdepth 3 -type f -newermt "$CUT" \( -iname '*fv*' -o -iname '*fixture*' -o -iname '*F-GAME*' -o -iname '*verdict*' \) -not -path '*/.git/*' -not -path '*/nf-fv-*/*' -not -path '*/nf-dbg*/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "fv_newer_done empty_above=zero"
echo "--- stat key fv files ---"; stat -c '%s %y %n' ~/fv-run.mjs ~/fv-run.sh ~/fv-f4dbg.mjs ~/fv-f5dbg.mjs ~/fv-recon10.sh ~/fv-http.log 2>&1
echo "--- persisted verdict grep ALL fv-* (emitter source lines excluded by pattern context) ---"
grep -rn -E 'PASS ::|FAIL ::|RESULT|ALL-PASS|FAILURES=' ~/fv-* 2>/dev/null | head -80; echo "fv_verdict_done empty=zero_persisted"
echo "--- verdict-named files ---"
timeout 30 find ~ /tmp -maxdepth 4 \( -iname '*verdict*' -o -iname '*F-GAME*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "verdict_names_done empty=zero"
echo "--- grep F-GAME in tmp logs and repos ---"
grep -rn 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' 2>/dev/null | head -40; echo "fgame_tmp_done"
grep -rn 'F-GAME' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -40; echo "fgame_repo_done"

echo "=== 6 PRODUCER FIXTURE-FIX STREAMS GRAV/LOAD ==="
for d in ~/nf-a2-grav ~/nf-a2-load; do
  echo "--- WT $d HEAD=$(git -C $d rev-parse HEAD 2>&1) branch=$(git -C $d branch --show-current 2>&1)"
  git -C "$d" status --porcelain 2>&1 | head -60; echo "status_end $d"
  git -C "$d" log --format='%H %ci %s' -3 2>&1
  echo "files_newer_than_cutoff_in_wt:"; timeout 20 find "$d" -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "wt_newer_end $d"
done
echo "--- recent edit/inspect scripts (home maxdepth1) ---"
ls -lt --time-style=full-iso ~/a2gravfix* ~/a2load* ~/a2skyfix* ~/a2grav* ~/*gravfix* ~/*skyfix* 2>&1 | head -80
for f in ~/a2gravfix* ~/a2skyfix* ~/a2load*; do if [ -f "$f" ]; then echo "FILE $f:"; stat -c '%s %y %n' "$f" 2>&1; fi; done
echo "--- test logs ---"
for f in /tmp/a2gravfix-test.log /tmp/skyfix-test.log /tmp/a2gravfix-build.log /tmp/a2load-test.log /tmp/loadfix-test.log /tmp/narrtree-test.log /tmp/polish-test.log /tmp/mon-test.log /tmp/skyfix-pinrun.log; do
  if [ -f "$f" ]; then echo "LOG $f:"; stat -c '%s %y %n' "$f" 2>&1; grep -E 'passed|failed|PASS ::|FAIL ::|RESULT' "$f" 2>&1 | tail -10; tail -3 "$f" 2>&1; echo "log_end $f"; else echo "LOG $f ABSENT"; fi
done
echo "--- tmp logs matching grav/sky/load ---"; ls -lt --time-style=full-iso /tmp/*grav* /tmp/*sky* /tmp/*load* 2>&1 | head -40

echo "=== 7 GROK PACKET 4 ==="
grep -rln "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -20; echo "packet4_grep_done empty=zero"
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do
  echo "DIR $d:"; ls -ld "$d" 2>&1
  if [ -d "$d" ]; then echo "newest_5:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -7
    echo "files_newer_than_cutoff:"; timeout 20 find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done_$d empty_above=zero"
  else echo "ERROR_DIR_MISSING $d"; fi
done

echo "=== 8 JENKINS ON-DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1) prior_expected=40"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  for n in 39 40 41; do
    if [ -d "$JDIR/builds/$n" ]; then echo "BUILD${n}_EXISTS"
      grep -oE '<(building|result|duration|timestamp)>[^<]*</[^>]+>' "$JDIR/builds/$n/build.xml" 2>&1 | head -6
      stat -c '%y %n' "$JDIR/builds/$n/build.xml" 2>&1
      if [ -f "$JDIR/builds/$n/log" ]; then echo "log_tally_$n:"; grep -inE 'passed|failed' "$JDIR/builds/$n/log" 2>&1 | tail -15; echo "log_FAIL_$n:"; grep -E 'FAIL' "$JDIR/builds/$n/log" 2>&1 | head -80; echo "log_FAIL_end_$n"; fi
    else echo "BUILD${n}_ABSENT"; fi
  done
else echo "ERROR_JENKINS_JOB_DIR_NOT_FOUND"; fi
for n in 39 40 41; do
  if [ -d /tmp/nf-e2e-$n ]; then echo "tmp_nf_e2e_$n EXISTS"; ls -la /tmp/nf-e2e-$n/ 2>&1 | head -20
    if [ -f /tmp/nf-e2e-$n/e2e.log ]; then echo "e2e_tally_$n:"; grep -inE 'passed|failed' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -10; echo "e2e_FAIL_$n:"; grep -E 'FAIL' /tmp/nf-e2e-$n/e2e.log 2>&1 | head -80; echo "e2e_FAIL_end_$n"; fi
  else echo "tmp_nf_e2e_$n ABSENT"; fi
done

echo "=== 9 CONSUMER DEMO69 ==="
ls -ld ~/nf-a2-consumer 2>&1
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-consumer branch --show-current 2>&1)"
echo "consumer_status:"; git -C ~/nf-a2-consumer status --porcelain 2>&1 | head -40; echo "consumer_status_end"
p=~/nf-a2-consumer/builds/demo69/index.html
if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "NF_SHIP_EE_tokens:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; else echo "ERROR_MISSING $p"; fi

echo "=== 10 AWSBOX VIA HUB ROUTE ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -20
echo "awsbox_done prior sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token_EE1207"

echo "=== 11 OTHER MOVEMENT SINCE CUTOFF (lean) ==="
echo "--- home files newer maxdepth1 ---"; timeout 30 find ~ -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "home1_newer_done"
echo "--- tmp files newer maxdepth1 ---"; timeout 30 find /tmp -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "tmp1_newer_done"

echo "=== 12 SNAPSHOT END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2"
echo "load_end:"; cat /proc/loadavg; uptime
echo "=== DONE ==="
