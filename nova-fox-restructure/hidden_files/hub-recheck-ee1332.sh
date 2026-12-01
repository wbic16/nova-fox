#!/bin/bash
# Read-only recheck EE1332 - Nova Fox. Runs ON aletheia-core via fleet-ssh wrapper.
# No Jenkins trigger, no merge/push/stamp/stage, no edits.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
BASE=bb9ee4902dcff0df5c4adbfb0254201eaca6bf75
echo "=== 1 EE / TIME ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE=$EE"
echo "hostname=$(hostname) user=$(whoami)"

echo "=== 2 EXO TIP ==="
LSR=$(git -C ~/nf-repo ls-remote origin exo 2>&1); echo "ls_remote_exit=$?"; printf '%s\n' "$LSR"
TIP=$(printf '%s\n' "$LSR" | awk '{print $1}' | head -1)
echo "exo_tip=$TIP"
echo "expected_bb9ee49=$BASE"
if [ "$TIP" = "$BASE" ]; then echo "TIP_EQUALS_bb9ee49=YES"; else echo "TIP_EQUALS_bb9ee49=NO"; fi
echo "local_HEAD=$(git -C ~/nf-repo rev-parse HEAD 2>&1)"
echo "local_origin_exo=$(git -C ~/nf-repo rev-parse origin/exo 2>&1)"
# Try listing commits without fetch first; fetch only if tip object missing (task allows fetch+rev-parse)
if git -C ~/nf-repo cat-file -e "$TIP^{commit}" 2>/dev/null; then echo "tip_object_present_locally=YES"; else echo "tip_object_present_locally=NO fetching_origin_exo"; git -C ~/nf-repo fetch origin exo 2>&1; echo "fetch_exit=$?"; fi
echo "commits_bb9ee49..tip:"
git -C ~/nf-repo log --format='%H %ci %s' ${BASE}..${TIP} 2>&1
echo "commits_bb9ee49..tip_count=$(git -C ~/nf-repo log --oneline ${BASE}..${TIP} 2>/dev/null | wc -l)"
echo "tip_log1:"; git -C ~/nf-repo log -1 --format='%H %ci %s' "$TIP" 2>&1

echo "=== 3 JENKINS nova-fox-e2e BUILD 52 ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
B=$JDIR/builds/52
echo "JDIR=$JDIR build_dir=$B"
echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
echo "all_builds:"; ls "$JDIR/builds" 2>&1 | grep -E '^[0-9]+$' | sort -n | tr '\n' ' '; echo
echo "builds_gt_52:"; ls "$JDIR/builds" 2>&1 | grep -E '^[0-9]+$' | awk '$1>52' | sort -n | tr '\n' ' '; echo
echo "builds_gt_52_count=$(ls "$JDIR/builds" 2>/dev/null | grep -E '^[0-9]+$' | awk '$1>52' | wc -l)"
if [ -d "$B" ]; then
  ls -la "$B" 2>&1
  echo "--- build.xml key fields (all occurrences, in order) ---"
  grep -a -E '<result>|<timestamp>|<duration>|<building>|<keepLog>' "$B/build.xml" 2>&1
  echo "--- build.xml TREE/PORT params ---"
  grep -a -A3 '<name>TREE</name>' "$B/build.xml" 2>&1 | head -10
  grep -a -A3 '<name>PORT</name>' "$B/build.xml" 2>&1 | head -10
  echo "--- log size/tail ---"
  wc -c "$B/log" 2>&1; tail -n 120 "$B/log" 2>&1
  echo "--- log E2E summary / result lines ---"
  grep -a -E 'E2E-BEGIN|E2E-END|E2E-SUMMARY|passed|FAILED|FAIL|Finished:' "$B/log" 2>&1 | tail -60
  echo "--- log FAIL-named lines (full grep) ---"
  grep -a -E 'FAIL' "$B/log" 2>&1 | head -80
else echo "BUILD52_DIR_ABSENT"; fi
echo "--- jenkins-result.txt candidates ---"
find /var/lib/jenkins/workspace -maxdepth 3 -name 'jenkins-result.txt' 2>/dev/null | head -10
for f in /var/lib/jenkins/workspace/nova-fox-e2e@tmp/durable-*/jenkins-result.txt; do [ -f "$f" ] && echo "$f => $(cat "$f" 2>&1)"; done
echo "jenkins_result_search_done"
echo "--- workspace e2e output files ---"
ls -la /var/lib/jenkins/workspace/nova-fox-e2e/ 2>&1 | head -30
find /var/lib/jenkins/workspace/nova-fox-e2e -maxdepth 2 -iname '*result*' -o -maxdepth 2 -iname '*e2e*' 2>/dev/null | head -20

echo "=== 4 AWSBOX STAGING VIA HUB ==="
timeout 30 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; echo NF_SHIP_EE_tokens:; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo bak_list:; ls -d ~/fox-phext-launch/site.bak-* 2>/dev/null; ls -la ~/fox-phext-launch/ | head -30' 2>&1
echo "awsbox_attempt_done"

echo "=== 5 builds/demo73 IN nf-repo ==="
D=~/nf-repo/builds/demo73
if [ -d "$D" ]; then
  echo "demo73_exists=YES"
  echo "git_status_demo73:"; git -C ~/nf-repo status --porcelain -- builds/demo73 2>&1; echo "status_demo73_end (empty above = tracked-clean for this path)"
  echo "demo73_status_count=$(git -C ~/nf-repo status --porcelain -- builds/demo73 2>/dev/null | wc -l)"
  echo "NF_SHIP_EE in game3.js:"; grep -o 'NF_SHIP_EE[: ]*[0-9]*' "$D/game3.js" 2>&1 | sort | uniq -c; grep -c NF_SHIP_EE "$D/game3.js" 2>&1
  echo "NF_SHIP_EE in index.html:"; grep -o 'NF_SHIP_EE[: ]*[0-9]*' "$D/index.html" 2>&1 | sort | uniq -c; grep -c NF_SHIP_EE "$D/index.html" 2>&1
  echo "demo73_index_sha256:"; sha256sum "$D/index.html" 2>&1; stat -c '%s %y %n' "$D/index.html" 2>&1
  ls "$D" 2>&1 | head -20
else echo "demo73_exists=NO"; ls ~/nf-repo/builds/ 2>&1 | tail -20; fi
echo "repo_status_porcelain_full:"; git -C ~/nf-repo status --porcelain 2>&1 | head -30; echo "repo_status_end"

echo "=== 6 REBASE-NEEDED ==="
echo "nf_repo_md_count=$(grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git --include='*.md' 2>/dev/null | head -20; echo "nf_repo_md_end"
echo "hub_home_md_count=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=1 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=1 --include='*.md' 2>/dev/null | head -20; echo "hub_home_md_end"

echo "=== 7 LIVE PROCESSES demo73/e2e runner ==="
ps aux 2>&1 | grep -iE 'nova-fox-e2e|cdp_test|demo73|e2e-runner' | grep -v grep | head -40; echo "ps_e2e_end"
echo "ps_e2e_count=$(ps aux 2>&1 | grep -iE 'nova-fox-e2e|cdp_test|demo73|e2e-runner' | grep -v grep | wc -l)"
ps aux 2>&1 | grep -iE 'chrome|chromium' | grep -v grep | head -10; echo "ps_chrome_end"
echo "ps_chrome_count=$(ps aux 2>&1 | grep -iE 'chrome|chromium' | grep -v grep | wc -l)"

echo "=== FINAL EE ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_END=$EE2 EE_START=$EE"
echo "=== DONE ==="
