#!/bin/bash
# Read-only verifier EE1290 - Nova Fox dev loop. Runs ON aletheia-core.
# No edits/commits/push/stamp/stage, no credential files, no Jenkins API/trigger.
# Only git fetch origin exo allowed.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
BASE=d53e173396cc6e6ceeef0067864e542b9bd6d612
PORTRAIT=7a272fd90e0e678207237f94848496bd46fc29bd
G13FULL=4e0633d0d97b057091e473e9c670e4cc87b015d5
CUT_UTC='2026-11-28 12:18:00 UTC'
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_START=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT_UTC (06:18 CST, EE1289 snapshot)"

echo "=== 1 JENKINS ON-DISK nova-fox-e2e ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  ls "$JDIR/builds" 2>&1 | sort -n | tail -15
  for n in 40 42 43 44; do
    if [ -d "$JDIR/builds/$n" ]; then
      echo "--- BUILD $n EXISTS ---"
      echo "build_xml_stat:"; stat -c '%s %y %n' "$JDIR/builds/$n/build.xml" 2>&1
      echo "build_xml_fields:"
      grep -oE '<(building|result|duration|timestamp|startTime)>[^<]*</[^>]+>' "$JDIR/builds/$n/build.xml" 2>&1 | head -20
      # raw snippets for result/duration if multiline
      grep -a -E '<result>|<duration>|<timestamp>|<building>' "$JDIR/builds/$n/build.xml" 2>&1 | head -20
      if [ -f "$JDIR/builds/$n/log" ]; then
        stat -c '%s %y %n' "$JDIR/builds/$n/log" 2>&1
        echo "E2E_LINES_BUILD$n:"
        grep -aE 'E2E-BEGIN|E2E-SUMMARY|E2E-END' "$JDIR/builds/$n/log" 2>&1
        echo "FAIL_COUNT_BUILD$n=$(grep -a -c 'FAIL' "$JDIR/builds/$n/log" 2>&1)"
        echo "PASS_COUNT_GREP_BUILD$n=$(grep -a -c 'PASS' "$JDIR/builds/$n/log" 2>&1)"
        echo "FULL_FAIL_LIST_BUILD$n:"
        grep -a 'FAIL' "$JDIR/builds/$n/log" 2>&1
        echo "full_fail_done_build$n"
        echo "TAIL_BUILD$n:"
        tail -30 "$JDIR/builds/$n/log" 2>&1
      else echo "LOG_ABSENT_BUILD$n"; fi
    else echo "BUILD${n}_ABSENT"; fi
  done
  echo "--- comparison notes ---"
  echo "baseline_40_carried=253/6 per task brief"
  echo "baseline_42=257/6 FAIL names: G-again-refused, refused-shift-announces-nothing, portrait-optional-off-by-default, touch-second-flip-refused, plus menu names 'a new game asks first', 'keeping playing disarms the gate'"
  echo "portrait_name_check_43:"
  grep -a 'FAIL' "$JDIR/builds/43/log" 2>/dev/null | grep -i -E 'portrait|F-GROK-12' ; echo "portrait_grep_done"
  echo "ladder_name_check_43:"
  grep -a 'FAIL' "$JDIR/builds/43/log" 2>/dev/null | grep -i 'ladder' ; echo "ladder_grep_done"
  echo "ladder_any_line_43:"
  grep -a -i 'ladder' "$JDIR/builds/43/log" 2>/dev/null | head -40; echo "ladder_any_done"
else echo "JENKINS_DIR_ABSENT $JDIR"; ls /var/lib/jenkins/jobs/ 2>&1 | head -20; fi

echo "=== 2 NF-GFIX BRANCH HEAD LOG STATUS ==="
echo "branch=$(git -C ~/nf-gfix branch --show-current 2>&1)"
echo "HEAD=$(git -C ~/nf-gfix rev-parse HEAD 2>&1)"
echo "--- log since base d53e173 ---"
git -C ~/nf-gfix log --format='%H %ci %an %s' $BASE..HEAD 2>&1
echo "--- log since portrait 7a272fd ---"
git -C ~/nf-gfix log --format='%H %ci %s' ${PORTRAIT}..HEAD 2>&1
echo "after_portrait_done empty_above=no_new_commit"
echo "--- log all recent 20 ---"
git -C ~/nf-gfix log -20 --format='%H %ci %s' 2>&1
echo "--- git status porcelain ---"
git -C ~/nf-gfix status --porcelain 2>&1
echo "status_end empty_above=clean"
echo "--- git status short branch ---"
git -C ~/nf-gfix status -sb 2>&1 | head -40
echo "--- diff stat (unstaged) ---"
git -C ~/nf-gfix diff --stat 2>&1 | head -100
echo "--- diff stat staged ---"
git -C ~/nf-gfix diff --cached --stat 2>&1 | head -100
echo "--- diff name-status ---"
git -C ~/nf-gfix diff --name-status 2>&1 | head -100
git -C ~/nf-gfix diff --cached --name-status 2>&1 | head -100
echo "--- if commits after portrait: show each stat + diff summary ---"
for c in $(git -C ~/nf-gfix rev-list ${PORTRAIT}..HEAD 2>/dev/null); do
  echo "COMMIT $c"
  git -C ~/nf-gfix show --stat --format='%H %ci %an %s%n%b' $c 2>&1 | head -150
  echo "--- diff game3/world/test3/cdp for $c (summary) ---"
  git -C ~/nf-gfix show --stat $c -- '*game3.js' '*world.js' '*test3.mjs' '*cdp_test3.mjs' 2>&1 | head -60
  git -C ~/nf-gfix show $c -- '*game3.js' '*world.js' '*test3.mjs' '*cdp_test3.mjs' 2>&1 | head -500
  echo "--- end commit $c ---"
done
echo "--- worktree list ---"
git -C ~/nf-repo worktree list 2>&1
git -C ~/nf-gfix worktree list 2>&1

echo "=== 3 LADDER FIX IN builds/demo71/cdp_test3.mjs + PORTRAIT ==="
find ~/nf-gfix -name 'cdp_test3.mjs' -not -path '*/.git/*' 2>/dev/null
for f in ~/nf-gfix/builds/demo71/cdp_test3.mjs ~/nf-gfix/cdp_test3.mjs; do
  if [ -f "$f" ]; then
    echo "--- FILE $f ---"
    stat -c '%s %y %n' "$f"; sha256sum "$f"
    echo "ladderBase_count=$(grep -c 'ladderBase' "$f" 2>&1)"
    grep -n 'ladderBase' "$f" 2>&1 | head -60
    echo "ladder_segment_grep:"
    grep -n -i 'ladder' "$f" 2>&1 | head -100
    echo "absolute_credits_patterns:"
    grep -n 'credits === 10\|credits === 5\|credits==10\|credits==5' "$f" 2>&1 | head -80
    echo "any_credits_eq_patterns:"
    grep -n 'credits' "$f" 2>&1 | head -100
    echo "portrait_F-GROK-12:"
    grep -n 'F-GROK-12\|portrait' "$f" 2>&1 | head -100
  else echo "ABSENT $f"; fi
done
ls -l ~/nf-gfix/builds/demo71/ 2>&1 | head -60

echo "=== 4 G13 REWORK ANCESTOR CHECK ==="
echo "g13_full=$G13FULL"
git -C ~/nf-gfix rev-parse --verify $G13FULL 2>&1; echo "verify_exit=$?"
git -C ~/nf-gfix merge-base --is-ancestor $G13FULL HEAD 2>&1; echo "ancestor_g13full_in_gfix_exit=$? (0=yes 1=no)"
git -C ~/nf-gfix merge-base --is-ancestor 4e0633d HEAD 2>&1; echo "ancestor_4e0633d_short_exit=$?"
echo "nf_g13_exists:"; ls -ld ~/nf-g13 2>&1
if [ -d ~/nf-g13 ]; then echo "g13_HEAD=$(git -C ~/nf-g13 rev-parse HEAD 2>&1) branch=$(git -C ~/nf-g13 branch --show-current 2>&1)"; git -C ~/nf-g13 log -10 --format='%H %ci %s' 2>&1; echo "g13_status_porcelain:"; git -C ~/nf-g13 status --porcelain 2>&1 | head -40; echo "g13_status_end"; git -C ~/nf-g13 diff --stat 2>&1 | head -40; fi
git -C ~/nf-repo branch -a 2>&1 | grep -iE 'g13|g12|gfix' | head -40
git -C ~/nf-repo for-each-ref --format='%(refname) %(objectname)' refs/heads/ 2>&1 | grep -iE 'g13|g12|gfix' | head -40
ls -ld ~/nf-g12* ~/nf-g13* 2>&1

echo "=== 5 ORIGIN/EXO + REBASE-NEEDED ==="
cd ~/nf-repo 2>&1; echo "fetch_nf_repo:"; git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "nf_repo_HEAD=$(git rev-parse HEAD 2>&1) branch=$(git branch --show-current 2>&1)"
echo "commits_since_base_on_origin_exo:"
git log --format='%H %ci %s' $BASE..origin/exo 2>&1 | head -30; echo "origin_since_base_done"
cd ~/nf-gfix 2>&1; git fetch origin exo 2>&1; echo "gfix_fetch_exit=$? origin_exo_gfix=$(git rev-parse origin/exo 2>&1)"
echo "--- REBASE-NEEDED counts ---"
echo "count_nf_repo=$(grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | wc -l)"
echo "count_nf_gfix=$(grep -rn 'REBASE-NEEDED' ~/nf-gfix --exclude-dir=.git 2>/dev/null | wc -l)"
total=0
for w in ~/nf-g*; do if [ -d "$w" ]; then c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "REBASE $w count=$c"; total=$((total+c)); fi; done
echo "REBASE_TOTAL_NF_G=$total"
echo "REBASE_HOME_MD=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20; echo "rebase_done explicit_zero_if_counts_0"

echo "=== 6 DEMO71/DEMO69 INDEX + NF_SHIP_EE + AWSBOX ==="
for p in ~/nf-gfix/builds/demo71/index.html ~/nf-gfix/demo71/index.html; do if [ -f "$p" ]; then echo "DEMO71 $p"; sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "NF_SHIP_EE values:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" | sort | uniq -c; echo "NF_SHIP_EE_count_in_file=$(grep -c 'NF_SHIP_EE' "$p")"; else echo "ABSENT $p"; fi; done
for w in ~/nf-gfix ~/nf-repo; do if [ -f "$w/builds/demo69/index.html" ]; then echo "DEMO69 $w/builds/demo69/index.html"; sha256sum "$w/builds/demo69/index.html"; stat -c '%s %y %n' "$w/builds/demo69/index.html"; grep -o 'NF_SHIP_EE:[0-9]*' "$w/builds/demo69/index.html" | sort | uniq -c; echo "NF_SHIP_EE_count_demo69=$(grep -c 'NF_SHIP_EE' "$w/builds/demo69/index.html")"; fi; done
echo "NF_SHIP_EE_total_count_nf_gfix=$(grep -rn 'NF_SHIP_EE' ~/nf-gfix --exclude-dir=.git 2>/dev/null | wc -l)"
grep -rn 'NF_SHIP_EE' ~/nf-gfix/builds/demo71/index.html 2>/dev/null | head -5
echo "--- awsbox staging via hub ssh ---"
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; grep -c NF_SHIP_EE ~/fox-phext-launch/site/index.html' 2>&1 | head -20
echo "awsbox_done expected_unchanged_sha_prefix=4f1fe987 NF_SHIP_EE:1273"

echo "=== 7 GROK MAIL ==="
echo "cutoff for newer: $CUT_UTC"
for d in /chat/grok/inbox /chat/grok/outbox /chat/penelope/inbox; do
  echo "--- MAILDIR $d ---"
  if [ -d "$d" ]; then
    ls -lt "$d" 2>&1 | head -12
    echo "packet4_file_count=$(grep -rl 'Packet 4' "$d" 2>/dev/null | wc -l)"
    echo "packet4_line_count=$(grep -rn 'Packet 4' "$d" 2>/dev/null | wc -l)"
    grep -rn 'Packet 4' "$d" 2>/dev/null | head -30; echo "packet4_done"
    echo "files_newer_than_cutoff:"
    find "$d" -type f -newermt "$CUT_UTC" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -40; echo "newer_done empty=zero_new_files"
    echo "playtest_reply_check_newer:"
    for f in $(find "$d" -type f -newermt "$CUT_UTC" 2>/dev/null); do echo "FILE $f"; grep -i -E 'playtest|re-play|replay|Packet 4' "$f" 2>/dev/null | head -20; head -60 "$f" 2>/dev/null; echo "---end file---"; done; echo "playtest_newer_done"
  else echo "MAILDIR_ABSENT $d"; fi
done
ls -lt /chat/grok/ 2>&1 | head -20
ls -lt /chat/penelope/ 2>&1 | head -20

echo "=== 8 SNAPSHOT END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "load_end:"; cat /proc/loadavg; uptime
echo "=== DONE ==="
