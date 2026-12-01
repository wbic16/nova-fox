#!/bin/bash
# Read-only verifier EE1319 - Nova Fox dev loop. Runs ON aletheia-core.
# No edits/commits/push/merge/stamp/stage, no Jenkins trigger, no credential files, NO git fetch.
set +e
EXPECTED='d485d6c85b9dda4a1b42fcfeaf6d4d4b5af216f5'
echo "=== 1 TIME / EE / LOAD ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load: $(cat /proc/loadavg 2>&1)"; uptime 2>&1

echo "=== 2 NF-GFIX GIT EXO ==="
LSR=$(git -C ~/nf-gfix ls-remote origin exo 2>&1); echo "lsremote: $LSR"; echo "ls_remote_exit=$?"
LSR_HASH=$(echo "$LSR" | awk '{print $1}')
echo "lsremote_hash=$LSR_HASH"
echo "expected_hash=$EXPECTED"
if [ "$LSR_HASH" = "$EXPECTED" ]; then echo "EXO_EQUALS_EXPECTED=YES"; else echo "EXO_EQUALS_EXPECTED=NO"; fi
echo "branch=$(git -C ~/nf-gfix branch --show-current 2>&1)"
echo "HEAD=$(git -C ~/nf-gfix rev-parse HEAD 2>&1)"
echo "--- status -sb ---"; git -C ~/nf-gfix status -sb 2>&1 | head -30
echo "--- status --porcelain ---"; git -C ~/nf-gfix status --porcelain 2>&1 | head -80; echo "status_porcelain_end"
echo "--- log -5 HEAD ---"; git -C ~/nf-gfix log -5 --format='%H %ci %s' HEAD 2>&1
if [ "$LSR_HASH" = "$EXPECTED" ]; then echo "COMMITS_ON_EXO_SINCE_EXPECTED=0 explicit (ls-remote equals expected)"; else echo "lsremote differs; local log attempt:"; git -C ~/nf-gfix log --format='%H %ci %s' "$EXPECTED..$LSR_HASH" 2>&1 | head -50; echo "count_local=$(git -C ~/nf-gfix rev-list --count "$EXPECTED..$LSR_HASH" 2>&1)"; fi
echo "local_origin_exo_ref=$(git -C ~/nf-gfix rev-parse origin/exo 2>&1) NOTE_local_ref_only_not_lsremote"

echo "=== 3 REBASE-NEEDED FLAGS ==="
total=0
for w in ~/nf-*; do if [ -d "$w" ]; then c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "REBASE $w count=$c"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -10; total=$((total+c)); fi; done
echo "REBASE_TOTAL_NF=$total"
if [ "$total" = "0" ]; then echo "REBASE_NEEDED_ZERO explicit - none found in ~/nf-* worktrees"; fi

echo "=== 4 NF-SHIP72 WORKTREE ==="
if [ -d ~/nf-ship72 ]; then
  echo "NF_SHIP72_EXISTS=YES path=$HOME/nf-ship72"
  echo "branch=$(git -C ~/nf-ship72 branch --show-current 2>&1)"
  echo "HEAD=$(git -C ~/nf-ship72 rev-parse HEAD 2>&1)"
  echo "--- status -sb ---"; git -C ~/nf-ship72 status -sb 2>&1 | head -40
  echo "--- status --porcelain FULL ---"; git -C ~/nf-ship72 status --porcelain 2>&1; echo "ship72_status_porcelain_end"
  echo "--- log -5 ---"; git -C ~/nf-ship72 log -5 --format='%H %ci %s' 2>&1
  echo "--- cdp_test3.mjs locations ---"
  find ~/nf-ship72/builds/demo72 ~/nf-gfix/builds/demo72 -maxdepth 2 -name 'cdp_test3.mjs' 2>&1
  ls -l ~/nf-ship72/builds/demo72/cdp_test3.mjs ~/nf-gfix/builds/demo72/cdp_test3.mjs 2>&1
  echo "--- diff ship72 vs gfix cdp_test3.mjs ---"
  if [ -f ~/nf-ship72/builds/demo72/cdp_test3.mjs ] && [ -f ~/nf-gfix/builds/demo72/cdp_test3.mjs ]; then
    diff -u ~/nf-gfix/builds/demo72/cdp_test3.mjs ~/nf-ship72/builds/demo72/cdp_test3.mjs > /tmp/diff1319.txt 2>&1; echo "diff_exit=$? diff_lines=$(wc -l < /tmp/diff1319.txt)"
    cat /tmp/diff1319.txt
    echo "--- diff lines touching palette (grep context) ---"
    grep -n -i -C 3 'palette' /tmp/diff1319.txt 2>&1; echo "palette_diff_grep_end"
    echo "--- is cdp_test3.mjs modified in ship72 git status? ---"
    git -C ~/nf-ship72 status --porcelain -- builds/demo72/cdp_test3.mjs 2>&1; echo "ship72_cdp_status_end (empty=committed/clean)"
    git -C ~/nf-ship72 diff --stat -- builds/demo72/cdp_test3.mjs 2>&1
    git -C ~/nf-ship72 diff --cached --stat -- builds/demo72/cdp_test3.mjs 2>&1
    echo "--- palette lines in each file ---"
    echo "gfix_palette:"; grep -n -i 'palette' ~/nf-gfix/builds/demo72/cdp_test3.mjs 2>&1 | head -60
    echo "ship72_palette:"; grep -n -i 'palette' ~/nf-ship72/builds/demo72/cdp_test3.mjs 2>&1 | head -60
  else echo "CDP_FILE_MISSING explicit ship72_exists=$(test -f ~/nf-ship72/builds/demo72/cdp_test3.mjs && echo yes || echo no) gfix_exists=$(test -f ~/nf-gfix/builds/demo72/cdp_test3.mjs && echo yes || echo no)"; find ~/nf-ship72 -name 'cdp_test3.mjs' 2>/dev/null | head; find ~/nf-gfix -name 'cdp_test3.mjs' 2>/dev/null | head; fi
else echo "NF_SHIP72_ABSENT explicit - ~/nf-ship72 does not exist"; ls -d ~/nf-* 2>&1; fi
echo "--- md/report files in nf-ship72 root or home modified today mentioning ship72/palette/re-pin ---"
TODAY=$(date '+%Y-%m-%d')
echo "today=$TODAY"
if [ -d ~/nf-ship72 ]; then find ~/nf-ship72 -maxdepth 1 -type f \( -name '*.md' -o -iname '*report*' \) -newermt "$TODAY 00:00" 2>/dev/null | while read f; do echo "CANDIDATE $f"; grep -l -i -E 'ship72|palette|re-pin|repin' "$f" 2>/dev/null; done; fi
find ~ -maxdepth 1 -type f \( -name '*.md' -o -iname '*report*' \) -newermt "$TODAY 00:00" 2>/dev/null | while read f; do if grep -q -i -E 'ship72|palette|re-pin|repin' "$f" 2>/dev/null; then echo "HOME_MD_MATCH $f"; grep -n -i -E 'ship72|palette|re-pin|repin' "$f" 2>/dev/null | head -20; fi; done
echo "md_report_scan_done (no HOME_MD_MATCH / CANDIDATE lines above = none found)"

echo "=== 5 JENKINS NOVA-FOX-E2E ON-DISK ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "jenkins_dir=$JDIR"
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list_all:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -40
  for n in 49 50 51 52 53 54 55; do
    if [ -d "$JDIR/builds/$n" ]; then
      echo "--- BUILD $n EXISTS ---"
      grep -a -E '<result>|<duration>|<timestamp>|<building>' "$JDIR/builds/$n/build.xml" 2>&1 | head -20
      echo "build_xml_building_tag_present:"; grep -a -c '<building>true' "$JDIR/builds/$n/build.xml" 2>&1
      if [ -f "$JDIR/builds/$n/log" ]; then
        stat -c '%s %y %n' "$JDIR/builds/$n/log" 2>&1
        echo "E2E_SUMMARY_BUILD$n:"; grep -a 'E2E-SUMMARY' "$JDIR/builds/$n/log" 2>&1
        echo "E2E_LINES_BUILD$n:"; grep -aE 'E2E-BEGIN|E2E-SUMMARY|E2E-END' "$JDIR/builds/$n/log" 2>&1 | tail -20
        echo "FAIL_LIST_BUILD$n:"; grep -a 'FAIL' "$JDIR/builds/$n/log" 2>&1
        echo "FAIL_LIST_END_BUILD$n"
        echo "LOG_TAIL_BUILD$n:"; tail -30 "$JDIR/builds/$n/log" 2>&1
      else echo "BUILD${n}_LOG_ABSENT explicit"; fi
    else
      if [ "$n" = "49" ] || [ "$n" = "50" ] || [ "$n" = "51" ]; then echo "BUILD${n}_ABSENT explicit"; fi
    fi
  done
  echo "--- any builds >=51 explicit ---"
  ls "$JDIR/builds" 2>/dev/null | awk '$1>=51' | sort -n; echo "builds_ge51_count=$(ls $JDIR/builds 2>/dev/null | awk '$1>=51' | wc -l)"
  if [ "$(ls $JDIR/builds 2>/dev/null | awk '$1>=51' | wc -l)" = "0" ]; then echo "NO_BUILDS_GE51 explicit"; fi
else echo "JENKINS_DIR_ABSENT $JDIR explicit"; fi
echo "jenkins_done"

echo "=== 6 DEMO72 BUILT FILES ==="
for F in ~/nf-gfix/builds/demo72/index.html ~/nf-ship72/builds/demo72/index.html; do
  echo "--- FILE $F ---"
  if [ -f "$F" ]; then sha256sum "$F" 2>&1; stat -c '%s %y %n' "$F" 2>&1; echo "NF_SHIP_EE_values:"; grep -o 'NF_SHIP_EE:[0-9]*' "$F" 2>&1 | sort | uniq -c; echo "NF_SHIP_EE_total_count=$(grep -o 'NF_SHIP_EE' "$F" 2>/dev/null | wc -l)"; echo "title:"; grep -o '<title>[^<]*</title>' "$F" 2>&1 | head -5; else echo "FILE_ABSENT $F explicit"; fi
done

echo "=== 7 AWSBOX STAGING VIA HUB ROUTE ==="
cat > /tmp/awsbox-check-ee1319.sh <<'AWS_EOF'
#!/bin/bash
set +e
echo "awsbox_hostname=$(hostname) user=$(whoami)"
for f in ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; do
  echo "--- FILE $f ---"
  if [ -f "$f" ]; then sha256sum "$f" 2>&1; stat -c '%s %y %n' "$f" 2>&1; echo "NF_SHIP_EE_values:"; grep -o 'NF_SHIP_EE:[0-9]*' "$f" 2>&1 | sort | uniq -c; echo "NF_SHIP_EE_total_count=$(grep -o 'NF_SHIP_EE' "$f" 2>/dev/null | wc -l)"; echo "title:"; grep -o '<title>[^<]*</title>' "$f" 2>&1 | head -5; else echo "FILE_ABSENT $f explicit"; fi
done
echo "--- assets ---"; ls ~/fox-phext-launch/site/assets/ 2>&1
echo "assets_numeric_max=$(ls ~/fox-phext-launch/site/assets/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1)"
if [ -d ~/fox-phext-launch/site/assets/1315 ]; then echo "ASSETS_1315_EXISTS=YES"; else echo "ASSETS_1315_ABSENT explicit NO"; fi
echo "--- webroot (read-only) ---"
WF=/sites/web/fox.phext.io/index.html
if [ -f "$WF" ]; then echo "webroot_file=$WF readable=yes"; grep -o 'NF_SHIP_EE:[0-9]*' "$WF" 2>&1 | sort | uniq -c; else echo "webroot $WF not readable/absent explicit"; ls /sites/web/fox.phext.io/ 2>&1 | head; fi
AWS_EOF
timeout 60 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' < /tmp/awsbox-check-ee1319.sh 2>&1
echo "awsbox_ssh_exit=$?"
echo "=== END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "=== DONE ==="
