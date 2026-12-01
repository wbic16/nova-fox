#!/bin/bash
# Read-only verifier EE1264 - Nova Fox. No edits/commits/push/stamp/stage/Jenkins API/trigger. No credential files. No restarts.
set +e
CUT='2026-11-28 09:15:00 UTC'
CUT_UNIX=1795857300
echo "=== 0 SNAPSHOT TIME LOAD START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 03:15:00 CST cutoff_unix=$CUT_UNIX prior_snapshot=EE1263_snapshot_start_2026-11-28_03:15:18_CST"

echo "=== 1 EXO / NF-REPO ==="
cd ~/nf-repo 2>&1 || echo "ERROR_NO_NF_REPO"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
echo "HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_local=$(git rev-parse origin/exo 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "local_status_short:"; git status --short 2>&1 | head -60; echo "status_end"
echo "prior exo_remote=86ba3f945722af3d53f0864b5f2d038c31d00c4e nf_repo_HEAD=cbbafe1da39f69b574e3899eebe30db800db13a3"
git log --oneline -3 origin/exo 2>&1
git log --oneline -3 HEAD 2>&1
echo "--- c1c1749 presence ---"
git cat-file -t c1c1749 2>&1; echo "catfile_exit=$?"
git log --all --oneline --grep='c1c1749' 2>&1 | head; echo "grep_c1c1749_done"
git branch -a --contains c1c1749 2>&1 | head -20; echo "contains_c1c1749_done empty=no_branch_contains_or_unknown"
git log --all --oneline 2>&1 | grep -i c1c1749 | head; echo "log_grep_c1c1749_done"
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness exo; do echo "contains_check $b:"; git merge-base --is-ancestor c1c1749 $b 2>&1; echo "ancestor_exit_$b=$? (0=yes_contains,1=no,128=unknown_commit)"; done

echo "=== 2 A2 BRANCH TIPS ==="
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"; git log --oneline -1 "$b" 2>&1; git log -1 --format='commit_time %ci %H' "$b" 2>&1; done
echo "priors: a2-move=c380bf8 a2-load=3df3b76 a2-portal=f156e2a a2-grav=46869e4 a2-monster=c166396 a2-carve=6cc00f3 a2-skysso=a95382b a2-dial=65f7dcb a2-polish=2b0b2d8 a2-narr=a54c94d a2-harness=3a854f8"
echo "a2_harness_advanced_past_3a854f8_check: compare tip above to 3a854f8a42c20ecd897730f74e6e1d4bd96bf4d2"
echo "--- commits since cutoff on any branch ---"
git log --all --since='2026-11-28 09:15:00 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_done empty_above=zero"
echo "--- commits since cutoff per a2 branch (range from prior tip) ---"
for pair in "a2-move c380bf8" "a2-load 3df3b76" "a2-portal f156e2a" "a2-grav 46869e4" "a2-monster c166396" "a2-carve 6cc00f3" "a2-skysso a95382b" "a2-dial 65f7dcb" "a2-polish 2b0b2d8" "a2-narr a54c94d" "a2-harness 3a854f8"; do set -- $pair; echo "RANGE $1 since $2:"; git log --oneline $2..$1 2>&1 | head -20; echo "range_done_$1 empty=unchanged"; done
echo "worktree_list:"; git worktree list 2>&1; echo "worktree_count:"; git worktree list 2>&1 | wc -l

echo "=== 3 REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -40; echo "REBASE_GREP_EXIT=${PIPESTATUS[0]} grep_done (no_lines_above=zero_hits_in_worktrees)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20; echo "rebase_home_md_done"

echo "=== 4 HARNESS WORKTREE ==="
echo "harness_HEAD_full=$(git -C ~/nf-a2-harness rev-parse HEAD 2>&1)"
echo "harness_status:"; git -C ~/nf-a2-harness status --short 2>&1; echo "harness_status_end"
echo "harness_diff_stat:"; git -C ~/nf-a2-harness diff --stat 2>&1; echo "harness_diff_stat_end"
echo "harness_diff_stat_cdp:"; git -C ~/nf-a2-harness diff --stat -- builds/demo69/cdp_test3.mjs 2>&1; echo "harness_diff_cdp_end"
echo "harness_log_since_cutoff:"; git -C ~/nf-a2-harness log --oneline --since='2026-11-28 09:15:00 UTC' HEAD 2>&1 | head; echo "harness_log_done empty=zero_new_commits"
echo "cdp_test3_stat:"; stat -c '%s %y %n' ~/nf-a2-harness/builds/demo69/cdp_test3.mjs 2>&1
echo "prior_harness: HEAD 3a854f8, DIRTY M builds/demo69/cdp_test3.mjs diff 130 lines +100/-30 mtime 03:07:41 CST size 126679 B"

echo "=== 5 ALL WORKTREE STATUS ==="
for d in ~/nf-repo ~/nf-a2-*; do if [ -d "$d/.git" ] || [ -f "$d/.git" ]; then echo "--- WT $d HEAD=$(git -C $d rev-parse --short HEAD 2>&1) branch=$(git -C $d branch --show-current 2>&1)"; git -C "$d" status --short 2>&1 | head -40; echo "wt_status_end $d"; fi; done

echo "=== 6 JENKINS ON DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
echo "JDIR=$JDIR"
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "prior_nextBuildNumber=39"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  for n in 38 39 40; do if [ -d "$JDIR/builds/$n" ]; then echo "--- build $n EXISTS ---"; echo "building_flag:"; grep -o '<building>[^<]*</building>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<result>[^<]*</result>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<duration>[^<]*</duration>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<timestamp>[^<]*</timestamp>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; stat -c '%y %n' "$JDIR/builds/$n/build.xml" 2>&1; if [ -f "$JDIR/builds/$n/log" ]; then echo "log_tail_$n:"; tail -40 "$JDIR/builds/$n/log" 2>&1; echo "log_counts_$n:"; grep -iE 'passed|failed' "$JDIR/builds/$n/log" 2>&1 | tail -15; echo "log_FAIL_names_$n:"; grep -E 'FAIL' "$JDIR/builds/$n/log" 2>&1 | head -80; echo "log_FAIL_names_end_$n"; fi; else echo "--- build $n ABSENT ---"; fi; done
  echo "build39_explicit:"; if [ -d "$JDIR/builds/39" ]; then echo "BUILD39_EXISTS"; else echo "BUILD39_ABSENT"; fi
  echo "build40_explicit:"; if [ -d "$JDIR/builds/40" ]; then echo "BUILD40_EXISTS"; else echo "BUILD40_ABSENT"; fi
else echo "ERROR_JENKINS_JOB_DIR_NOT_FOUND"; ls -ld /var/lib/jenkins/jobs/nova-fox-e2e 2>&1; fi
for n in 38 39 40; do if [ -d /tmp/nf-e2e-$n ]; then echo "tmp_nf_e2e_$n EXISTS"; ls -la /tmp/nf-e2e-$n/ 2>&1|head; grep -inE 'passed|failed' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -10; else echo "tmp_nf_e2e_$n ABSENT"; fi; done
echo "prior_38: FAILURE 240 passed / 19 failed, duration 486716 ms"
echo "--- live cdp_test3 / harness processes ---"
ps aux 2>&1 | grep -iE 'cdp_test3|harness|chrome.*demo69|chromium' | grep -v grep | head -40; echo "ps_cdp_done empty_above=no_live_matching"
ps aux 2>&1 | head -5; echo "ps_head_done"

echo "=== 7 CONSUMER DEMO69 POST-REBUILD ==="
ls -ld ~/nf-a2-consumer 2>&1
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-consumer branch --show-current 2>&1)"
echo "consumer_status:"; git -C ~/nf-a2-consumer status --short 2>&1 | head -40; echo "consumer_status_end"
p=~/nf-a2-consumer/builds/demo69/index.html
if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "NF_SHIP_EE_tokens:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; echo "NF_SHIP_EE_count:"; grep -o 'NF_SHIP_EE' "$p" 2>&1 | wc -l; else echo "ERROR_MISSING $p"; fi
echo "note: demo69 rebuilt 2026-11-28 03:19:29 CST at EE1263; prior sha 775eb5e1bf297de4882d8af4bf6cadcc9eb6daf38cb97ea80a244ca4609db6c3 size=6018401 mtime=02:26:04 CST token=NF_SHIP_EE:1207 predated rebuild"

echo "=== 8 F-GAME RUN EVIDENCE ==="
echo "--- grep F-GAME in /tmp logs/out/txt ---"
grep -rn 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' 2>/dev/null | head -60; echo "fgame_tmp_done"
echo "--- grep F-GAME in repos ---"
grep -rn 'F-GAME' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -60; echo "fgame_repo_done"
echo "prior_FGAME: F-GAME-1..6 NOT RUN (only definition/comment hits)"

echo "=== 9 GROK MAIL ==="
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do echo "DIR $d:"; ls -ld "$d" 2>&1; if [ -d "$d" ]; then echo "newest_5:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -7; echo "files_newer_than_cutoff:"; find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done_for_$d empty_above=zero"; else echo "ERROR_DIR_MISSING $d"; fi; done

echo "=== 10 AWSBOX VIA HUB ROUTE ==="
timeout 25 ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); echo staging:; sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo webroot_try:; ls -l /var/www/html/index.html /srv/www/index.html ~/site/index.html 2>&1 | head; for f in /var/www/html/index.html; do if [ -f "$f" ]; then sha256sum "$f"; stat -c "%s %y %n" "$f"; grep -o "NF_SHIP_EE:[0-9]*" "$f" | sort | uniq -c; fi; done' 2>&1 | head -40
echo "awsbox_ssh_done"
echo "prior_awsbox sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token=NF_SHIP_EE:1207"

echo "=== 11 A2B4 / CONSUMER-RESUME NEWER THAN CUTOFF ==="
echo "--- home files newer than cutoff (maxdepth 3, excl .git) ---"
find ~ -maxdepth 3 -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "home_newer_done empty_above=zero"
echo "--- a2b4 / consumer-resume files newer (home + /tmp) ---"
find ~ /tmp -type f -newermt "$CUT" \( -iname 'a2b4-*' -o -iname '*consumer-resume*' -o -iname '*consumer*resume*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "a2b4_resume_newer_done empty_above=zero"
echo "--- a2b4 files in home (any) ---"
find ~ -maxdepth 2 -type f -iname 'a2b4-*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "a2b4_home_done"
echo "--- /tmp files newer than cutoff (top, excl chrome caches) ---"
find /tmp -maxdepth 2 -type f -newermt "$CUT" -not -path '*a2b4diag*' -not -path '*GPUCache*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "tmp_newer_done empty_above=zero"
echo "--- worktree files newer than cutoff ---"
find ~/nf-a2-* ~/nf-repo -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "wt_newer_done empty_above=zero"

echo "=== 12 EE_NOW FINAL + LOAD END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2"
echo "load_end:"; cat /proc/loadavg
echo "=== DONE ==="
