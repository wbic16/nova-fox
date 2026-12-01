#!/bin/bash
# Read-only verifier EE1334 - Nova Fox dev loop. Runs ON aletheia-core via fleet-ssh bash -s
# No edits, no Jenkins trigger, no credential files.
set +e
echo "=== 0 SNAPSHOT ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
cat /proc/loadavg; uptime

echo "=== 1 EXO TIP ls-remote ==="
echo "expected_tip=0cd784f5a0fea762f837b2e11f7fcfee3ded7f5d"
if [ -d ~/nf-repo/.git ] || [ -d ~/nf-repo ]; then
  cd ~/nf-repo 2>&1
  echo "nf_repo_pwd=$(pwd) HEAD=$(git rev-parse HEAD 2>&1) branch=$(git branch --show-current 2>&1)"
  echo "ls_remote_origin_exo:"
  git ls-remote origin exo 2>&1
  echo "ls_remote_exit=$?"
  echo "origin_url=$(git remote get-url origin 2>&1)"
else echo "NF_REPO_ABSENT"; fi

echo "=== 2 REBASE-NEEDED ==="
echo "--- nf-repo md ---"
grep -rn 'REBASE-NEEDED' ~/nf-repo --include='*.md' --exclude-dir=.git 2>/dev/null | head -50
echo "count_nf_repo_md=$(grep -rn 'REBASE-NEEDED' ~/nf-repo --include='*.md' --exclude-dir=.git 2>/dev/null | wc -l)"
echo "count_nf_repo_all=$(grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | wc -l)"
echo "--- hub home md maxdepth2 ---"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -50
echo "count_home_md_maxdepth2=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
echo "rebase_done"

echo "=== 3 LIVE PROCESSES ==="
echo "ps_full_count=$(ps aux 2>/dev/null | wc -l)"
ps aux 2>/dev/null | grep -E 'demo73|demo74|nf-|jenkins|playwright' | grep -v grep | grep -v 'hub-check' | grep -v 'bash -s'
echo "filtered_count=$(ps aux 2>/dev/null | grep -E 'demo73|demo74|nf-|jenkins|playwright' | grep -v grep | grep -v 'hub-check' | grep -v 'bash -s' | wc -l)"
echo "--- all matching incl jenkins service check ---"
ps aux 2>/dev/null | grep -iE 'jenkins' | grep -v grep | head -20
echo "--- pgrep playwright/demo ---"
pgrep -af 'playwright|demo73|demo74' 2>&1 | head -20; echo "pgrep_done"

echo "=== 4 JENKINS nova-fox-e2e on disk ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
echo "expected_latest=53 PASS 260/3"
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  LATEST=$(ls "$JDIR/builds" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1)
  echo "latest_numeric=$LATEST"
  for n in $LATEST 53; do
    if [ -d "$JDIR/builds/$n" ]; then
      echo "--- BUILD $n ---"
      grep -a -E '<result>|<duration>|<timestamp>|<building>' "$JDIR/builds/$n/build.xml" 2>&1 | head -20
      if [ -f "$JDIR/builds/$n/log" ]; then
        stat -c '%s %y %n' "$JDIR/builds/$n/log" 2>&1
        grep -aE 'E2E-BEGIN|E2E-SUMMARY|E2E-END' "$JDIR/builds/$n/log" 2>&1 | head -20
        echo "FAIL_grep_count_$(grep -a -c 'FAIL' "$JDIR/builds/$n/log" 2>&1)"
        grep -a 'FAIL' "$JDIR/builds/$n/log" 2>&1 | head -40
        tail -20 "$JDIR/builds/$n/log" 2>&1
      else echo "LOG_ABSENT_BUILD$n"; fi
    else echo "BUILD${n}_ABSENT"; fi
  done
else echo "JENKINS_DIR_ABSENT $JDIR"; ls /var/lib/jenkins/jobs/ 2>&1 | head -20; fi

echo "=== 5 AWSBOX STAGING via hub ==="
echo "expected_sha256=7ed3141fe6b3abc69e9ce1a673ec559fe90e796a9f6d6e13423af2e12e7c7415 expected_NF_SHIP_EE=1333"
timeout 30 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; grep -c NF_SHIP_EE ~/fox-phext-launch/site/index.html' 2>&1
echo "awsbox_ssh_exit=$?"

echo "=== 6 NEW FILES / DIRTY WORKTREES ==="
CUT='2026-11-28 17:30:00 UTC'
echo "cutoff_local=2026-11-28 11:30 CST cutoff_utc=$CUT"
echo "--- new files in ~/nf-* newer than cutoff ---"
find ~/nf-* -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100
echo "new_files_count=$(find ~/nf-* -type f -newermt "$CUT" -not -path '*/.git/*' 2>/dev/null | wc -l)"
echo "new_files_done empty=0"
for w in ~/nf-repo ~/nf-port-mw3 ~/nf-port-mw4 ~/nf-tune ~/nf-ship73-stamp; do
  echo "--- WORKTREE $w ---"
  if [ -d "$w" ]; then
    echo "exists HEAD=$(git -C "$w" rev-parse HEAD 2>&1) branch=$(git -C "$w" branch --show-current 2>&1)"
    echo "status_porcelain:"; git -C "$w" status --porcelain 2>&1 | head -60; echo "status_end"
    echo "dirty_count=$(git -C "$w" status --porcelain 2>&1 | wc -l)"
  else echo "ABSENT $w"; fi
done
echo "--- all nf dirs ---"; ls -ld ~/nf-* 2>&1

echo "=== END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 EE_NOW_END=$EE2"
echo "=== DONE ==="
