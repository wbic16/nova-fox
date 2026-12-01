#!/bin/bash
# Read-only verifier EE1310 - Nova Fox EE1306 ship provenance. Runs ON aletheia-core.
# No edits/commits/push/merge/stamp/stage, no credential files, no Jenkins API.
# Only permitted mutation: git fetch origin exo in ~/nf-repo.
set +e
echo "=== 0 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_START=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime

echo "=== 1 ORIGIN/EXO TIP ==="
echo "--- git ls-remote origin exo (in ~/nf-repo) ---"
git -C ~/nf-repo ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
echo "--- fetch origin exo (allowed) ---"
git -C ~/nf-repo fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git -C ~/nf-repo rev-parse origin/exo 2>&1)"
echo "origin_exo_short=$(git -C ~/nf-repo rev-parse --short origin/exo 2>&1)"
echo "expected_tip_prefix=1742cbf"
git -C ~/nf-repo rev-parse --verify 1742cbf 2>&1; echo "verify_1742cbf_exit=$?"
FULL1742=$(git -C ~/nf-repo rev-parse 1742cbf 2>/dev/null)
echo "full_1742cbf=$FULL1742"
if [ "$(git -C ~/nf-repo rev-parse origin/exo 2>/dev/null)" = "$FULL1742" ]; then echo "TIP_EQUALS_1742CBF=YES"; else echo "TIP_EQUALS_1742CBF=NO"; fi
echo "--- parent of tip ---"
git -C ~/nf-repo log -1 --format='tip=%H parents=%P subject=%s' origin/exo 2>&1
echo "--- d924afd full ---"
git -C ~/nf-repo rev-parse d924afd 2>&1; echo "verify_d924afd_exit=$?"
git -C ~/nf-repo merge-base --is-ancestor d924afd origin/exo 2>&1; echo "d924afd_ancestor_of_origin_exo_exit=$? (0=yes)"
git -C ~/nf-repo merge-base --is-ancestor d924afd 1742cbf 2>&1; echo "d924afd_ancestor_of_1742cbf_exit=$? (0=yes)"
echo "--- log -5 origin/exo ---"
git -C ~/nf-repo log -5 --format='%H %ci %s' origin/exo 2>&1

echo "=== 2 REBASE-NEEDED ==="
total=0
for w in ~/nf-repo ~/nf-*; do if [ -d "$w" ]; then c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "REBASE $w count=$c"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -10; total=$((total+c)); fi; done
echo "REBASE_TOTAL_NF=$total"
echo "REBASE_HOME_MD_count=$(grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20
echo "rebase_done explicit_zero_if_counts_0"

echo "=== 3 PENDING MERGE REQUESTS ==="
echo "--- grep MERGE REQUEST in hub home *.md (maxdepth 3) ---"
grep -rn 'MERGE REQUEST' ~/ --max-depth=3 --include='*.md' 2>/dev/null | head -100
echo "merge_request_home_md_count=$(grep -rn 'MERGE REQUEST' ~/ --max-depth=3 --include='*.md' 2>/dev/null | wc -l)"
echo "--- grep MERGE REQUEST in nf worktrees (exclude .git) ---"
for w in ~/nf-repo ~/nf-*; do if [ -d "$w" ]; then echo "MR $w count=$(grep -rn 'MERGE REQUEST' "$w" --exclude-dir=.git 2>/dev/null | wc -l)"; grep -rn 'MERGE REQUEST' "$w" --exclude-dir=.git 2>/dev/null | head -10; fi; done
echo "merge_request_done"

echo "=== 4 AWSBOX STAGING VIA HUB ROUTE ==="
cat > /tmp/awsbox-check-ee1310.sh <<'AWS_EOF'
#!/bin/bash
set +e
echo "awsbox_hostname=$(hostname) user=$(whoami)"
for f in ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; do
  echo "--- FILE $f ---"
  if [ -f "$f" ]; then
    sha256sum "$f" 2>&1
    stat -c '%s %y %n' "$f" 2>&1
    echo "NF_SHIP_EE_values:"; grep -o 'NF_SHIP_EE:[0-9]*' "$f" 2>&1 | sort | uniq -c
    echo "NF_SHIP_EE_total_count=$(grep -o 'NF_SHIP_EE' "$f" 2>/dev/null | wc -l)"
    echo "NF_SHIP_EE_1273_count=$(grep -o 'NF_SHIP_EE:1273' "$f" 2>/dev/null | wc -l)"
    echo "NF_SHIP_EE_1306_count=$(grep -o 'NF_SHIP_EE:1306' "$f" 2>/dev/null | wc -l)"
    echo "title_grep:"; grep -o '<title>[^<]*</title>' "$f" 2>&1 | head -5
    grep -o 'Nova Fox (EE[0-9]*)' "$f" 2>&1 | sort | uniq -c | head -10
  else echo "FILE_ABSENT $f"; fi
done
echo "--- ls site/ ---"
ls -la ~/fox-phext-launch/site/ 2>&1 | head -40
echo "--- ls site/assets/ ---"
ls -la ~/fox-phext-launch/site/assets/ 2>&1 | head -40
echo "--- ls site/assets/1306/ (count) ---"
ls ~/fox-phext-launch/site/assets/1306/ 2>&1 | head -50
echo "assets_1306_count=$(ls ~/fox-phext-launch/site/assets/1306/ 2>/dev/null | wc -l)"
echo "--- backup dir ---"
ls -ld ~/fox-phext-launch/site.bak-ee1273-20261128142040 2>&1
if [ -d ~/fox-phext-launch/site.bak-ee1273-20261128142040 ]; then echo "BACKUP_DIR_EXISTS=YES"; echo "backup_file_count=$(find ~/fox-phext-launch/site.bak-ee1273-20261128142040 -type f 2>/dev/null | wc -l)"; echo "backup_total_bytes=$(du -sb ~/fox-phext-launch/site.bak-ee1273-20261128142040 2>/dev/null | awk '{print $1}')"; else echo "BACKUP_DIR_EXISTS=NO"; fi
AWS_EOF
timeout 60 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' < /tmp/awsbox-check-ee1310.sh 2>&1
echo "awsbox_ssh_exit=$?"
echo "expected_lite_sha=80bacafb6eb960063076a8afbb460d853d15b51b983837a923320bc94ede1c92 expected_lite_size=10870"
echo "expected_full_sha_prefix=47fda2b6 expected_full_size=6041569"

echo "=== 5 GROK RE-PLAYTEST MAIL ==="
TARGET='20261128T142800Z-penelope-demo71-replaytest.md'
echo "--- /chat/grok/inbox target presence ---"
ls -l "/chat/grok/inbox/$TARGET" 2>&1
if [ -f "/chat/grok/inbox/$TARGET" ]; then echo "GROK_INBOX_TARGET_PRESENT=YES"; stat -c '%s %y %n' "/chat/grok/inbox/$TARGET" 2>&1; grep -m5 -iE '^(from|re|subject):' "/chat/grok/inbox/$TARGET" 2>&1; else echo "GROK_INBOX_TARGET_PRESENT=NO"; fi
echo "--- ls -lt /chat/grok/inbox (top) ---"
ls -lt /chat/grok/inbox 2>&1 | head -20
# 2026-11-28 08:28 CST = 2026-11-28 14:28:00 UTC
CUT_MAIL='2026-11-28 14:28:00 UTC'
echo "--- files newer than $CUT_MAIL (08:28 CST) in /chat/penelope/inbox + /chat/grok/outbox ---"
for D in /chat/penelope/inbox /chat/grok/outbox; do
  echo "DIR $D"
  if [ -d "$D" ]; then
    find "$D" -maxdepth 1 -type f -newermt "$CUT_MAIL" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>&1 | sort
    echo "newer_count_$D=$(find "$D" -maxdepth 1 -type f -newermt "$CUT_MAIL" 2>/dev/null | wc -l)"
    echo "--- ls -lt $D top 15 ---"; ls -lt "$D" 2>&1 | head -16
  else echo "DIR_MISSING $D"; fi
done
echo "--- headers of any newer files (penelope inbox + grok outbox) ---"
for D in /chat/penelope/inbox /chat/grok/outbox; do
  if [ -d "$D" ]; then
    for f in $(find "$D" -maxdepth 1 -type f -newermt "$CUT_MAIL" 2>/dev/null | sort | head -30); do
      echo "FILE $f size=$(stat -c %s "$f" 2>&1) mtime=$(stat -c %y "$f" 2>&1)"; grep -m5 -iE '^(from|re|subject):' "$f" 2>/dev/null; echo "headers_end"
    done
  fi
done
echo "--- Packet 4 hits (literal, case-sensitive + case-insensitive) ---"
for D in /chat/grok/inbox /chat/grok/outbox /chat/penelope/inbox; do
  if [ -d "$D" ]; then
    echo "PACKET4 $D literal_count=$(grep -rl 'Packet 4' "$D" 2>/dev/null | wc -l) files:"; grep -rl 'Packet 4' "$D" 2>/dev/null | head -10
    grep -rn 'Packet 4' "$D" 2>/dev/null | head -10
    echo "PACKET4i $D insensitive_file_count=$(grep -rli 'packet 4' "$D" 2>/dev/null | wc -l)"; grep -rli 'packet 4' "$D" 2>/dev/null | head -10
  else echo "PACKET4 DIR_MISSING $D"; fi
done
echo "--- replaytest-related files any dir ---"
grep -rli 'replaytest\|re-playtest' /chat/grok/inbox /chat/grok/outbox /chat/penelope/inbox 2>/dev/null | head -20
ls -lt /chat/grok/outbox 2>&1 | head -20
echo "grok_done"

echo "=== 6 LIVE PROCESSES + LOAD ==="
echo "--- consumer/finisher/ship/stage processes ---"
ps -eo pid,lstart,etime,args 2>&1 | grep -iE 'consumer|finisher|nf-ship|ship|stage|demo71|nova-fox' | grep -v grep | head -60
echo "ps_ship_done empty=no_such_process"
echo "--- node/chrome/http.server processes ---"
ps -eo pid,etime,args 2>&1 | grep -iE 'node|chrome|chromium|http.server' | grep -v grep | head -60
echo "ps_node_done"
echo "--- all non-kernel user processes (top by etime, capped) ---"
ps aux 2>&1 | head -40
echo "load_end:"; cat /proc/loadavg; uptime

echo "=== 7 SNAPSHOT END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2 EE_NOW_START=$EE"
echo "=== DONE ==="
