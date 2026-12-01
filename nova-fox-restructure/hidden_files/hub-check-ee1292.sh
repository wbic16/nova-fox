#!/bin/bash
# Read-only verifier EE1292 - Nova Fox dev loop. Runs ON aletheia-core.
# No edits/commits/push/merge/stamp/stage, no credential files, no Jenkins API/trigger.
# Only permitted mutation: git fetch origin exo in ~/nf-repo.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
CUT_UTC='2026-11-28 12:24:00 UTC'
CUT_LABEL='2026-11-28 06:24 CST'
EXPECTED_DEMO69='0aaf7829da13fe4d5b33bbd06e3f073ab5f7fe92a2b96080bcd78e0bb7cdf6a4'
EXPECTED_AWSBOX_SHA='4f1fe9875d354689dc950a553f6cda6050ec1700624bb27d99996baea44dcafc'
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_START=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT_UTC ($CUT_LABEL, EE1290 snapshot / Composition FINAL reference)"

echo "=== 1 FETCH + ORIGIN/EXO + NF-REPO HEAD/STATUS ==="
cd ~/nf-repo 2>&1; echo "fetch_nf_repo:"; git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git -C ~/nf-repo rev-parse origin/exo 2>&1)"
git -C ~/nf-repo log -5 --format='%H %ci %s' origin/exo 2>&1
echo "nf_repo_HEAD=$(git -C ~/nf-repo rev-parse HEAD 2>&1) branch=$(git -C ~/nf-repo branch --show-current 2>&1)"
echo "--- nf-repo status porcelain ---"
git -C ~/nf-repo status --porcelain 2>&1 | head -60
echo "status_end"
git -C ~/nf-repo status -sb 2>&1 | head -20
echo "--- worktree list (nf-repo) ---"
git -C ~/nf-repo worktree list 2>&1

echo "=== 2 NF-GFIX WORKTREE ==="
echo "branch=$(git -C ~/nf-gfix branch --show-current 2>&1)"
echo "HEAD=$(git -C ~/nf-gfix rev-parse HEAD 2>&1)"
echo "HEAD_short=$(git -C ~/nf-gfix rev-parse --short HEAD 2>&1)"
echo "expected_tip_prefix=cd88395"
echo "--- is cd88395 resolvable? ---"
git -C ~/nf-gfix rev-parse --verify cd88395 2>&1; echo "verify_cd88395_exit=$?"
git -C ~/nf-gfix rev-parse cd88395 2>&1
echo "--- HEAD == cd88395 ? ---"
if [ "$(git -C ~/nf-gfix rev-parse HEAD 2>/dev/null)" = "$(git -C ~/nf-gfix rev-parse cd88395 2>/dev/null)" ]; then echo "HEAD_EQUALS_CD88395=YES"; else echo "HEAD_EQUALS_CD88395=NO"; fi
echo "--- commits cd88395..HEAD (empty = not moved) ---"
git -C ~/nf-gfix log --format='%H %ci %an %s' cd88395..HEAD 2>&1
echo "cd88395_to_HEAD_done"
echo "--- log -15 ---"
git -C ~/nf-gfix log -15 --format='%H %ci %an %s' 2>&1
echo "--- status porcelain ---"
git -C ~/nf-gfix status --porcelain 2>&1
echo "status_end empty_above=clean"
git -C ~/nf-gfix status -sb 2>&1 | head -40
echo "--- diff stat unstaged ---"
git -C ~/nf-gfix diff --stat 2>&1 | head -100
echo "--- diff stat staged ---"
git -C ~/nf-gfix diff --cached --stat 2>&1 | head -100
echo "--- diff name-status unstaged+staged ---"
git -C ~/nf-gfix diff --name-status 2>&1 | head -100
git -C ~/nf-gfix diff --cached --name-status 2>&1 | head -100

echo "=== 3 DEMO71 + DEMO69 IN NF-GFIX ==="
for p in ~/nf-gfix/builds/demo71/index.html; do
  if [ -f "$p" ]; then echo "DEMO71 $p"; sha256sum "$p" 2>&1; stat -c '%s %y %n' "$p" 2>&1; echo "NF_SHIP_EE_values_demo71:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; echo "NF_SHIP_EE_grep_c_demo71=$(grep -c 'NF_SHIP_EE' "$p" 2>&1)"; else echo "DEMO71_ABSENT $p"; fi
done
ls -l ~/nf-gfix/builds/demo71/ 2>&1 | head -40
for w in ~/nf-gfix ~/nf-repo; do
  if [ -f "$w/builds/demo69/index.html" ]; then echo "DEMO69 $w/builds/demo69/index.html"; sha256sum "$w/builds/demo69/index.html" 2>&1; stat -c '%s %y %n' "$w/builds/demo69/index.html" 2>&1; echo "expected_demo69=$EXPECTED_DEMO69"; if [ "$(sha256sum "$w/builds/demo69/index.html" 2>/dev/null | awk '{print $1}')" = "$EXPECTED_DEMO69" ]; then echo "DEMO69_BYTE_IDENTITY=YES $w"; else echo "DEMO69_BYTE_IDENTITY=NO $w"; fi; grep -o 'NF_SHIP_EE:[0-9]*' "$w/builds/demo69/index.html" 2>&1 | sort | uniq -c; fi
done

echo "=== 4 JENKINS ON-DISK nova-fox-e2e (no API, no credentials) ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  for n in 43 44 45; do
    if [ -d "$JDIR/builds/$n" ]; then
      echo "--- BUILD $n EXISTS ---"
      stat -c '%s %y %n' "$JDIR/builds/$n/build.xml" 2>&1
      grep -a -E '<result>|<duration>|<timestamp>|<building>' "$JDIR/builds/$n/build.xml" 2>&1 | head -20
      if [ -f "$JDIR/builds/$n/log" ]; then
        stat -c '%s %y %n' "$JDIR/builds/$n/log" 2>&1
        echo "E2E_LINES_BUILD$n:"; grep -aE 'E2E-BEGIN|E2E-SUMMARY|E2E-END' "$JDIR/builds/$n/log" 2>&1
        echo "FAIL_LIST_BUILD$n:"; grep -a 'FAIL' "$JDIR/builds/$n/log" 2>&1
        echo "fail_list_done_build$n"
        echo "TAIL_BUILD$n:"; tail -20 "$JDIR/builds/$n/log" 2>&1
      else echo "LOG_ABSENT_BUILD$n"; fi
    else echo "BUILD${n}_ABSENT"; fi
  done
else echo "JENKINS_DIR_ABSENT $JDIR"; ls /var/lib/jenkins/jobs/ 2>&1 | head -20; fi
echo "--- /tmp nf-e2e dirs ---"
ls -ld /tmp/nf-e2e-* 2>&1 | tail -20

echo "=== 5 FIXTURE VERIFICATION SEARCH (newer than cutoff) ==="
echo "cutoff=$CUT_UTC"
echo "--- 5a files newer than cutoff in hub home, nf-* worktrees, /tmp (names only, capped) ---"
find ~ /tmp -maxdepth 4 -type f -newermt "$CUT_UTC" 2>/dev/null | grep -iE 'fixture|fv|F-GROK|F-GAME|verif' | head -100
echo "newer_fixture_named_files_done empty=none_by_name"
echo "--- 5b grep newer files content for F-GROK-7..14 / F-GAME-3/4/5 with PASS/FAIL ---"
# Search all files newer than cutoff under home/nf-*/tmp for fixture IDs + verdict words
TMPOUT=/tmp/hub-check-ee1292-fixture-hits.txt
: > "$TMPOUT"
find ~ /tmp -type f -newermt "$CUT_UTC" 2>/dev/null | head -2000 | while read f; do
  case "$f" in */.git/*) continue;; esac
  if grep -a -q -E 'F-GROK-(7|8|9|10|11|12|13|14)|F-GAME-(3|4|5)' "$f" 2>/dev/null; then
    echo "FILE_WITH_FIXTURE_ID_NEWER: $f" >> "$TMPOUT"
    grep -a -n -E 'F-GROK-(7|8|9|10|11|12|13|14)|F-GAME-(3|4|5)' "$f" 2>/dev/null | head -20 >> "$TMPOUT"
  fi
done
cat "$TMPOUT" 2>&1 | head -200
echo "fixture_newer_content_hits_lines=$(wc -l < "$TMPOUT" 2>&1)"
echo "fixture_newer_done explicit_zero_if_lines_0"
echo "--- 5c grep (any age, for context) verdict-like lines in likely fixture locations ---"
grep -r -a -n -E '(F-GROK-(7|8|9|10|11|12|13|14)|F-GAME-(3|4|5)).{0,80}(PASS|FAIL)|(PASS|FAIL).{0,80}(F-GROK-(7|8|9|10|11|12|13|14)|F-GAME-(3|4|5))' ~/ /tmp --exclude-dir=.git 2>/dev/null | head -100
echo "fixture_verdict_anyage_done"
echo "--- 5d files mentioning cd88395 newer than cutoff ---"
find ~ /tmp -type f -newermt "$CUT_UTC" 2>/dev/null | head -2000 | while read f; do case "$f" in */.git/*) continue;; esac; if grep -a -q 'cd88395' "$f" 2>/dev/null; then echo "CD88395_FILE_NEWER: $f"; grep -a -n 'cd88395' "$f" 2>/dev/null | head -10; fi; done | head -100
echo "cd88395_newer_done"
echo "--- 5e live processes (node/chrome/jenkins/nf/fixture) ---"
ps aux 2>&1 | grep -iE 'node|chrome|chromium|jenkins|cdp_test|fixture|fv-|nf-' | grep -v grep | head -60
echo "ps_done"
ps -eo pid,etime,args 2>&1 | grep -iE 'cdp_test|demo71|fixture' | grep -v grep | head -40
echo "ps2_done empty=no_fixture_or_e2e_process"

echo "=== 6 REBASE-NEEDED ==="
echo "count_nf_repo=$(grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | wc -l)"
total=0
for w in ~/nf-*; do if [ -d "$w" ]; then c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "REBASE $w count=$c"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -10; total=$((total+c)); fi; done
echo "REBASE_TOTAL_NF_STAR=$total"
echo "REBASE_HOME_MD_count=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20
echo "rebase_done explicit_zero_if_counts_0"

echo "=== 7 AWSBOX STAGING VIA HUB ROUTE (read-only) ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; grep -c NF_SHIP_EE ~/fox-phext-launch/site/index.html' 2>&1 | head -20
echo "awsbox_done expected_sha=$EXPECTED_AWSBOX_SHA expected_NF_SHIP_EE:1273 size_10870_if_unchanged"

echo "=== 8 COMMITS ON ANY REF SINCE CUTOFF + BRANCH TIPS ==="
echo "--- git log --all --since cutoff (nf-repo shared refs) ---"
git -C ~/nf-repo log --all --since="$CUT_UTC" --format='%H %ci %d %an %s' 2>&1 | head -100
echo "log_all_since_done empty=zero_commits_since_cutoff"
echo "--- git log --all --since cutoff in nf-gfix ---"
git -C ~/nf-gfix log --all --since="$CUT_UTC" --format='%H %ci %d %an %s' 2>&1 | head -100
echo "gfix_log_since_done"
echo "--- branch tips of interest ---"
git -C ~/nf-repo for-each-ref --format='%(refname) %(objectname) %(committerdate:iso8601) %(*subject)%(subject)' refs/heads/ 2>&1 | grep -iE 'gfix|g7|g8|g9|g10|g13|g14|a2-|exo' | head -80
echo "--- all local branch tips ---"
git -C ~/nf-repo for-each-ref --format='%(refname) %(objectname)' refs/heads/ 2>&1 | head -80
echo "--- each nf-* worktree HEAD/branch ---"
for w in ~/nf-*; do if [ -d "$w/.git" ] || [ -f "$w/.git" ]; then echo "$w branch=$(git -C "$w" branch --show-current 2>&1) HEAD=$(git -C "$w" rev-parse HEAD 2>&1)"; fi; done
ls -ld ~/nf-* 2>&1 | head -40

echo "=== 9 SNAPSHOT END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "load_end:"; cat /proc/loadavg; uptime
echo "=== DONE ==="
