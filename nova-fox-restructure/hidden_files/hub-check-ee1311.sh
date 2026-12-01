#!/bin/bash
# Read-only verifier EE1311 - Nova Fox dev loop. Runs ON aletheia-core.
# No edits/commits/push/merge/stamp/stage, no credential files, no Jenkins API.
# Only permitted mutation: git fetch origin exo in ~/nf-repo.
set +e
CUT_UTC='2026-11-28 14:42:00 UTC'
CUT_LABEL='2026-11-28 08:42 CST'
STAMP='1742cbf8d93eabe7936d46dffa64b42d45c6735c'
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_START=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT_UTC ($CUT_LABEL) stamp_commit=$STAMP"

echo "=== 1 GIT EXO ==="
git -C ~/nf-repo ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
git -C ~/nf-repo fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git -C ~/nf-repo rev-parse origin/exo 2>&1)"
echo "local_HEAD=$(git -C ~/nf-repo rev-parse HEAD 2>&1) branch=$(git -C ~/nf-repo branch --show-current 2>&1)"
git -C ~/nf-repo log -5 --format='%H %ci %s' origin/exo 2>&1
echo "--- status ---"
git -C ~/nf-repo status --porcelain 2>&1 | head -80; echo "status_end"
git -C ~/nf-repo status -sb 2>&1 | head -20
git -C ~/nf-repo worktree list 2>&1
echo "--- advance beyond stamp ---"
if [ "$(git -C ~/nf-repo rev-parse origin/exo 2>/dev/null)" = "$STAMP" ]; then echo "ORIGIN_EXO_EQUALS_STAMP=YES"; else echo "ORIGIN_EXO_EQUALS_STAMP=NO"; fi
echo "commits_stamp..origin_exo_count=$(git -C ~/nf-repo rev-list --count $STAMP..origin/exo 2>&1)"
git -C ~/nf-repo log --format='%H %ci %s' $STAMP..origin/exo 2>&1 | head -50
echo "commits_stamp..HEAD_count=$(git -C ~/nf-repo rev-list --count $STAMP..HEAD 2>&1)"
echo "--- commits on any ref since cutoff ---"
git -C ~/nf-repo log --all --since="$CUT_UTC" --format='%H %ci %d %s' 2>&1 | head -100
echo "commits_any_ref_since_cutoff_count=$(git -C ~/nf-repo log --all --since="$CUT_UTC" --format='%H' 2>/dev/null | wc -l)"
echo "--- for-each-ref recent ---"
git -C ~/nf-repo for-each-ref --sort=-committerdate --format='%(refname) %(objectname) %(committerdate:iso8601) %(subject)' 2>&1 | head -60

echo "=== 2 REBASE-NEEDED ==="
total=0
for w in ~/nf-repo ~/nf-*; do if [ -d "$w" ]; then c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "REBASE $w count=$c"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -10; total=$((total+c)); fi; done
echo "REBASE_TOTAL_NF=$total"
echo "REBASE_HOME_MD_count=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20
echo "rebase_done explicit_zero_if_counts_0"

echo "=== 3 PENDING MERGE REQUESTS ==="
echo "merge_request_home_md_count=$(grep -rn 'MERGE REQUEST' ~/ --max-depth=3 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'MERGE REQUEST' ~/ --max-depth=3 --include='*.md' 2>/dev/null | head -100
mr_total=0
for w in ~/nf-repo ~/nf-*; do if [ -d "$w" ]; then c=$(grep -rn 'MERGE REQUEST' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "MR $w count=$c"; grep -rn 'MERGE REQUEST' "$w" --exclude-dir=.git 2>/dev/null | head -10; mr_total=$((mr_total+c)); fi; done
echo "MERGE_REQUEST_NF_TOTAL=$mr_total"
echo "merge_request_done explicit_zero_if_counts_0"

echo "=== 4 JENKINS ON-DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -30
  echo "builds_ge47:"; ls "$JDIR/builds" 2>/dev/null | awk '$1>=47' | sort -n; echo "builds_ge47_count=$(ls $JDIR/builds 2>/dev/null | awk '$1>=47' | wc -l)"
  for n in 46 47 48 49 50; do
    if [ -d "$JDIR/builds/$n" ]; then
      echo "--- BUILD $n EXISTS ---"
      grep -a -E '<result>|<duration>|<timestamp>|<building>' "$JDIR/builds/$n/build.xml" 2>&1 | head -20
      if [ -f "$JDIR/builds/$n/log" ]; then stat -c '%s %y %n' "$JDIR/builds/$n/log" 2>&1; echo "E2E_LINES_BUILD$n:"; grep -aE 'E2E-BEGIN|E2E-SUMMARY|E2E-END|passed|failed' "$JDIR/builds/$n/log" 2>&1 | tail -30; echo "FAIL_LIST_BUILD$n:"; grep -a 'FAIL' "$JDIR/builds/$n/log" 2>&1 | head -60; fi
    else echo "BUILD${n}_ABSENT explicit"; fi
  done
  echo "--- latest completed determination ---"
  for d in $(ls "$JDIR/builds" 2>/dev/null | sort -nr | head -10); do echo "build $d result=$(grep -a -o '<result>[^<]*</result>' $JDIR/builds/$d/build.xml 2>/dev/null | head -1)"; done
else echo "JENKINS_DIR_ABSENT $JDIR"; ls /var/lib/jenkins/jobs/ 2>&1 | head -20; fi
echo "jenkins_done expected_46_260_pass_3_fail_per_log"

echo "=== 5 GROK MAILBOXES ==="
for D in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do
  echo "DIR $D"
  if [ -d "$D" ]; then
    echo "new_files_since_cutoff_count=$(find "$D" -maxdepth 1 -type f -newermt "$CUT_UTC" 2>/dev/null | wc -l)"
    find "$D" -maxdepth 1 -type f -newermt "$CUT_UTC" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>&1 | sort
    echo "--- ls -lt $D top 15 ---"; ls -lt "$D" 2>&1 | head -16
    echo "--- subdirs ---"; ls -la "$D" 2>&1 | head -30
    if [ -d "$D/done" ]; then echo "done_new_count=$(find "$D/done" -maxdepth 1 -type f -newermt "$CUT_UTC" 2>/dev/null | wc -l)"; find "$D/done" -maxdepth 1 -type f -newermt "$CUT_UTC" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>&1 | sort; ls -lt "$D/done" 2>&1 | head -10; fi
  else echo "DIR_MISSING $D explicit"; fi
done
echo "--- ack file presence ---"
ls -l /chat/penelope/inbox/20261128T142954Z-grok-demo71-replay-ack.md 2>&1
echo "--- VERDICT search in maildirs (any + newer) ---"
grep -rn -i 'VERDICT' /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -60
echo "verdict_grep_count=$(grep -rn -i 'VERDICT' /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | wc -l)"
echo "new_verdict_files_since_cutoff:"
for D in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do find "$D" -maxdepth 1 -type f -newermt "$CUT_UTC" 2>/dev/null | while read f; do if grep -qi 'VERDICT' "$f" 2>/dev/null; then echo "VERDICT_NEW_FILE $f"; fi; done; done
echo "verdict_new_done empty_above_means_zero_new_verdict"
echo "--- Packet 4 literal hits ---"
for D in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do if [ -d "$D" ]; then echo "PACKET4 $D literal_file_count=$(grep -rl 'Packet 4' "$D" 2>/dev/null | wc -l) line_count=$(grep -rn 'Packet 4' "$D" 2>/dev/null | wc -l)"; grep -rn 'Packet 4' "$D" 2>/dev/null | head -10; echo "PACKET4i $D insensitive_file_count=$(grep -rli 'packet 4' "$D" 2>/dev/null | wc -l)"; grep -rli 'packet 4' "$D" 2>/dev/null | head -10; fi; done

echo "=== 6 AWSBOX STAGING VIA HUB ROUTE ==="
cat > /tmp/awsbox-check-ee1311.sh <<'AWS_EOF'
#!/bin/bash
set +e
echo "awsbox_hostname=$(hostname) user=$(whoami)"
for f in ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; do
  echo "--- FILE $f ---"
  if [ -f "$f" ]; then sha256sum "$f" 2>&1; stat -c '%s %y %n' "$f" 2>&1; echo "NF_SHIP_EE_values:"; grep -o 'NF_SHIP_EE:[0-9]*' "$f" 2>&1 | sort | uniq -c; echo "NF_SHIP_EE_total_count=$(grep -o 'NF_SHIP_EE' "$f" 2>/dev/null | wc -l)"; echo "title:"; grep -o '<title>[^<]*</title>' "$f" 2>&1 | head -5; grep -o 'Nova Fox (EE[0-9]*)' "$f" 2>&1 | sort | uniq -c | head -10; else echo "FILE_ABSENT $f explicit"; fi
done
echo "--- webroot check simple ---"
ls -la /var/www/html/index.html /srv/www/index.html ~/fox-phext-launch/webroot/index.html 2>&1 | head -20
for wf in /var/www/html/index.html; do if [ -f "$wf" ]; then echo "WEBROOT_FILE $wf"; sha256sum "$wf" 2>&1; grep -o 'NF_SHIP_EE:[0-9]*' "$wf" 2>&1 | sort | uniq -c; grep -o '<title>[^<]*</title>' "$wf" 2>&1 | head -3; fi; done
echo "--- curl fox.phext.io simple (awsbox local) ---"
timeout 15 curl -s https://fox.phext.io/ 2>&1 | head -c 2000; echo ""
echo "curl_fox_exit=$?"
AWS_EOF
timeout 60 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' < /tmp/awsbox-check-ee1311.sh 2>&1
echo "awsbox_ssh_exit=$?"
echo "--- hub-side curl fox.phext.io simple ---"
timeout 15 curl -s https://fox.phext.io/ 2>&1 | head -c 2000; echo ""
echo "hub_curl_fox_done if_empty_or_failed_say_not_checkable_from_this_output"

echo "=== 7 PROCESSES + WORLD-GEO / DEMO72+ EVIDENCE ==="
echo "--- live consumer/finisher/world-geo/demo72+ processes ---"
ps -eo pid,lstart,etime,args 2>&1 | grep -iE 'consumer|finisher|world-geo|world_geo|F-GAME|demo7[2-9]|demo[8-9][0-9]' | grep -v grep | head -60
echo "ps_consumer_done empty=no_such_process"
ps -eo pid,lstart,etime,args 2>&1 | grep -iE 'nova-fox|nf-|cdp_test|jenkins|node' | grep -v grep | head -60
echo "ps_nf_done empty=no_such_process"
echo "--- branches since stamp / all branches ---"
git -C ~/nf-repo branch -a 2>&1 | head -100
git -C ~/nf-repo branch -a --sort=-committerdate --format='%(refname) %(objectname:short) %(committerdate:iso8601) %(subject)' 2>&1 | head -60
echo "--- worktrees ---"
git -C ~/nf-repo worktree list 2>&1
for w in ~/nf-repo ~/nf-*; do if [ -d "$w/.git" ] || [ -f "$w/.git" ]; then echo "WT $w HEAD=$(git -C "$w" rev-parse HEAD 2>&1) branch=$(git -C "$w" branch --show-current 2>&1)"; fi; done
echo "--- builds/demoNN listing in nf-repo and worktrees ---"
ls -d ~/nf-repo/builds/demo* 2>&1 | tail -30
echo "demo72plus_in_nf_repo:"; ls -d ~/nf-repo/builds/demo72 ~/nf-repo/builds/demo73 ~/nf-repo/builds/demo7[2-9] ~/nf-repo/builds/demo[8-9]* 2>&1
for w in ~/nf-*; do if [ -d "$w/builds" ]; then echo "WT_BUILDS $w"; ls -d "$w"/builds/demo* 2>&1 | tail -20; fi; done
echo "--- files/branches/commits newer than cutoff mentioning F-GAME-7/8/9 ---"
echo "commits_since_cutoff_with_FGAME:"
git -C ~/nf-repo log --all --since="$CUT_UTC" --format='%H %ci %s%n%b' 2>&1 | grep -i -C2 'F-GAME' | head -60
echo "fgame_commit_grep_done empty=zero"
echo "files_newer_than_cutoff_in_nf:"
find ~/nf-repo ~/nf-* -type f -newermt "$CUT_UTC" 2>/dev/null | grep -v '/.git/' | head -100
echo "newer_files_count=$(find ~/nf-repo ~/nf-* -type f -newermt "$CUT_UTC" 2>/dev/null | grep -v '/.git/' | wc -l)"
echo "--- F-GAME-7/8/9 content grep (hub, nf + home md + /tmp recent) ---"
grep -rn -E 'F-GAME-(7|8|9)' ~/nf-repo ~/nf-* --exclude-dir=.git 2>/dev/null | head -60
echo "fgame_nf_count=$(grep -rn -E 'F-GAME-(7|8|9)' ~/nf-repo ~/nf-* --exclude-dir=.git 2>/dev/null | wc -l)"
grep -rn -E 'F-GAME-(7|8|9)' ~/ --max-depth=3 --include='*.md' 2>/dev/null | head -60
echo "fgame_home_md_count=$(grep -rn -E 'F-GAME-(7|8|9)' ~/ --max-depth=3 --include='*.md' 2>/dev/null | wc -l)"
find ~ /tmp -type f -newermt "$CUT_UTC" 2>/dev/null | grep -v '/.git/' | head -2000 | while read f; do if grep -a -q -E 'F-GAME-(7|8|9)' "$f" 2>/dev/null; then echo "FGAME_NEWER_FILE $f"; grep -a -n -E 'F-GAME-(7|8|9)' "$f" 2>/dev/null | head -10; fi; done | head -100
echo "fgame_newer_done empty=zero_newer"

echo "=== 8 LOAD END / SNAPSHOT END ==="
echo "load_end:"; cat /proc/loadavg; uptime
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "=== DONE ==="
