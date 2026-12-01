#!/bin/bash
# Read-only verifier EE1331 - Nova Fox dev loop. Runs ON aletheia-core.
# No edits/commits/push/merge/build/stage, no Jenkins API/trigger, no credential files, no fetch.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
MW3FULL=3be281cc05d005e118bdd481798f8d98fc258e46
echo "=== 1 EE START / LOAD START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix_start=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_START=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime

echo "=== 2 NF-REPO LS-REMOTE / HEAD / BRANCH / STATUS ==="
git -C ~/nf-repo ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
echo "local_HEAD=$(git -C ~/nf-repo rev-parse HEAD 2>&1)"
echo "local_branch=$(git -C ~/nf-repo branch --show-current 2>&1)"
echo "local_origin_exo_ref=$(git -C ~/nf-repo rev-parse origin/exo 2>&1)"
S=$(git -C ~/nf-repo status --porcelain 2>&1)
echo "status_porcelain_begin"; printf '%s\n' "$S"; echo "status_porcelain_end"
echo "tracked_modifications_count=$(git -C ~/nf-repo status --porcelain 2>/dev/null | grep -v '^??' | wc -l)"
echo "tracked_modifications:"; git -C ~/nf-repo status --porcelain 2>/dev/null | grep -v '^??'; echo "tracked_end"
echo "untracked_count=$(git -C ~/nf-repo status --porcelain 2>/dev/null | grep -c '^??')"
echo "untracked_list:"; git -C ~/nf-repo status --porcelain 2>/dev/null | grep '^??'; echo "untracked_end"
echo "untracked_files_expanded:"; git -C ~/nf-repo ls-files --others --exclude-standard 2>&1 | head -40; echo "untracked_expanded_end"

echo "=== 3 PORT MW-4 worktree ~/nf-port-mw4 ==="
if [ -d ~/nf-port-mw4 ]; then
  echo "branch=$(git -C ~/nf-port-mw4 branch --show-current 2>&1)"
  echo "HEAD=$(git -C ~/nf-port-mw4 rev-parse HEAD 2>&1)"
  echo "HEAD_log1:"; git -C ~/nf-port-mw4 log -1 --format='%H %ci %an %s' 2>&1
  echo "mw3_commit_check:"; git -C ~/nf-port-mw4 log -1 --format='%H %ci %s' $MW3FULL 2>&1
  if git -C ~/nf-port-mw4 merge-base --is-ancestor $MW3FULL HEAD 2>/dev/null; then echo "HEAD_is_stacked_on_3be281c_MW3=YES ancestor_exit=0"; else echo "HEAD_is_stacked_on_3be281c_MW3=NO ancestor_exit=$?"; fi
  if [ "$(git -C ~/nf-port-mw4 rev-parse HEAD 2>/dev/null)" = "$MW3FULL" ]; then echo "HEAD_EQUALS_3be281c=YES"; else echo "HEAD_EQUALS_3be281c=NO"; fi
  S4=$(git -C ~/nf-port-mw4 status --porcelain 2>&1); if [ -z "$S4" ]; then echo "port_mw4_status=CLEAN count=0"; else echo "port_mw4_status=DIRTY"; printf '%s\n' "$S4"; echo "port_mw4_dirty_count=$(printf '%s\n' "$S4" | wc -l)"; fi
  echo "commits_in_stack_969e9c3..HEAD:"; git -C ~/nf-port-mw4 log --format='%H %ci %s' 969e9c3..HEAD 2>&1; echo "stack_count=$(git -C ~/nf-port-mw4 log --oneline 969e9c3..HEAD 2>/dev/null | wc -l)"
  echo "commits_beyond_MW3_3be281c..HEAD:"; OUT=$(git -C ~/nf-port-mw4 log --format='%H %ci %s' ${MW3FULL}..HEAD 2>&1); if [ -z "$OUT" ]; then echo "commits_beyond_MW3_count=0 MW4_PORT_COMMIT_PRESENT=NO"; else printf '%s\n' "$OUT"; echo "commits_beyond_MW3_count=$(git -C ~/nf-port-mw4 log --oneline ${MW3FULL}..HEAD 2>/dev/null | wc -l) MW4_PORT_COMMIT_PRESENT=YES_OR_CHECK"; fi
  echo "prior_EE1330_check_HEAD_was=3be281c_no_MW4_commit comparison_done_above"
else echo "nf-port-mw4_ABSENT"; fi

echo "=== 4 PORT MW-3 worktree ~/nf-port-mw3 ==="
if [ -d ~/nf-port-mw3 ]; then
  echo "branch=$(git -C ~/nf-port-mw3 branch --show-current 2>&1)"
  echo "HEAD=$(git -C ~/nf-port-mw3 rev-parse HEAD 2>&1)"
  git -C ~/nf-port-mw3 log -1 --format='%H %ci %s' 2>&1
  S3=$(git -C ~/nf-port-mw3 status --porcelain 2>&1); if [ -z "$S3" ]; then echo "port_mw3_status=CLEAN count=0"; else echo "port_mw3_status=DIRTY"; printf '%s\n' "$S3"; echo "port_mw3_dirty_count=$(printf '%s\n' "$S3" | wc -l)"; fi
else echo "nf-port-mw3_ABSENT"; fi

echo "=== 5 OTHER nf-mw1 nf-mw2 nf-mw3 nf-mw4 nf-tune ==="
for d in nf-mw1 nf-mw2 nf-mw3 nf-mw4 nf-tune; do
  p=~/$d
  if [ -d "$p" ]; then
    echo "--- WT $d branch=$(git -C $p branch --show-current 2>&1) HEAD=$(git -C $p rev-parse HEAD 2>&1)"
    S=$(git -C $p status --porcelain 2>&1); if [ -z "$S" ]; then echo "WT_${d}_status=CLEAN count=0"; else echo "WT_${d}_status=DIRTY count=$(printf '%s\n' "$S" | wc -l)"; printf '%s\n' "$S" | head -30; fi
  else echo "--- WT $d ABSENT"; fi
done
echo "--- all nf-* dirs summary (names only) ---"
ls -d ~/nf-* 2>&1 | head -80; echo "nf_dirs_end"

echo "=== 6 REBASE-NEEDED SEARCH ==="
echo "nf_repo_md_count=$(grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git --include='*.md' 2>/dev/null | head -20; echo "nf_repo_md_end"
echo "nf_repo_all_files_count=$(grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | wc -l)"
echo "hub_home_md_count=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=1 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=1 --include='*.md' 2>/dev/null | head -20; echo "hub_home_md_end"
# DEV-LOOP logs on hub if any
find ~ -maxdepth 2 -iname '*DEV-LOOP*' 2>/dev/null | head -20; echo "devloop_find_end"
echo "REBASE_NEEDED_TOTAL_REPORTED_SEPARATELY_ABOVE"

echo "=== 7 JENKINS ON-DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "JDIR=$JDIR nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20; echo "builds_end"
  LATEST=$(ls "$JDIR/builds" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1); echo "latest_build_number=$LATEST"
  if [ -n "$LATEST" ] && [ -f "$JDIR/builds/$LATEST/build.xml" ]; then
    echo "latest_build_result=$(grep -o '<result>[^<]*</result>' $JDIR/builds/$LATEST/build.xml 2>/dev/null | head -1)"
    echo "latest_build_timestamp=$(grep -o '<timestamp>[^<]*</timestamp>' $JDIR/builds/$LATEST/build.xml 2>/dev/null | head -1)"
    echo "latest_build_duration=$(grep -o '<duration>[^<]*</duration>' $JDIR/builds/$LATEST/build.xml 2>/dev/null | head -1)"
    grep -aE 'E2E-SUMMARY|passed, .* failed' "$JDIR/builds/$LATEST/log" 2>/dev/null | tail -3
  fi
else echo "JENKINS_DIR_ABSENT $JDIR"; ls /var/lib/jenkins/jobs/ 2>&1 | head -20; fi

echo "=== 8 AWSBOX STAGING VIA HUB (single attempt) ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; echo NF_SHIP_EE_tokens:; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo NF_SHIP_EE_grep_count:; grep -c NF_SHIP_EE ~/fox-phext-launch/site/index.html' 2>&1 | head -30
echo "awsbox_attempt_done exit_status_of_pipeline_above_not_reliable_see_output"

echo "=== 9 LIVE PROCESSES demo73/port/consumer ==="
ps aux 2>&1 | grep -iE 'demo73|nf-port|consumer' | grep -v grep | head -40; echo "ps_specific_end"
echo "ps_demo73_nfport_consumer_count=$(ps aux 2>&1 | grep -iE 'demo73|nf-port|consumer' | grep -v grep | wc -l)"
echo "ps_broad_port_word_count_note: pattern port alone would match unrelated, not used"
ps aux 2>&1 | grep -iE 'demo73|port-mw|consumer' | grep -v grep | wc -l

echo "=== 10/11 INBOX NEW SINCE 2026-11-28 11:02 CST ==="
CUT=$(TZ='America/Chicago' date -d '2026-11-28 11:02:00' +%s); echo "cutoff_unix=$CUT cutoff_cst=2026-11-28 11:02:00 CST"
for d in /chat/penelope/inbox /chat/grok/inbox; do
  echo "--- DIR $d ---"
  if [ -d "$d" ]; then
    echo "files_newer_than_cutoff:"
    find "$d" -type f -printf '%T@ %TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | awk -v cut="$CUT" '$1>cut' | sort -n; echo "newer_end empty_above=zero_new_files"
    echo "newer_count=$(find "$d" -type f -printf '%T@\n' 2>/dev/null | awk -v cut="$CUT" '$1>cut' | wc -l)"
    echo "newest_3:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -4
  else echo "DIR_ABSENT $d"; fi
done

echo "=== FINAL EE / LOAD END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_END=$EE2 EE_START=$EE"
echo "load_end:"; cat /proc/loadavg; uptime
echo "=== DONE ==="
