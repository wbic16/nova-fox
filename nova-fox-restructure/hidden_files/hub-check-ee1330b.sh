#!/bin/bash
# Read-only verifier EE1330b - Nova Fox. Runs ON aletheia-core.
# No edits/commits/push/merge/stamp/stage, no Jenkins trigger/API, no credential files.
set +e
echo "=== 1 EE / DATE / LOAD ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
cat /proc/loadavg; uptime

echo "=== 2 NF-REPO EXO TIP / HEAD / STATUS ==="
git -C ~/nf-repo ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
TIP=$(git -C ~/nf-repo ls-remote origin exo 2>/dev/null | awk '{print $1}')
echo "exo_tip=$TIP"
echo "local_HEAD=$(git -C ~/nf-repo rev-parse HEAD 2>&1)"
echo "local_branch=$(git -C ~/nf-repo branch --show-current 2>&1)"
echo "local_origin_exo=$(git -C ~/nf-repo rev-parse origin/exo 2>&1)"
echo "tracked_modifications_count=$(git -C ~/nf-repo status --porcelain 2>/dev/null | grep -vc '^??')"
echo "tracked_modifications:"; git -C ~/nf-repo status --porcelain 2>&1 | grep -v '^??'; echo "tracked_end"
echo "untracked_count=$(git -C ~/nf-repo status --porcelain 2>/dev/null | grep -c '^??')"
echo "untracked_list:"; git -C ~/nf-repo status --porcelain 2>&1 | grep '^??'; echo "untracked_end"
echo "all_branches:"; git -C ~/nf-repo branch -a 2>&1 | head -80; echo "branches_end"
echo "git_worktree_list:"; git -C ~/nf-repo worktree list --porcelain 2>&1; echo "worktree_list_end"

echo "=== 3 COMMITS BEYOND 969e9c3 ==="
CANON=969e9c3c803c84004b827142083fe091925e7870
echo "canonical=$CANON tip_equals_canonical:"; [ "$TIP" = "$CANON" ] && echo YES || echo NO
if git -C ~/nf-repo cat-file -e "$TIP" 2>/dev/null; then OUT=$(git -C ~/nf-repo log --oneline $CANON..$TIP 2>&1); if [ -z "$OUT" ]; then echo "commits_beyond_canonical_count=0"; else echo "$OUT"; echo "commits_beyond_canonical_count=$(printf '%s\n' "$OUT" | wc -l)"; fi; else echo "commits_beyond=UNKNOWN_TIP_ABSENT"; fi
echo "recent_refs_all:"; git -C ~/nf-repo for-each-ref --sort=-committerdate --format='%(refname) %(objectname) %(committerdate:iso8601) %(subject)' 2>&1 | head -60; echo "refs_end"
echo "reflog_head:"; git -C ~/nf-repo reflog -5 --date=iso 2>&1 | head -20; echo "reflog_end"

echo "=== 4 ALL ~/nf-* WORKTREES ==="
for p in ~/nf-*; do
  [ -d "$p" ] || continue
  d=$(basename "$p")
  if [ -d "$p/.git" ] || [ -f "$p/.git" ]; then
    echo "--- WT $d path=$p branch=$(git -C $p branch --show-current 2>&1) HEAD=$(git -C $p rev-parse HEAD 2>&1)"
    S=$(git -C $p status --porcelain 2>&1); if [ -z "$S" ]; then echo "WT_${d}_status=CLEAN count=0"; else echo "WT_${d}_status=DIRTY count=$(printf '%s\n' "$S" | wc -l)"; printf '%s\n' "$S" | head -40; fi
    echo "WT_${d}_log_oneline_3:"; git -C $p log --oneline -3 2>&1
    echo "WT_${d}_commits_beyond_969e9c3:"; git -C $p log --oneline 969e9c3c803c84004b827142083fe091925e7870..HEAD 2>&1 | head -20; echo "WT_${d}_beyond_count=$(git -C $p log --oneline 969e9c3c803c84004b827142083fe091925e7870..HEAD 2>/dev/null | wc -l)"
  else
    echo "--- DIR $d path=$p NOT_A_GIT_WORKTREE ls:"; ls -la "$p" 2>&1 | head -20
  fi
done
echo "nf_star_listing:"; ls -ld ~/nf-* 2>&1; echo "nf_star_end"

echo "=== 5 ANCESTOR CHECKS vs EXO TIP ==="
REF="$TIP"; git -C ~/nf-repo cat-file -e "$REF" 2>/dev/null || REF="origin/exo"
echo "ancestor_ref=$REF"
for c in 3024259 9d58ec3 ecc7306 a4cda5f; do
  FOUND=""
  for p in ~/nf-repo ~/nf-*; do [ -d "$p" ] || continue; if git -C "$p" cat-file -e "$c" 2>/dev/null; then FOUND="$p"; break; fi; done
  if [ -n "$FOUND" ]; then
    FULL=$(git -C "$FOUND" rev-parse "$c" 2>&1); echo "commit_$c full=$FULL found_in=$FOUND subject=$(git -C "$FOUND" log -1 --format=%s $c 2>&1)"
    if git -C ~/nf-repo cat-file -e "$c" 2>/dev/null; then if git -C ~/nf-repo merge-base --is-ancestor "$c" "$REF" 2>/dev/null; then echo "ancestor_${c}_vs_exo=YES"; else echo "ancestor_${c}_vs_exo=NO"; fi; else echo "ancestor_${c}_vs_exo=UNKNOWN_NOT_IN_NF_REPO"; fi
  else echo "commit_$c NOT_FOUND_ANYWHERE"; fi
done

echo "=== 6 LIVE PROCESSES ==="
ps aux 2>&1 | grep -iE 'demo73|demo74|nf-mw|nf-port|port|consumer' | grep -v grep | head -40; echo "ps_port_demo_end"
echo "ps_port_demo_count=$(ps aux 2>&1 | grep -iE 'demo73|demo74|nf-mw|nf-port|consumer' | grep -v grep | wc -l)"
ps aux 2>&1 | grep -iE 'jenkins|cdp_test|nova-fox' | grep -v grep | head -20; echo "ps_broad_end"
cat /proc/loadavg

echo "=== 7 REBASE-NEEDED ==="
echo "nf_repo_count=$(grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | wc -l)"; grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -20
TOTAL=0; for p in ~/nf-*; do [ -d "$p" ] || continue; C=$(grep -rn 'REBASE-NEEDED' "$p" --exclude-dir=.git 2>/dev/null | wc -l); echo "rebase_$(basename $p)_count=$C"; TOTAL=$((TOTAL+C)); grep -rn 'REBASE-NEEDED' "$p" --exclude-dir=.git 2>/dev/null | head -10; done; echo "rebase_all_nf_star_total=$TOTAL"
echo "rebase_home_md_count=$(grep -rn 'REBASE-NEEDED' ~/*.md 2>/dev/null | wc -l)"; grep -rn 'REBASE-NEEDED' ~/*.md 2>/dev/null | head -20; echo "rebase_end"

echo "=== 8 JENKINS ON-DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
echo "JDIR=$JDIR nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20; echo "builds_end"
LATEST=$(ls "$JDIR/builds" 2>/dev/null | sort -n | tail -1); echo "latest_build_number=$LATEST"
if [ -n "$LATEST" ] && [ -f "$JDIR/builds/$LATEST/build.xml" ]; then echo "latest_result=$(grep -o '<result>[^<]*</result>' $JDIR/builds/$LATEST/build.xml 2>/dev/null | head -1) latest_timestamp=$(grep -o '<timestamp>[^<]*</timestamp>' $JDIR/builds/$LATEST/build.xml 2>/dev/null | head -1)"; grep -iE 'E2E-SUMMARY|passed.*failed' "$JDIR/builds/$LATEST/log" 2>/dev/null | tail -3; fi
echo "builds_gt51_count=$(for b in $(ls "$JDIR/builds" 2>/dev/null | sort -n); do [ "$b" -gt 51 ] 2>/dev/null && echo $b; done | wc -l)"
for b in $(ls "$JDIR/builds" 2>/dev/null | sort -n); do if [ "$b" -gt 51 ] 2>/dev/null; then echo "BUILD_GT51 $b result=$(grep -o '<result>[^<]*</result>' $JDIR/builds/$b/build.xml 2>/dev/null | head -1)"; fi; done; echo "gt51_end"

echo "=== 9 AWSBOX STAGING VIA HUB (single attempt) ==="
timeout 25 ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html 2>&1; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html 2>&1; echo TOKEN_COUNT=$(grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html 2>/dev/null | wc -l); grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html 2>&1 | sort | uniq -c' 2>&1 | head -30
echo "awsbox_attempt_done"

echo "=== 10 GROK INBOX penelope ==="
echo "threshold: newer than 2026-11-28 10:57:00 CST = 16:57:00 UTC"
ls -l --time-style=full-iso /chat/penelope/inbox/20261128T165725Z-grok-demo72-aggression-tuning.md /chat/penelope/inbox/20261128T165726Z-grok-gameplay-round-coordination.md 2>&1
echo "exists_aggression:"; [ -f /chat/penelope/inbox/20261128T165725Z-grok-demo72-aggression-tuning.md ] && echo YES || echo NO
echo "exists_coordination:"; [ -f /chat/penelope/inbox/20261128T165726Z-grok-gameplay-round-coordination.md ] && echo YES || echo NO
echo "files_newer_than_1057_CST:"
find /chat/penelope/inbox/ -maxdepth 1 -type f -newermt '2026-11-28 16:57:00 UTC' -printf '%T@ %TY-%Tm-%Td %TH:%TM:%TS %TZ %f\n' 2>&1 | sort -n; echo "newer_end"
echo "headers_of_two:"
head -5 /chat/penelope/inbox/20261128T165725Z-grok-demo72-aggression-tuning.md 2>&1; echo "---"
head -5 /chat/penelope/inbox/20261128T165726Z-grok-gameplay-round-coordination.md 2>&1; echo "headers_end"
echo "also_check_grok_inbox_dir:"
find /chat/grok/inbox/ -maxdepth 1 -type f -newermt '2026-11-28 16:57:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %f\n' 2>&1 | sort; echo "grok_inbox_newer_end"

echo "=== 11 NEW FILES IN NF-REPO SINCE 10:58 CST (16:58 UTC) / PORT MW-3 ==="
echo "find_newer_than_1658UTC_in_nf_repo_excl_git:"
find ~/nf-repo -path ~/nf-repo/.git -prune -o -type f -newermt '2026-11-28 16:58:00 UTC' -print 2>&1 | head -60; echo "new_files_count=$(find ~/nf-repo -path ~/nf-repo/.git -prune -o -type f -newermt '2026-11-28 16:58:00 UTC' -print 2>/dev/null | wc -l)"
echo "find_newer_in_all_nf_star_excl_git:"
for p in ~/nf-*; do [ -d "$p" ] || continue; C=$(find "$p" -path "$p/.git" -prune -o -type f -newermt '2026-11-28 16:58:00 UTC' -print 2>/dev/null | wc -l); echo "new_files_$(basename $p)=$C"; find "$p" -path "$p/.git" -prune -o -type f -newermt '2026-11-28 16:58:00 UTC' -print 2>/dev/null | head -20; done; echo "new_nf_star_end"
echo "port_mw3_grep_nf_repo:"; grep -rn -iE 'PORT MW-3|PORT-MW-3|MW-3.*merge request|merge request.*MW-3' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -30; echo "port_grep_count=$(grep -rn -iE 'PORT MW-3|PORT-MW-3' ~/nf-repo --exclude-dir=.git 2>/dev/null | wc -l)"
echo "home_md_newer:"; find ~ -maxdepth 1 -type f -newermt '2026-11-28 16:58:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %f\n' 2>&1 | sort; echo "home_newer_end"
echo "nf_dirs_mtime:"; ls -ld --time-style=full-iso ~/nf-* 2>&1; echo "nf_mtime_end"

echo "=== FINAL ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 )); echo "now_unix_end=$NOW2 EE_NOW_END=$EE2"; cat /proc/loadavg
echo "=== DONE ==="
