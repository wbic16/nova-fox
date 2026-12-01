#!/bin/bash
# Read-only verifier EE1318 - Nova Fox dev loop. Runs ON aletheia-core.
# No edits/commits/push/merge/stamp/stage, no Jenkins trigger, no credential files, NO git fetch.
set +e
EXPECTED='d485d6c85b9dda4a1b42fcfeaf6d4d4b5af216f5'
echo "=== 1 TIME / EE ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"

echo "=== 2 NF-GFIX GIT EXO ==="
echo "--- ls-remote origin exo (in ~/nf-gfix) ---"
LSR=$(git -C ~/nf-gfix ls-remote origin exo 2>&1); echo "$LSR"; echo "ls_remote_exit=$?"
LSR_HASH=$(echo "$LSR" | awk '{print $1}')
echo "lsremote_hash=$LSR_HASH"
echo "expected_hash=$EXPECTED"
if [ "$LSR_HASH" = "$EXPECTED" ]; then echo "EXO_EQUALS_EXPECTED=YES"; else echo "EXO_EQUALS_EXPECTED=NO"; fi
echo "branch=$(git -C ~/nf-gfix branch --show-current 2>&1)"
echo "HEAD=$(git -C ~/nf-gfix rev-parse HEAD 2>&1)"
echo "--- status -sb ---"
git -C ~/nf-gfix status -sb 2>&1 | head -30
echo "--- status --porcelain ---"
git -C ~/nf-gfix status --porcelain 2>&1 | head -80; echo "status_porcelain_end"
echo "--- log -5 HEAD ---"
git -C ~/nf-gfix log -5 --format='%H %ci %s' HEAD 2>&1
echo "--- commits on exo since expected (using local objects only, no fetch) ---"
if [ "$LSR_HASH" = "$EXPECTED" ]; then
  echo "COMMITS_ON_EXO_SINCE_EXPECTED=0 explicit (ls-remote equals expected)"
else
  echo "lsremote differs; attempting local log $EXPECTED..$LSR_HASH (may fail if object not present locally, no fetch performed)"
  git -C ~/nf-gfix log --format='%H %ci %s' "$EXPECTED..$LSR_HASH" 2>&1 | head -50
  echo "count_local=$(git -C ~/nf-gfix rev-list --count "$EXPECTED..$LSR_HASH" 2>&1)"
fi
# Also check if expected commit is known locally and what local origin/exo ref says (may be stale, label it)
echo "local_origin_exo_ref=$(git -C ~/nf-gfix rev-parse origin/exo 2>&1) NOTE_local_ref_only_not_lsremote"
git -C ~/nf-gfix log -3 --format='%H %ci %s' origin/exo 2>&1 | head -10

echo "=== 3 REBASE-NEEDED / MERGE REQUEST FLAGS ==="
total=0
for w in ~/nf-gfix ~/nf-repo ~/nf-*; do if [ -d "$w" ]; then c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "REBASE $w count=$c"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -10; total=$((total+c)); fi; done
echo "REBASE_TOTAL_NF=$total"
echo "REBASE_HOME_MD_count=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20
echo "rebase_done explicit_zero_if_counts_0"
mr_total=0
for w in ~/nf-gfix ~/nf-repo ~/nf-*; do if [ -d "$w" ]; then c=$(grep -rn 'MERGE REQUEST' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "MR $w count=$c"; grep -rn 'MERGE REQUEST' "$w" --exclude-dir=.git 2>/dev/null | head -10; mr_total=$((mr_total+c)); fi; done
echo "MERGE_REQUEST_NF_TOTAL=$mr_total"
echo "MERGE_REQUEST_HOME_MD_count=$(grep -rn 'MERGE REQUEST' ~/ --max-depth=3 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'MERGE REQUEST' ~/ --max-depth=3 --include='*.md' 2>/dev/null | head -50
echo "merge_request_done explicit_zero_if_counts_0"

echo "=== 4 JENKINS NOVA-FOX-E2E BUILD 48 ON-DISK ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "jenkins_dir=$JDIR"
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list_all:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -40
  echo "builds_ge49:"; ls "$JDIR/builds" 2>/dev/null | awk '$1>=49' | sort -n; echo "builds_ge49_count=$(ls $JDIR/builds 2>/dev/null | awk '$1>=49' | wc -l)"
  for n in 48 49 50; do
    if [ -d "$JDIR/builds/$n" ]; then
      echo "--- BUILD $n EXISTS ---"
      grep -a -E '<result>|<duration>|<timestamp>|<building>' "$JDIR/builds/$n/build.xml" 2>&1 | head -20
      if [ -f "$JDIR/builds/$n/log" ]; then
        stat -c '%s %y %n' "$JDIR/builds/$n/log" 2>&1
        echo "E2E_LINES_BUILD$n:"; grep -aE 'E2E-BEGIN|E2E-SUMMARY|E2E-END|passed|failed|Passed|Failed' "$JDIR/builds/$n/log" 2>&1 | tail -40
        echo "FAIL_LIST_BUILD$n:"; grep -a 'FAIL' "$JDIR/builds/$n/log" 2>&1 | head -80
        echo "LOG_TAIL_BUILD$n:"; tail -60 "$JDIR/builds/$n/log" 2>&1
      else echo "BUILD${n}_LOG_ABSENT explicit"; fi
    else echo "BUILD${n}_ABSENT explicit"; fi
  done
else echo "JENKINS_DIR_ABSENT $JDIR explicit"; ls /var/lib/jenkins/jobs/ 2>&1 | head -20; fi
echo "jenkins_done"

echo "=== 5 AWSBOX STAGING VIA HUB ROUTE ==="
cat > /tmp/awsbox-check-ee1318.sh <<'AWS_EOF'
#!/bin/bash
set +e
echo "awsbox_hostname=$(hostname) user=$(whoami)"
for f in ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; do
  echo "--- FILE $f ---"
  if [ -f "$f" ]; then
    sha256sum "$f" 2>&1; stat -c '%s %y %n' "$f" 2>&1
    echo "NF_SHIP_EE_values:"; grep -o 'NF_SHIP_EE:[0-9]*' "$f" 2>&1 | sort | uniq -c
    echo "NF_SHIP_EE_total_count=$(grep -o 'NF_SHIP_EE' "$f" 2>/dev/null | wc -l)"
    echo "title:"; grep -o '<title>[^<]*</title>' "$f" 2>&1 | head -5
  else echo "FILE_ABSENT $f explicit"; fi
done
echo "--- assets listing ---"
ls ~/fox-phext-launch/site/assets/ 2>&1
echo "assets_numeric_max=$(ls ~/fox-phext-launch/site/assets/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1)"
echo "assets_1315_dir_exists:"; if [ -d ~/fox-phext-launch/site/assets/1315 ]; then echo "YES_1315_EXISTS"; else echo "NO_1315_ABSENT explicit"; fi
echo "assets_1306_dir_exists:"; if [ -d ~/fox-phext-launch/site/assets/1306 ]; then echo "YES_1306_EXISTS count=$(ls ~/fox-phext-launch/site/assets/1306/ 2>/dev/null | wc -l)"; else echo "NO_1306_ABSENT explicit"; fi
AWS_EOF
timeout 60 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' < /tmp/awsbox-check-ee1318.sh 2>&1
echo "awsbox_ssh_exit=$?"

echo "=== 6 DEMO72 BUILT FILE ON HUB ==="
F=~/nf-gfix/builds/demo72/index.html
echo "--- FILE $F ---"
if [ -f "$F" ]; then
  sha256sum "$F" 2>&1; stat -c '%s %y %n' "$F" 2>&1
  echo "NF_SHIP_EE_values:"; grep -o 'NF_SHIP_EE:[0-9]*' "$F" 2>&1 | sort | uniq -c
  echo "NF_SHIP_EE_total_count=$(grep -o 'NF_SHIP_EE' "$F" 2>/dev/null | wc -l)"
  echo "title:"; grep -o '<title>[^<]*</title>' "$F" 2>&1 | head -5
else echo "FILE_ABSENT $F explicit"; ls ~/nf-gfix/builds/ 2>&1 | tail -20; ls ~/nf-gfix/builds/demo72/ 2>&1 | head -20; fi

echo "=== END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "=== DONE ==="
