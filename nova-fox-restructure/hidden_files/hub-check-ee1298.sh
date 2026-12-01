#!/bin/bash
# Read-only verifier EE1298 - Nova Fox dev loop. Runs ON aletheia-core.
# No edits/commits/push/merge/stamp/stage, no credential files, no Jenkins API/trigger, no e2e.
# Only permitted mutation: git fetch origin exo in ~/nf-repo (read-only fetch per task).
set +e
CUT_UTC='2026-11-28 12:24:00 UTC'
CUT_LABEL='2026-11-28 06:24 CST'
EXPECTED_AWSBOX_SHA='4f1fe9875d354689dc950a553f6cda6050ec1700624bb27d99996baea44dcafc'
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_START=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT_UTC ($CUT_LABEL)"

echo "=== 1 ORIGIN/EXO TIP VIA LS-REMOTE + FETCH ==="
echo "--- git ls-remote origin exo + gfix-compose (nf-repo remote) ---"
git -C ~/nf-repo ls-remote origin exo gfix-compose 2>&1
echo "ls_remote_exit=$?"
echo "--- fetch origin exo (allowed read) ---"
git -C ~/nf-repo fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git -C ~/nf-repo rev-parse origin/exo 2>&1)"
git -C ~/nf-repo log -5 --format='%H %ci %s' origin/exo 2>&1
echo "origin_gfix_compose=$(git -C ~/nf-repo rev-parse origin/gfix-compose 2>&1)"
git -C ~/nf-repo log -3 --format='%H %ci %s' origin/gfix-compose 2>&1

echo "=== 2 NF-REPO HEAD/STATUS ==="
echo "nf_repo_HEAD=$(git -C ~/nf-repo rev-parse HEAD 2>&1) branch=$(git -C ~/nf-repo branch --show-current 2>&1)"
git -C ~/nf-repo status --porcelain 2>&1 | head -60; echo "nf_repo_status_end"
git -C ~/nf-repo status -sb 2>&1 | head -20
git -C ~/nf-repo worktree list 2>&1

echo "=== 3 NF-GFIX HEAD/STATUS - DIRTY ROUND UNLANDED? ==="
echo "branch=$(git -C ~/nf-gfix branch --show-current 2>&1)"
echo "HEAD=$(git -C ~/nf-gfix rev-parse HEAD 2>&1)"
echo "HEAD_short=$(git -C ~/nf-gfix rev-parse --short HEAD 2>&1)"
echo "--- is HEAD 7a272fd or cd88395? ---"
git -C ~/nf-gfix rev-parse --verify 7a272fd 2>&1; echo "verify_7a272fd_exit=$?"
git -C ~/nf-gfix rev-parse --verify cd88395 2>&1; echo "verify_cd88395_exit=$?"
if [ "$(git -C ~/nf-gfix rev-parse HEAD 2>/dev/null)" = "$(git -C ~/nf-gfix rev-parse cd88395 2>/dev/null)" ]; then echo "HEAD_EQUALS_CD88395=YES"; else echo "HEAD_EQUALS_CD88395=NO"; fi
if [ "$(git -C ~/nf-gfix rev-parse HEAD 2>/dev/null)" = "$(git -C ~/nf-gfix rev-parse 7a272fd 2>/dev/null)" ]; then echo "HEAD_EQUALS_7A272FD=YES"; else echo "HEAD_EQUALS_7A272FD=NO"; fi
echo "--- log -8 ---"
git -C ~/nf-gfix log -8 --format='%H %ci %an %s' 2>&1
echo "--- status porcelain (empty=clean, dirty round would show here) ---"
git -C ~/nf-gfix status --porcelain 2>&1; echo "gfix_status_end"
git -C ~/nf-gfix status -sb 2>&1 | head -40
echo "--- diff stat unstaged ---"
git -C ~/nf-gfix diff --stat 2>&1 | head -100
echo "--- diff stat staged ---"
git -C ~/nf-gfix diff --cached --stat 2>&1 | head -100
echo "--- diff name-status unstaged ---"
git -C ~/nf-gfix diff --name-status 2>&1 | head -100
echo "--- diff name-status staged ---"
git -C ~/nf-gfix diff --cached --name-status 2>&1 | head -100
echo "--- is cd88395 on exo? ---"
echo "contains_origin_exo:"; git -C ~/nf-repo branch -r --contains cd88395 2>&1 | head -20
echo "contains_local:"; git -C ~/nf-repo branch --contains cd88395 2>&1 | head -20
git -C ~/nf-repo merge-base --is-ancestor cd88395 origin/exo 2>&1; echo "cd88395_ancestor_of_origin_exo_exit=$? (0=yes_on_exo, 1=no)"
git -C ~/nf-repo merge-base --is-ancestor cd88395 origin/gfix-compose 2>&1; echo "cd88395_ancestor_of_origin_gfix_exit=$?"
echo "--- demo71 in gfix ---"
if [ -f ~/nf-gfix/builds/demo71/index.html ]; then sha256sum ~/nf-gfix/builds/demo71/index.html 2>&1; stat -c '%s %y %n' ~/nf-gfix/builds/demo71/index.html 2>&1; grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-gfix/builds/demo71/index.html 2>&1 | sort | uniq -c; else echo "DEMO71_ABSENT"; fi

echo "=== 4 REBASE-NEEDED ==="
total=0
for w in ~/nf-repo ~/nf-*; do if [ -d "$w" ]; then c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "REBASE $w count=$c"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -10; total=$((total+c)); fi; done
echo "REBASE_TOTAL_NF=$total"
echo "REBASE_HOME_MD_count=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20
echo "rebase_done explicit_zero_if_counts_0"

echo "=== 5 MERGE REQUEST PENDING demo71/cd88395 ==="
echo "--- grep MERGE REQUEST in hub home *.md (maxdepth 3) ---"
grep -rn 'MERGE REQUEST' ~/ --max-depth=3 --include='*.md' 2>/dev/null | head -100
echo "merge_request_home_md_done"
echo "--- grep MERGE REQUEST in nf-repo/nf-gfix (exclude .git) ---"
grep -rn 'MERGE REQUEST' ~/nf-repo ~/nf-gfix --exclude-dir=.git 2>/dev/null | head -100
echo "merge_request_nf_done"
echo "--- files mentioning demo71 or cd88395 with MERGE in hub home md ---"
grep -rln 'cd88395' ~/ --max-depth=3 --include='*.md' 2>/dev/null | head -20
grep -rn 'demo71' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -50
echo "merge_demo71_done"

echo "=== 6 JENKINS ON-DISK nova-fox-e2e (no API, no credentials) ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  for n in 44 45 46 47 48; do
    if [ -d "$JDIR/builds/$n" ]; then
      echo "--- BUILD $n EXISTS ---"
      stat -c '%s %y %n' "$JDIR/builds/$n/build.xml" 2>&1
      grep -a -E '<result>|<duration>|<timestamp>|<building>' "$JDIR/builds/$n/build.xml" 2>&1 | head -20
      if [ -f "$JDIR/builds/$n/log" ]; then
        stat -c '%s %y %n' "$JDIR/builds/$n/log" 2>&1
        echo "E2E_LINES_BUILD$n:"; grep -aE 'E2E-BEGIN|E2E-SUMMARY|E2E-END' "$JDIR/builds/$n/log" 2>&1
        echo "FAIL_LIST_BUILD$n:"; grep -a 'FAIL' "$JDIR/builds/$n/log" 2>&1
        echo "fail_list_done_build$n"
      else echo "LOG_ABSENT_BUILD$n"; fi
    else echo "BUILD${n}_ABSENT"; fi
  done
else echo "JENKINS_DIR_ABSENT $JDIR"; ls /var/lib/jenkins/jobs/ 2>&1 | head -20; fi
echo "jenkins_done has_anything_beyond_44_if_build45plus_exists_or_next_gt_45"

echo "=== 7 FIXTURE VERIFICATION SEARCH (newer than cutoff) ==="
echo "cutoff=$CUT_UTC"
echo "--- 7a files newer than cutoff named fixture/fv/verif ---"
find ~ /tmp -maxdepth 4 -type f -newermt "$CUT_UTC" 2>/dev/null | grep -iE 'fixture|fv|F-GROK|F-GAME|verif' | head -100
echo "newer_fixture_named_done empty=none_by_name"
echo "--- 7b content hits newer: fixture IDs ---"
TMPOUT=/tmp/hub-check-ee1298-fixture-hits.txt
: > "$TMPOUT"
find ~ /tmp -type f -newermt "$CUT_UTC" 2>/dev/null | head -3000 | while read f; do
  case "$f" in */.git/*) continue;; esac
  if grep -a -q -E 'F-GROK-(7|8|9|10|11|12|13|14)|F-GAME-(3|4|5)' "$f" 2>/dev/null; then
    echo "FILE_WITH_FIXTURE_ID_NEWER: $f" >> "$TMPOUT"
    grep -a -n -E 'F-GROK-(7|8|9|10|11|12|13|14)|F-GAME-(3|4|5)' "$f" 2>/dev/null | head -20 >> "$TMPOUT"
  fi
done
cat "$TMPOUT" 2>&1 | head -200
echo "fixture_newer_content_hits_lines=$(wc -l < "$TMPOUT" 2>&1)"
echo "--- 7c verdict-like lines any age: ID + PASS/FAIL ---"
grep -r -a -n -E '(F-GROK-(7|8|9|10|11|12|13|14)|F-GAME-(3|4|5)).{0,80}(PASS|FAIL)|(PASS|FAIL).{0,80}(F-GROK-(7|8|9|10|11|12|13|14)|F-GAME-(3|4|5))' ~/ /tmp --exclude-dir=.git 2>/dev/null | head -100
echo "fixture_verdict_anyage_done empty=zero_verdicts"
echo "--- 7d files mentioning cd88395 newer than cutoff ---"
find ~ /tmp -type f -newermt "$CUT_UTC" 2>/dev/null | head -3000 | while read f; do case "$f" in */.git/*) continue;; esac; if grep -a -q 'cd88395' "$f" 2>/dev/null; then echo "CD88395_FILE_NEWER: $f"; grep -a -n 'cd88395' "$f" 2>/dev/null | head -10; fi; done | head -100
echo "cd88395_newer_done empty=zero"
echo "--- 7e files mentioning cd88395 or demo71 any age in /tmp and home top (context) ---"
grep -r -a -l 'cd88395' ~/ /tmp --exclude-dir=.git 2>/dev/null | head -20
echo "cd88395_anyage_files_done"

echo "=== 8 LIVE PROCESSES ==="
echo "--- http.server 8971 demo71 ---"
ps aux 2>&1 | grep -E 'http.server 8971|8971' | grep -v grep
echo "http8971_done empty=not_live"
ps -eo pid,lstart,etime,args 2>&1 | grep -E 'http.server' | grep -v grep
echo "--- node/chrome/cdp/fixture processes ---"
ps aux 2>&1 | grep -iE 'node|chrome|chromium|cdp|fixture' | grep -v grep | head -60
echo "ps_node_chrome_done"
ps -eo pid,etime,args 2>&1 | grep -iE 'cdp_test|demo71|fixture|fv-' | grep -v grep | head -40
echo "ps_fixture_done empty=no_fixture_verification_process"

echo "=== 9 AWSBOX STAGING VIA HUB ROUTE (read-only) ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; grep -c NF_SHIP_EE ~/fox-phext-launch/site/index.html; ls ~/fox-phext-launch/site/ | head -20' 2>&1 | head -30
echo "awsbox_exit=$? expected_sha=$EXPECTED_AWSBOX_SHA expected_NF_SHIP_EE:1273_if_unchanged_demo69_staged"

echo "=== 10 SNAPSHOT END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "load_end:"; cat /proc/loadavg; uptime
echo "=== DONE ==="
