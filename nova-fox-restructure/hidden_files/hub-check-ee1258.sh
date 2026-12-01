#!/bin/bash
# Read-only verifier EE1258 - Nova Fox. No edits/commits/push/stamp/stage/Jenkins API/trigger. No credential files.
set +e
CUT='2026-11-28 08:26:00 UTC'
echo "=== 0 SNAPSHOT TIME LOAD START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 02:26:00 CST"

echo "=== 1 EXO / NF-REPO ==="
cd ~/nf-repo 2>&1 || echo "NO_NF_REPO"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1
echo "known_exo_ee1257=86ba3f945722af3d53f0864b5f2d038c31d00c4e"
echo "HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_local=$(git rev-parse origin/exo 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "local_status_short:"; git status --short 2>&1 | head -60; echo "status_end"
git log --oneline -3 origin/exo 2>&1

echo "=== 2 BRANCH TIPS ==="
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"; git log --oneline -1 "$b" 2>&1; done
echo "EE1257_priors move=c380bf8 load=3df3b76 portal=f156e2a grav=46869e4 monster=c166396 carve=6cc00f3 skysso=a95382b dial=65f7dcb polish=2b0b2d8 narr=a54c94d harness=3a854f8"
echo "--- commits since cutoff on any a2-* branch ---"
git log --all --branches='a2-*' --since='2026-11-28 08:26:00 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "a2_since_done empty_above=zero"
echo "--- commits since cutoff any branch ---"
git log --all --since='2026-11-28 08:26:00 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_done empty_above=zero"
echo "worktree_list:"; git worktree list 2>&1; echo "worktree_count:"; git worktree list 2>&1 | wc -l

echo "=== 3 HARNESS WORKTREE ==="
echo "harness_dir:"; ls -ld ~/nf-a2-harness 2>&1
echo "harness_HEAD=$(git -C ~/nf-a2-harness rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-harness branch --show-current 2>&1)"
git -C ~/nf-a2-harness log --oneline -3 2>&1
echo "harness_status:"; git -C ~/nf-a2-harness status --short 2>&1 | head -60; echo "harness_status_end"
echo "harness_diff_stat_all:"; git -C ~/nf-a2-harness diff --stat 2>&1 | head -40
echo "cdp_file_stat:"; stat -c '%s %y %n' ~/nf-a2-harness/builds/demo69/cdp_test3.mjs 2>&1

echo "=== 4 JENKINS ON DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
[ -d "$JDIR" ] || JDIR=$(find /var/lib/jenkins -maxdepth 4 -type d -name 'nova-fox-e2e' 2>/dev/null | head -1)
echo "JDIR=$JDIR"
if [ -n "$JDIR" ] && [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  LATEST=$(ls "$JDIR/builds" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1); echo "latest_build_num=$LATEST"
  for n in 37 38 39 $LATEST; do if [ -d "$JDIR/builds/$n" ]; then echo "--- build $n EXISTS ---"; grep -o '<result>[^<]*</result>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<duration>[^<]*</duration>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<timestamp>[^<]*</timestamp>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<building>[^<]*</building>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; stat -c '%y %n' "$JDIR/builds/$n/build.xml" 2>&1; ls -la "$JDIR/builds/$n/" 2>&1 | head -20; if [ -f "$JDIR/builds/$n/log" ]; then echo "jenkins_log_tail_$n:"; tail -80 "$JDIR/builds/$n/log" 2>&1; echo "log_counts_$n:"; grep -iE 'passed|failed|E2E-SUMMARY|Finished:' "$JDIR/builds/$n/log" 2>&1 | tail -25; echo "failed_names_$n:"; grep -iE '^.*FAIL|  FAIL|not ok' "$JDIR/builds/$n/log" 2>&1 | head -40; fi; else echo "--- build $n ABSENT ---"; fi; done
  echo "build38_explicit:"; if [ -d "$JDIR/builds/38" ]; then echo "BUILD38_EXISTS"; else echo "BUILD38_ABSENT"; fi
  echo "build39_explicit:"; if [ -d "$JDIR/builds/39" ]; then echo "BUILD39_EXISTS"; else echo "BUILD39_ABSENT"; fi
else echo "JENKINS_JOB_DIR_NOT_FOUND=GAP"; ls -ld /var/lib/jenkins /var/lib/jenkins/jobs 2>&1 | head; fi
for n in 38 39; do if [ -e /tmp/nf-e2e-$n ]; then echo "tmp_nf_e2e_$n EXISTS"; ls -la /tmp/nf-e2e-$n/ 2>&1|head -20; if [ -f /tmp/nf-e2e-$n/e2e.log ]; then echo "tmp_e2e_log_tail_$n:"; tail -80 /tmp/nf-e2e-$n/e2e.log 2>&1; echo "tmp_e2e_counts_$n:"; grep -iE 'passed|failed|E2E-SUMMARY' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -20; echo "tmp_e2e_failed_$n:"; grep -iE 'FAIL|not ok' /tmp/nf-e2e-$n/e2e.log 2>&1 | head -40; fi; else echo "tmp_nf_e2e_$n ABSENT"; fi; done

echo "=== 5 CONSUMER TREE ==="
ls -ld ~/nf-a2-consumer 2>&1
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-consumer branch --show-current 2>&1)"
echo "consumer_status:"; git -C ~/nf-a2-consumer status --short 2>&1 | head -40; echo "consumer_status_end"
git -C ~/nf-a2-consumer log --oneline -3 2>&1
p=~/nf-a2-consumer/builds/demo69/index.html
if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "NF_SHIP_EE_tokens:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; else echo "MISSING $p"; fi

echo "=== 6 F-GAME 1..6 RUN EVIDENCE ==="
grep -rn 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' --include='*.md' 2>/dev/null | head -60; echo "fgame_tmp_done empty=zero_in_tmp_logs"
grep -rn 'F-GAME' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -80; echo "fgame_repo_done"
find /tmp ~/nf-repo ~/nf-a2-* -newermt "$CUT" \( -iname '*F-GAME*' -o -iname '*fixture*' -o -iname '*fgame*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -40; echo "fgame_new_files_done empty=zero"

echo "=== 7 GROK / PENELOPE MAIL ==="
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do echo "DIR $d:"; ls -ld "$d" 2>&1; if [ -d "$d" ]; then echo "newest_5:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -7; echo "files_newer_than_cutoff:"; find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done_for $d empty_above=zero"; fi; done

echo "=== 8 AWSBOX VIA HUB ROUTE ==="
timeout 25 ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -30
echo "awsbox_ssh_exit=$?"
echo "expected_held sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token=NF_SHIP_EE:1207"

echo "=== 9 TMP ACTIVITY SINCE CUTOFF ==="
echo "load_mid:"; cat /proc/loadavg; uptime
find /tmp -maxdepth 2 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "tmp_newer_maxdepth2_done empty=zero"
echo "--- tmp a2/consumer/fixture patterns all dates tail ---"
find /tmp -maxdepth 3 \( -iname '*a2*' -o -iname '*consumer*' -o -iname '*fixture*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | tail -60; echo "tmp_patterns_done"

echo "=== 10 WORKTREE FILES NEWER THAN CUTOFF ==="
find ~/nf-a2-* ~/nf-repo -newermt "$CUT" -type f -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "wt_newer_done empty=zero"

echo "=== 11 EE_NOW FINAL + LOAD END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2"
echo "load_end:"; cat /proc/loadavg
echo "=== DONE ==="
