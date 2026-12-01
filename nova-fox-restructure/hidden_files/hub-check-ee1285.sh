#!/bin/bash
# Read-only verifier EE1285 - Nova Fox playtest-fix legs. Runs ON aletheia-core.
# No edits/commits/push/merge/stamp/stage, no credential files, no Jenkins API/trigger.
# Only git fetch origin exo (allowed).
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
BASE=d53e173396cc6e6ceeef0067864e542b9bd6d612
CUT='2026-11-28 11:41:00 UTC'
CUT_UNIX=$(date -u -d "$CUT" +%s 2>/dev/null)
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"
echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"
echo "EE_NOW_START=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 05:41:00 CST cutoff_unix=$CUT_UNIX base=$BASE"

echo "=== 4 LIVE PROCESSES START ==="
ps aux 2>&1 | grep -E 'compose|demo71|jenkins|node|python|chromium|nf-g|nf-repo|demo69|F-GROK' | grep -v grep | head -120; echo "ps_start_done"
echo "--- leg-specific ---"
ps aux 2>&1 | grep -E 'nf-g7|nf-g8|nf-g9|nf-g10|nf-g10b|nf-g13|nf-g14|demo71' | grep -v grep | head -60; echo "ps_leg_done empty_above=none_matching"

echo "=== 2 ORIGIN/EXO AFTER FETCH ==="
cd ~/nf-repo 2>&1 || echo "ERROR_NO_NF_REPO"
echo "git_fetch:"; git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_full=$(git rev-parse origin/exo 2>&1)"
echo "nf_repo_HEAD=$(git rev-parse HEAD 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "--- commits since base on origin/exo ---"
git log --format='%H %ci %s' $BASE..origin/exo 2>&1 | head -100; echo "since_base_origin_done empty_above=zero"
echo "--- recent origin/exo log -8 ---"
git log origin/exo -8 --format='%H %ci %s' 2>&1 | head -20
echo "--- commits since cutoff 2026-11-28 05:41 CST (11:41 UTC) on any ref ---"
git log --all --since='2026-11-28 11:41:00 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_cutoff_done empty_above=zero"
echo "--- all refs ---"
git for-each-ref --format='%(refname) %(objectname) %(committerdate:iso8601)' 2>&1 | head -80
echo "--- nf-repo status ---"
git -C ~/nf-repo status --porcelain 2>&1 | head -100; echo "nf_repo_status_end empty_above=clean"
echo "worktree_list:"; git -C ~/nf-repo worktree list 2>&1

echo "=== 3 LEG WORKTREES nf-g* ==="
echo "glob_nf_g:"; ls -d ~/nf-g* 2>&1; echo "glob_done"
echo "glob_nf_all:"; ls -d ~/nf-* 2>&1 | head -60
for w in ~/nf-g7 ~/nf-g8 ~/nf-g9 ~/nf-g10 ~/nf-g10b ~/nf-g13 ~/nf-g14; do
  echo "--- LEG $w ---"
  if [ -d "$w" ]; then
    echo "exists=yes"
    echo "HEAD=$(git -C "$w" rev-parse HEAD 2>&1) short=$(git -C "$w" rev-parse --short HEAD 2>&1) branch=$(git -C "$w" branch --show-current 2>&1)"
    echo "commits_ahead_of_base:"
    git -C "$w" log --format='%H %ci %s' $BASE..HEAD 2>&1 | head -40; echo "ahead_done_$w empty_above=zero"
    echo "status_porcelain:"
    git -C "$w" status --porcelain 2>&1 | head -100; echo "status_end empty_above=clean"
    echo "status_short:"
    git -C "$w" status 2>&1 | head -30
    echo "demo71_check:"
    if [ -d "$w/builds/demo71" ]; then echo "demo71_dir_exists=yes"; ls -lt "$w/builds/demo71" 2>&1 | head -20; if [ -f "$w/builds/demo71/index.html" ]; then sha256sum "$w/builds/demo71/index.html"; stat -c '%s %y %n' "$w/builds/demo71/index.html"; grep -o 'NF_SHIP_EE:[0-9]*' "$w/builds/demo71/index.html" 2>&1 | sort | uniq -c; else echo "demo71_index_ABSENT"; fi; else echo "demo71_dir_exists=no"; fi
    echo "builds_list:"; ls -lt "$w/builds/" 2>&1 | head -12
    echo "files_newer_than_cutoff:"
    timeout 20 find "$w" -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "newer_done empty_above=zero"
  else
    echo "exists=no ABSENT $w"
  fi
done
echo "--- any other nf-g* not in expected list ---"
for w in ~/nf-g*; do echo "OTHER_G $w HEAD=$(git -C "$w" rev-parse HEAD 2>&1) branch=$(git -C "$w" branch --show-current 2>&1)"; git -C "$w" log --format='%H %ci %s' $BASE..HEAD 2>&1 | head -20; git -C "$w" status --porcelain 2>&1 | head -40; done; echo "other_g_done"

echo "=== 8 MERGE-REQUEST / MERGE-READY EVIDENCE ==="
echo "grep_merge_request_in_legs_and_repo:"
grep -rn 'MERGE REQUEST\|MERGE-READY\|merge-ready\|merge_ready' ~/nf-repo ~/nf-g7 ~/nf-g8 ~/nf-g9 ~/nf-g10 ~/nf-g10b ~/nf-g13 ~/nf-g14 --exclude-dir=.git 2>/dev/null | head -80; echo "mr_grep_done empty_above=zero"
echo "home_md_newer_and_list:"
ls -lt ~/ *.md 2>&1 | head -40
timeout 20 find ~ -maxdepth 2 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "home_newer_done empty_above=zero"
echo "leg_home_files:"
for w in ~/nf-g7 ~/nf-g8 ~/nf-g9 ~/nf-g10 ~/nf-g10b ~/nf-g13 ~/nf-g14; do ls -la "$w" 2>&1 | head -30; echo "---"; done

echo "=== 5 REBASE-NEEDED ==="
echo "count_nf_repo=$(grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -60; echo "REBASE_NF_REPO_DONE no_lines_above=zero"
for w in ~/nf-g* ~/nf-a2-*; do if [ -d "$w" ]; then c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "WORKTREE $w count=$c"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -20; fi; done; echo "REBASE_WORKTREES_DONE"
echo "count_home_md=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -60; echo "REBASE_HOME_MD_DONE no_lines_above=zero"

echo "=== 6 JENKINS ON-DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -30
  for n in 40 41 42 43; do
    if [ -d "$JDIR/builds/$n" ]; then echo "BUILD${n}_EXISTS"; grep -oE '<(building|result|duration|timestamp)>[^<]*</[^>]+>' "$JDIR/builds/$n/build.xml" 2>&1 | head -10; stat -c '%s %y %n' "$JDIR/builds/$n/build.xml" 2>&1; else echo "BUILD${n}_ABSENT"; fi
  done
else echo "ERROR_JENKINS_JOB_DIR_NOT_FOUND $JDIR"; fi

echo "=== 7 AWSBOX STAGING VIA HUB ROUTE ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -20
echo "awsbox_done exit=$?"

echo "=== 4b LIVE PROCESSES END ==="
ps aux 2>&1 | grep -E 'nf-g7|nf-g8|nf-g9|nf-g10|nf-g10b|nf-g13|nf-g14|demo71' | grep -v grep | head -60; echo "ps_end_leg_done empty_above=none_matching"
cat /proc/loadavg; uptime


echo "=== 3b A2 LEG WORKTREES nf-a2-* ==="
for w in ~/nf-a2-*; do
  [ -d "$w" ] || continue
  echo "--- A2LEG $w ---"
  echo "HEAD=$(git -C "$w" rev-parse HEAD 2>&1) branch=$(git -C "$w" branch --show-current 2>&1)"
  echo "ahead_count=$(git -C "$w" rev-list --count $BASE..HEAD 2>&1)"
  git -C "$w" log --format='%H %ci %s' $BASE..HEAD 2>&1 | head -20; echo "a2_ahead_done empty_above=zero"
  echo "status_porcelain:"; git -C "$w" status --porcelain 2>&1 | head -60; echo "a2_status_end empty_above=clean"
  if [ -d "$w/builds/demo71" ]; then echo "demo71_dir_exists=yes"; ls -lt "$w/builds/demo71" 2>&1 | head -10; else echo "demo71_dir_exists=no"; fi
done
echo "a2_legs_done"
echo "demo71_anywhere_check:"
timeout 30 find ~/nf-repo ~/nf-g* ~/nf-a2-* -maxdepth 3 -type d -name demo71 2>/dev/null; echo "demo71_find_done empty_above=none_anywhere"

echo "=== 9 GROK PACKET 4 / PLAYTEST MAIL ==="
for d in /chat/grok/inbox /chat/grok/outbox /chat/penelope/inbox; do
  echo "--- MAILDIR $d ---"
  if [ -d "$d" ]; then
    ls -lt "$d" 2>&1 | head -30
    echo "packet4_grep_count=$(grep -rl 'Packet 4' "$d" 2>/dev/null | wc -l)"
    grep -rn 'Packet 4' "$d" 2>/dev/null | head -40; echo "packet4_grep_done empty_above=zero"
    echo "playtest_grep_count=$(grep -rl 'playtest' "$d" 2>/dev/null | wc -l)"
    grep -rln 'playtest' "$d" 2>/dev/null | head -20; echo "playtest_list_done"
    echo "files_newer_than_cutoff:"
    timeout 20 find "$d" -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "mail_newer_done empty_above=zero"
  else echo "MAILDIR_ABSENT $d"; fi
done
echo "grok_packet4_done"

echo "=== 1b SNAPSHOT END / EE ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "load_end:"; cat /proc/loadavg; uptime

echo "=== 10 ALL NF-* WORKTREES ENUMERATION ==="
BASE=d53e173396cc6e6ceeef0067864e542b9bd6d612
for w in ~/nf-*; do
  [ -d "$w" ] || continue
  echo "--- WT $w ---"
  echo "HEAD=$(git -C "$w" rev-parse HEAD 2>&1) branch=$(git -C "$w" branch --show-current 2>&1)"
  echo "ahead_count=$(git -C "$w" rev-list --count $BASE..HEAD 2>&1)"
  git -C "$w" log --format='%H %ci %s' $BASE..HEAD 2>&1 | head -40; echo "wt_ahead_done empty_above=zero"
  echo "status_porcelain:"; git -C "$w" status --porcelain 2>&1 | head -100; echo "wt_status_end empty_above=clean"
  echo "files_newer_than_cutoff:"
  timeout 20 find "$w" -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "wt_newer_done empty_above=zero"
done
echo "all_nf_worktrees_done"

echo "=== 11 DEMO71 ANYWHERE + DEMO69 IDENTITY + UNIT EVIDENCE ==="
echo "demo71_find:"
timeout 40 find ~/nf-* -maxdepth 4 -type d -name demo71 2>/dev/null; echo "demo71_find_done empty_above=none"
for d in $(timeout 40 find ~/nf-* -maxdepth 4 -type d -name demo71 2>/dev/null); do
  echo "--- DEMO71 $d ---"
  ls -lt "$d" 2>&1 | head -30
  if [ -f "$d/index.html" ]; then sha256sum "$d/index.html"; stat -c '%s %y %n' "$d/index.html"; echo "nf_ship_count:"; grep -o 'NF_SHIP_EE:[0-9]*' "$d/index.html" 2>&1 | sort | uniq -c; else echo "demo71_index_ABSENT"; fi
  echo "unit_evidence_in_demo71:"; ls -lt "$d"/*.log "$d"/*test* 2>&1 | head -30
done
echo "demo69_identity_check_expected=0aaf7829da13fe4d5b33bbd06e3f073ab5f7fe92a2b96080bcd78e0bb7cdf6a4"
for w in ~/nf-*; do
  [ -d "$w" ] || continue
  if [ -f "$w/builds/demo69/index.html" ]; then echo "DEMO69 $w $(sha256sum "$w/builds/demo69/index.html" 2>&1)"; fi
  if [ -f "$w/builds/demo71/index.html" ]; then echo "DEMO71IDX $w $(sha256sum "$w/builds/demo71/index.html" 2>&1)"; stat -c '%s %y' "$w/builds/demo71/index.html"; grep -o 'NF_SHIP_EE:[0-9]*' "$w/builds/demo71/index.html" | sort | uniq -c; fi
done
echo "unit_test_evidence_newer_than_cutoff:"
timeout 40 find ~/nf-* -maxdepth 5 -type f -newermt "$CUT" \( -iname '*test*' -o -iname '*.log' -o -iname '*evidence*' -o -iname '*fixture*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "unit_evidence_done empty_above=zero"
echo "fixture_verification_grep:"
grep -rn 'fixture' ~/nf-gfix* ~/nf-* --exclude-dir=.git 2>/dev/null | head -80; echo "fixture_grep_done empty_above=zero"
timeout 30 find ~ -maxdepth 3 -type f -newermt "$CUT" \( -iname '*fixture*' -o -iname '*verify*' -o -iname '*.log' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100; echo "home_fixture_newer_done empty_above=zero"

echo "=== 12 JENKINS 41/42 DETAIL ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
for n in 41 42; do
  if [ -d "$JDIR/builds/$n" ]; then echo "BUILD${n}_EXISTS"; grep -oE '<(building|result|duration|timestamp)>[^<]*</[^>]+>' "$JDIR/builds/$n/build.xml" 2>&1 | head -10; echo "log_tail:"; tail -40 "$JDIR/builds/$n/log" 2>&1 | head -60; else echo "BUILD${n}_ABSENT"; fi
done

echo "=== 13 REBASE-NEEDED TOTAL ==="
total=0
for w in ~/nf-*; do [ -d "$w" ] || continue; c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "REBASE $w count=$c"; total=$((total+c)); done
echo "REBASE_TOTAL_WORKTREES=$total"
echo "REBASE_HOME_MD_TOTAL=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"

echo "=== 14 PROCESSES END COMPOSE ==="
ps aux 2>&1 | grep -E 'compose|demo71|jenkins|node|python|chromium' | grep -v grep | head -120; echo "ps_compose_end_done"

echo "=== DONE ==="
