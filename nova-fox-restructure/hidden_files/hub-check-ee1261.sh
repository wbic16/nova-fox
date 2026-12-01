#!/bin/bash
# Read-only verifier EE1261 - Nova Fox. No edits/commits/push/stamp/stage/Jenkins API/trigger. No credential files. No restarts.
set +e
CUT='2026-11-28 08:51:59 UTC'
CUT_UNIX=1795855919
echo "=== 0 SNAPSHOT TIME LOAD START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 02:51:59 CST cutoff_unix=$CUT_UNIX snapshot_window=2026-11-28 02:47:28-02:51:59 CST (EE1260)"

echo "=== 1 EXO / NF-REPO ==="
cd ~/nf-repo 2>&1 || echo "ERROR_NO_NF_REPO"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
echo "HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_local=$(git rev-parse origin/exo 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "local_status_short:"; git status --short 2>&1 | head -60; echo "status_end"
echo "prior exo_remote=86ba3f945722af3d53f0864b5f2d038c31d00c4e nf_repo_HEAD=cbbafe1 status_only_untracked_builds/demo28+verify_script"
git log --oneline -3 origin/exo 2>&1
git log --oneline -3 HEAD 2>&1

echo "=== 2 A2 BRANCH TIPS ==="
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"; git log --oneline -1 "$b" 2>&1; done
echo "priors: a2-move=c380bf8 a2-load=3df3b76 a2-portal=f156e2a a2-grav=46869e4 a2-monster=c166396 a2-carve=6cc00f3 a2-skysso=a95382b a2-dial=65f7dcb a2-polish=2b0b2d8 a2-narr=a54c94d a2-harness=3a854f8"
echo "--- commits since cutoff on any branch ---"
git log --all --since='2026-11-28 08:51:59 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_done empty_above=zero"
echo "--- commits since cutoff per a2 branch (range from prior tip) ---"
for pair in "a2-move c380bf8" "a2-load 3df3b76" "a2-portal f156e2a" "a2-grav 46869e4" "a2-monster c166396" "a2-carve 6cc00f3" "a2-skysso a95382b" "a2-dial 65f7dcb" "a2-polish 2b0b2d8" "a2-narr a54c94d" "a2-harness 3a854f8"; do set -- $pair; echo "RANGE $1 since $2:"; git log --oneline $2..$1 2>&1 | head -20; echo "range_done_$1 empty=unchanged"; done
echo "worktree_list:"; git worktree list 2>&1

echo "=== 3 REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -40; echo "REBASE_GREP_EXIT=${PIPESTATUS[0]} grep_done (no_lines_above=zero_hits_in_worktrees)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20; echo "rebase_home_md_done"

echo "=== 4 ALL WORKTREE STATUS ==="
for d in ~/nf-repo ~/nf-a2-*; do if [ -d "$d/.git" ] || [ -f "$d/.git" ]; then echo "--- WT $d HEAD=$(git -C $d rev-parse --short HEAD 2>&1) branch=$(git -C $d branch --show-current 2>&1)"; git -C "$d" status --short 2>&1 | head -40; echo "wt_status_end $d"; fi; done
echo "ls_nf_dirs:"; ls -ldt ~/nf-* 2>&1

echo "=== 5 JENKINS ON DISK ONLY ==="
echo "jobs_dirs:"; ls /var/lib/jenkins/jobs/ 2>&1 | head -40
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ ! -d "$JDIR" ]; then JDIR=$(find /var/lib/jenkins/jobs -maxdepth 2 -type d -name '*nova*fox*' 2>/dev/null | head -1); echo "fallback_JDIR=$JDIR"; fi
# verify which job dir contains builds 37/38
for jd in /var/lib/jenkins/jobs/*/; do if [ -d "${jd}builds/38" ] || [ -d "${jd}builds/37" ]; then echo "JOBDIR_WITH_37_38=$jd nextBuildNumber=$(cat ${jd}nextBuildNumber 2>&1)"; fi; done
echo "JDIR=$JDIR"
if [ -n "$JDIR" ] && [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "prior_nextBuildNumber=39"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  for n in 38 39 40; do if [ -d "$JDIR/builds/$n" ]; then echo "--- build $n EXISTS ---"; grep -o '<result>[^<]*</result>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<duration>[^<]*</duration>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<timestamp>[^<]*</timestamp>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; stat -c '%y %n' "$JDIR/builds/$n/build.xml" 2>&1; if [ -f "$JDIR/builds/$n/log" ]; then echo "log_tail_$n:"; tail -30 "$JDIR/builds/$n/log" 2>&1; echo "log_counts_$n:"; grep -iE 'passed|failed' "$JDIR/builds/$n/log" 2>&1 | tail -15; fi; else echo "--- build $n ABSENT ---"; fi; done
  echo "build39_explicit:"; if [ -d "$JDIR/builds/39" ]; then echo "BUILD39_EXISTS"; else echo "BUILD39_ABSENT"; fi; echo "build40_explicit:"; if [ -d "$JDIR/builds/40" ]; then echo "BUILD40_EXISTS"; else echo "BUILD40_ABSENT"; fi; echo "build38_explicit:"; if [ -d "$JDIR/builds/38" ]; then echo "BUILD38_EXISTS"; else echo "BUILD38_ABSENT"; fi
else echo "ERROR_JENKINS_JOB_DIR_NOT_FOUND"; ls -ld /var/lib/jenkins /var/lib/jenkins/jobs 2>&1 | head; fi
for n in 38 39 40; do if [ -d /tmp/nf-e2e-$n ]; then echo "tmp_nf_e2e_$n EXISTS"; ls -la /tmp/nf-e2e-$n/ 2>&1|head; grep -inE 'passed|failed' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -10; grep -c 'FAIL' /tmp/nf-e2e-$n/e2e.log 2>&1; else echo "tmp_nf_e2e_$n ABSENT"; fi; done
echo "prior_38: FAILURE 240 passed / 19 failed; prior_nextBuildNumber=39; prior_39: did not exist; prior_40: did not exist"

echo "=== 6 CONSUMER DEMO69 ==="
ls -ld ~/nf-a2-consumer 2>&1
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-consumer branch --show-current 2>&1)"
echo "consumer_status:"; git -C ~/nf-a2-consumer status --short 2>&1 | head -40; echo "consumer_status_end"
p=~/nf-a2-consumer/builds/demo69/index.html
if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "NF_SHIP_EE_tokens:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; else echo "ERROR_MISSING $p"; fi
echo "prior_demo69 sha=775eb5e1bf297de4882d8af4bf6cadcc9eb6daf38cb97ea80a244ca4609db6c3 size=6018401 token=NF_SHIP_EE:1207"

echo "=== 7 F-GAME RUN EVIDENCE ==="
echo "--- grep F-GAME in /tmp all files ---"
grep -rn 'F-GAME' /tmp 2>/dev/null | head -60; echo "fgame_tmp_done empty_above=zero"
echo "--- grep F-GAME in repos ---"
grep -rn 'F-GAME' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -60; echo "fgame_repo_done (definition_hits_vs_run_evidence_distinguish_in_report)"
echo "--- /tmp files newer than cutoff (all) ---"
find /tmp -maxdepth 4 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100; echo "tmp_newer_done empty_above=zero"

echo "=== 8 INVESTIGATOR ACTIVITY SINCE CUTOFF ==="
echo "--- home files newer than cutoff (maxdepth 3, excl .git) ---"
find ~ -maxdepth 3 -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100; echo "home_newer_done empty_above=zero"
echo "--- home scripts (*.sh/*.py/*.mjs) newer than cutoff any depth excl .git/nf trees ---"
find ~ -type f -newermt "$CUT" \( -name '*.sh' -o -name '*.py' -o -name '*.mjs' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100; echo "scripts_newer_done empty_above=zero"
echo "--- worktree files newer than cutoff (excl .git) ---"
find ~/nf-a2-* ~/nf-repo -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100; echo "wt_newer_done empty_above=zero"
echo "--- processes hint (ps, read-only) ---"
ps aux 2>&1 | grep -iE 'invest|guide|narr|jenkins|cdp|chrome' | grep -v grep | head -20; echo "ps_done"

echo "--- investigator inv38 explicit ---"
echo "inv38_files_newer_than_cutoff:"
find ~ /tmp -type f -newermt "$CUT" \( -iname '*inv38*' -o -iname '*investigator*' -o -iname '*recon*' -o -iname '*probe*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100; echo "inv38_newer_done empty_above=zero"
echo "inv38_any_files:"
find ~ -maxdepth 4 -type f \( -iname '*inv38*' -o -iname '*investigator*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "inv38_any_done"
ls -la ~/nf-*invest* ~/invest* /tmp/*inv38* /tmp/*invest* 2>&1 | head -60; echo "inv38_ls_done"
echo "prior_investigator: post-#38 investigator reconning inv38-recon19-24, probe3-5 active at EE1260 end, no commits/verdict yet"

echo "=== 9 GROK MAIL ==="
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do echo "DIR $d:"; ls -ld "$d" 2>&1; if [ -d "$d" ]; then echo "newest_5:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -7; echo "files_newer_than_cutoff:"; find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done_for_$d empty_above=zero"; else echo "ERROR_DIR_MISSING $d"; fi; done
echo "prior_mail: zero newer than cutoff, newest 01:33 CST"

echo "=== 10 AWSBOX VIA HUB ROUTE ==="
timeout 25 ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -30
echo "awsbox_ssh_done exit_status_of_pipeline_above"
echo "prior_awsbox sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token=NF_SHIP_EE:1207"

echo "=== 11 EE_NOW FINAL + LOAD END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2"
echo "load_end:"; cat /proc/loadavg
echo "=== DONE ==="
