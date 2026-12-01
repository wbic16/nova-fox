#!/bin/bash
# Read-only verifier EE1330 - Nova Fox dev loop. Runs ON aletheia-core.
# No edits/commits/push/merge/stamp/stage, no Jenkins trigger/API, no credential files, no fetch.
set +e
echo "=== 1 EE NOW / DATE / LOAD ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"
echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"
echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load:"; cat /proc/loadavg; uptime

echo "=== 2 NF-REPO LS-REMOTE / HEAD / BRANCH / STATUS ==="
echo "repo_path=$HOME/nf-repo"
git -C ~/nf-repo ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
TIP=$(git -C ~/nf-repo ls-remote origin exo 2>/dev/null | awk '{print $1}')
echo "exo_tip_from_lsremote=$TIP"
echo "exo_tip_short=$(printf '%s' "$TIP" | cut -c1-7)"
echo "local_HEAD=$(git -C ~/nf-repo rev-parse HEAD 2>&1)"
echo "local_HEAD_short=$(git -C ~/nf-repo rev-parse --short HEAD 2>&1)"
echo "local_branch=$(git -C ~/nf-repo branch --show-current 2>&1)"
echo "local_origin_exo=$(git -C ~/nf-repo rev-parse origin/exo 2>&1)"
echo "local_status_short_begin"; git -C ~/nf-repo status --short 2>&1 | head -60; echo "local_status_short_end"

echo "=== 3 EXO TIP vs 969e9c3 / COMMITS SINCE e12f0bf ==="
echo "expected_prior_tip=969e9c3"
if [ "$TIP" = "969e9c3"* ] || printf '%s' "$TIP" | grep -q '^969e9c3'; then echo "TIP_IS_969e9c3=YES"; else echo "TIP_IS_969e9c3=CHECK_BELOW"; fi
# Determine full sha for 969e9c3 if object exists locally
FULL969=$(git -C ~/nf-repo rev-parse 969e9c3 2>&1); echo "full_969e9c3_local=$FULL969"
if [ -n "$TIP" ] && [ "$TIP" = "$FULL969" ]; then echo "TIP_EQUALS_969e9c3=YES"; else echo "TIP_EQUALS_969e9c3=NO_OR_UNKNOWN tip=$TIP full969=$FULL969"; fi
echo "tip_object_present:"; git -C ~/nf-repo cat-file -e "$TIP" 2>&1 && echo "tip_object_present=YES" || echo "tip_object_present=NO"
echo "--- log e12f0bf..TIP (if tip object present) ---"
if git -C ~/nf-repo cat-file -e "$TIP" 2>/dev/null; then git -C ~/nf-repo log --oneline e12f0bf..$TIP 2>&1 | head -40; else echo "CANNOT_LOG_TIP_OBJECT_ABSENT"; git -C ~/nf-repo log --oneline e12f0bf..origin/exo 2>&1 | head -40; fi
echo "log_since_e12f0bf_end"
echo "--- log e12f0bf..969e9c3 ---"
git -C ~/nf-repo log --oneline e12f0bf..969e9c3 2>&1 | head -40; echo "log_969_end"
echo "--- commits beyond 969e9c3 (969e9c3..TIP) ---"
if git -C ~/nf-repo cat-file -e "$TIP" 2>/dev/null; then OUT=$(git -C ~/nf-repo log --oneline 969e9c3..$TIP 2>&1); if [ -z "$OUT" ]; then echo "commits_beyond_969e9c3=0"; else echo "$OUT"; echo "commits_beyond_969e9c3_count=$(printf '%s\n' "$OUT" | wc -l)"; fi; else echo "commits_beyond_969e9c3=UNKNOWN_TIP_OBJECT_ABSENT"; fi

echo "=== 4 ANCESTOR CHECKS vs EXO TIP ==="
# Use TIP if object present, else origin/exo
REF="$TIP"; git -C ~/nf-repo cat-file -e "$REF" 2>/dev/null || REF="origin/exo"
echo "ancestor_ref_used=$REF ($(git -C ~/nf-repo rev-parse $REF 2>&1))"
for c in b8c23b8 9757b47 3024259 9d58ec3 ecc7306 a4cda5f; do
  if git -C ~/nf-repo cat-file -e "$c" 2>/dev/null; then
    if git -C ~/nf-repo merge-base --is-ancestor "$c" "$REF" 2>/dev/null; then echo "ancestor_$c=YES"; else echo "ancestor_$c=NO"; fi
  else echo "ancestor_$c=UNKNOWN_OBJECT_ABSENT"; fi
done
echo "note: 9d58ec3/ecc7306 are MW-4 branch mw4-states in ~/nf-mw4; a4cda5f is F-GAME-33 branch tune-aggression in ~/nf-tune"
# Also check those objects in their own worktrees if absent in nf-repo
for pair in "nf-mw4 9d58ec3" "nf-mw4 ecc7306" "nf-tune a4cda5f"; do set -- $pair; d=$1; c=$2; if [ -d ~/$d ]; then if git -C ~/$d cat-file -e "$c" 2>/dev/null; then echo "object_${c}_present_in_${d}=YES head=$(git -C ~/$d rev-parse --short HEAD 2>&1)"; else echo "object_${c}_present_in_${d}=NO"; fi; fi; done

echo "=== 5 WORKTREE STATES nf-mw1..mw4, nf-tune ==="
for d in nf-mw1 nf-mw2 nf-mw3 nf-mw4 nf-tune; do
  p=~/$d
  if [ -d "$p" ]; then
    echo "--- WT $d path=$p branch=$(git -C $p branch --show-current 2>&1) HEAD=$(git -C $p rev-parse HEAD 2>&1) HEAD_short=$(git -C $p rev-parse --short HEAD 2>&1)"
    S=$(git -C $p status --short 2>&1); if [ -z "$S" ]; then echo "WT_${d}_status=CLEAN count=0"; else echo "WT_${d}_status=DIRTY"; printf '%s\n' "$S" | head -60; echo "WT_${d}_status_lines=$(printf '%s\n' "$S" | wc -l)"; fi
    echo "WT_${d}_diff_stat_begin"; git -C $p diff --stat 2>&1 | head -20; echo "WT_${d}_diff_stat_end"
  else echo "--- WT $d ABSENT path=$p"; fi
done
echo "--- nf-mw4 test3.mjs explicit ---"
git -C ~/nf-mw4 status --short -- builds/demo73/test3.mjs test3.mjs '**/test3.mjs' 2>&1; echo "mw4_test3_status_end empty_above=clean_for_test3"
git -C ~/nf-mw4 diff --stat -- builds/demo73/test3.mjs 2>&1; echo "mw4_test3_diff_stat_end"
git -C ~/nf-mw4 diff -- builds/demo73/test3.mjs 2>&1 | head -80; echo "mw4_test3_diff_end"

echo "=== 6 REBASE-NEEDED OCCURRENCES ==="
echo "--- grep in ~/nf-repo (tracked files, excl .git) ---"
grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -60; echo "rebase_nf_repo_grep_exit=${PIPESTATUS[0]} count:"; grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | wc -l
for d in nf-mw1 nf-mw2 nf-mw3 nf-mw4 nf-tune; do if [ -d ~/$d ]; then C=$(grep -rn 'REBASE-NEEDED' ~/$d --exclude-dir=.git --include='*.md' --include='*.log' --include='*.txt' 2>/dev/null | wc -l); echo "rebase_${d}_md_log_count=$C"; grep -rn 'REBASE-NEEDED' ~/$d --exclude-dir=.git --include='*.md' --include='*.log' --include='*.txt' 2>/dev/null | head -20; fi; done
echo "--- grep hub home *.md (maxdepth 1) ---"
C=$(grep -l 'REBASE-NEEDED' ~/*.md 2>/dev/null | wc -l); echo "rebase_home_md_files_count=$C"; grep -rn 'REBASE-NEEDED' ~/*.md 2>/dev/null | head -40; echo "rebase_home_md_end empty_above=zero"
echo "--- grep all ~/nf-* worktrees any file (excl .git) total ---"
grep -rn 'REBASE-NEEDED' ~/nf-mw1 ~/nf-mw2 ~/nf-mw3 ~/nf-mw4 ~/nf-tune --exclude-dir=.git 2>/dev/null | head -60; echo "rebase_all_nf_star_count:"; grep -rn 'REBASE-NEEDED' ~/nf-mw1 ~/nf-mw2 ~/nf-mw3 ~/nf-mw4 ~/nf-tune --exclude-dir=.git 2>/dev/null | wc -l

echo "=== 7 JENKINS ON-DISK ONLY ==="
echo "jobs_root_listing:"; ls /var/lib/jenkins/jobs/ 2>&1 | head -60; echo "jobs_root_end"
JDIR=""
for cand in /var/lib/jenkins/jobs/nova-fox-e2e /var/lib/jenkins/jobs/*nova*fox* /var/lib/jenkins/jobs/*Nova*Fox*; do if [ -d "$cand" ]; then JDIR="$cand"; echo "found_JDIR=$JDIR"; break; fi; done
if [ -z "$JDIR" ]; then echo "JENKINS_JOB_NOT_LOCATABLE"; find /var/lib/jenkins -maxdepth 3 -type d -iname '*nova*' 2>/dev/null | head -20; echo "find_nova_end"; fi
if [ -n "$JDIR" ] && [ -d "$JDIR" ]; then
  echo "JDIR=$JDIR nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -30; echo "builds_list_end"
  LATEST=$(ls "$JDIR/builds" 2>/dev/null | sort -n | tail -1); echo "latest_build_number=$LATEST prior_latest=51"
  for n in 51 52 53 54 55; do if [ -d "$JDIR/builds/$n" ]; then echo "--- build $n EXISTS result=$(grep -o '<result>[^<]*</result>' $JDIR/builds/$n/build.xml 2>/dev/null | head -1) timestamp=$(grep -o '<timestamp>[^<]*</timestamp>' $JDIR/builds/$n/build.xml 2>/dev/null | head -1)"; if [ -f "$JDIR/builds/$n/log" ]; then grep -iE 'passed|failed' "$JDIR/builds/$n/log" 2>&1 | tail -8; fi; else echo "--- build $n ABSENT"; fi; done
  echo "builds_gt51:"; for b in $(ls "$JDIR/builds" 2>/dev/null | sort -n); do if [ "$b" -gt 51 ] 2>/dev/null; then echo "BUILD_GT51 $b result=$(grep -o '<result>[^<]*</result>' $JDIR/builds/$b/build.xml 2>/dev/null | head -1)"; fi; done; echo "builds_gt51_end empty_above=zero_gt51"
fi

echo "=== 8 AWSBOX STAGING VIA HUB ROUTE (single attempt) ==="
timeout 25 ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK hostname=$(hostname); echo staged_index:; sha256sum ~/fox-phext-launch/site/index.html 2>&1; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html 2>&1; echo NF_SHIP_EE_tokens:; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html 2>&1 | sort | uniq -c; echo lite_check:; ls -l ~/fox-phext-launch/site/lite.html ~/fox-phext-launch/site/index.html 2>&1 | head' 2>&1 | head -40
echo "awsbox_attempt_done prior: demo72 staged EE 1319"

echo "=== 9 GROK INBOX ==="
for d in /chat/grok/inbox /chat/penelope/inbox; do
  echo "--- DIR $d ---"; ls -ld "$d" 2>&1
  if [ -d "$d" ]; then
    echo "newest_grok_star:"; ls -lt --time-style=full-iso "$d"/grok-* 2>&1 | head -10; echo "newest_grok_end"
    echo "newest_all:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -6
    echo "grok_files_matching_FGAME33_or_tuning_or_monster:"; ls "$d" 2>/dev/null | grep -iE 'grok' | head -20; grep -l -iE 'F-GAME-33|aggress|tuning' "$d"/grok-* 2>/dev/null | head -20; echo "grok_tuning_grep_end empty_above=zero_matching_files_by_content_grep"
  else echo "DIR_MISSING $d"; fi
done
echo "prior_newest_grok=20261128T162847Z-grok-demo72-playtest-started.md"

echo "=== 10 LIVE PROCESSES demo73/nf-mw/consumer ==="
ps aux 2>&1 | grep -iE 'demo73|nf-mw|consumer' | grep -v grep | head -40; echo "ps_specific_end"
C=$(ps aux 2>&1 | grep -iE 'demo73|nf-mw|consumer' | grep -v grep | wc -l); echo "ps_specific_count=$C"
echo "--- broader ps (jenkins/cdp/node) for context ---"
ps aux 2>&1 | grep -iE 'jenkins|cdp_test|nova-fox' | grep -v grep | head -20; echo "ps_broad_end"

echo "=== FINAL EE / LOAD ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 )); echo "now_unix_end=$NOW2 EE_NOW_END=$EE2 load_end:"; cat /proc/loadavg
echo "=== DONE ==="
