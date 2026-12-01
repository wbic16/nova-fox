#!/bin/bash
# Read-only verifier EE1269 - Nova Fox. No edits/commits/push/stamp/stage/Jenkins trigger. No credential files.
set +e
CUT='2026-11-28 09:57:42 UTC'
CUT_UNIX=1795859862
echo "=== 0 SNAPSHOT LOAD START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 03:57:42 CST cutoff_unix=$CUT_UNIX"

echo "=== 1 EXO / NF-REPO ==="
cd ~/nf-repo 2>&1 || echo "ERROR_NO_NF_REPO"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
echo "HEAD=$(git rev-parse HEAD 2>&1)"
echo "HEAD_short=$(git rev-parse --short HEAD 2>&1)"
echo "origin_exo_local=$(git rev-parse origin/exo 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "local_status_short:"; git status --short 2>&1 | head -60; echo "status_end"
echo "prior exo_remote=86ba3f945722af3d53f0864b5f2d038c31d00c4e nf_repo_HEAD=cbbafe1 untracked=builds/demo28/ only(per task)"

echo "=== 2 A2 BRANCH TIPS ==="
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"; git log -1 --format='commit_time %ci %H %s' "$b" 2>&1; done
echo "priors: a2-move=c380bf8 a2-load=3df3b76 a2-portal=f156e2a a2-grav=46869e4 a2-monster=c166396 a2-carve=6cc00f3 a2-skysso=a95382b a2-dial=65f7dcb a2-polish=2b0b2d8 a2-narr=a54c94d a2-harness=c1c1749"
echo "--- commits since cutoff on any branch ---"
git log --all --since='2026-11-28 09:57:42 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_done empty_above=zero"
echo "--- range since prior tip per branch ---"
for pair in "a2-move c380bf8" "a2-load 3df3b76" "a2-portal f156e2a" "a2-grav 46869e4" "a2-monster c166396" "a2-carve 6cc00f3" "a2-skysso a95382b" "a2-dial 65f7dcb" "a2-polish 2b0b2d8" "a2-narr a54c94d" "a2-harness c1c1749"; do set -- $pair; echo "RANGE $1 since $2:"; git log --oneline $2..$1 2>&1 | head -20; echo "range_done_$1 empty=unchanged"; done
echo "worktree_list:"; git worktree list 2>&1
echo "--- REBASE-NEEDED ---"
grep -rn 'REBASE-NEEDED' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -40; echo "REBASE_GREP_DONE no_lines_above=zero_hits_worktrees"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20; echo "rebase_home_md_done"
echo "--- all worktree status ---"
for d in ~/nf-repo ~/nf-a2-*; do if [ -d "$d/.git" ] || [ -f "$d/.git" ]; then echo "--- WT $d HEAD=$(git -C $d rev-parse --short HEAD 2>&1) branch=$(git -C $d branch --show-current 2>&1)"; git -C "$d" status --short 2>&1 | head -40; echo "wt_status_end $d"; fi; done

echo "=== 3 F-GAME FIXTURES F1-F6 ==="
echo "--- live fv processes ---"; ps aux 2>&1 | grep -E 'fv-run|fv-f[0-9]|fv-recon|nf-fv-|nf-dbg' | grep -v grep | head -40; echo "ps_fv_done empty_above=no_live_fv"
echo "--- fv files in home ---"; ls -lt --time-style=full-iso ~/fv-* 2>&1 | head -40
echo "--- fv files edited since cutoff ---"; find ~ /tmp -maxdepth 3 -type f -newermt "$CUT" \( -iname '*fv*' -o -iname '*fixture*' -o -iname '*F-GAME*' -o -iname '*verdict*' \) -not -path '*/.git/*' -not -path '*/nf-fv-*/*' -not -path '*/nf-dbg*/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "fv_newer_done empty_above=zero"
echo "--- stat key fv files ---"; stat -c '%s %y %n' ~/fv-run.mjs ~/fv-run.sh ~/fv-f4dbg.mjs ~/fv-f5dbg.mjs ~/fv-recon10.sh ~/fv-http.log 2>&1
echo "--- persisted verdict grep ALL fv-* ---"; grep -rn -E 'PASS ::|FAIL ::|RESULT|ALL-PASS|FAILURES=' ~/fv-* 2>/dev/null | head -80; echo "fv_verdict_done empty=zero_persisted"
echo "--- verdict search home maxdepth3 + tmp maxdepth2 newer than cutoff ---"
find ~ -maxdepth 3 -type f -newermt "$CUT" -not -path '*/.git/*' 2>/dev/null | head -1000 | xargs grep -l -E 'PASS ::|FAIL ::|RESULT|F-GAME' 2>/dev/null | head -40; echo "verdict_home_newer_done empty=zero"
find /tmp -maxdepth 2 -type f -newermt "$CUT" -not -path '*GPUCache*' -not -path '*/nf-fv-*/*' -not -path '*/nf-dbg*/*' 2>/dev/null | head -1000 | xargs grep -l -E 'PASS ::|FAIL ::|RESULT|F-GAME' 2>/dev/null | head -40; echo "verdict_tmp_newer_done empty=zero"
echo "--- verdict files anywhere plausible (names) ---"; find ~ /tmp -maxdepth 4 \( -iname '*verdict*' -o -iname '*F-GAME*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "verdict_names_done empty=zero_anywhere_searched"
echo "--- grep F-GAME in tmp logs and repos ---"; grep -rn 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' 2>/dev/null | head -40; echo "fgame_tmp_done"; grep -rn 'F-GAME' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -40; echo "fgame_repo_done"
echo "--- coordinator notes search ---"; find ~ -maxdepth 3 -type f \( -iname '*coordinat*' -o -iname '*note*' \) -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -40; echo "coord_notes_newer_done"
grep -rn -E 'PASS ::|FAIL ::' ~ --maxdepth=3 --exclude-dir=.git 2>/dev/null | head -40; echo "passfail_home_maxdepth3_done empty=zero"

echo "=== 4 GROK PACKET 4 ==="
grep -rln "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -20; echo "packet4_grep_done empty=zero"
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do echo "DIR $d:"; ls -ld "$d" 2>&1; if [ -d "$d" ]; then echo "newest_5:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -7; echo "files_newer_than_cutoff:"; find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done_$d empty_above=zero"; else echo "ERROR_DIR_MISSING $d"; fi; done
echo "prior_grok_newest=2026-11-28 01:33 CST explicit_zero_packet4"

echo "=== 5 JENKINS NOVA-FOX-E2E ON DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1) prior=40"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  for n in 39 40 41; do if [ -d "$JDIR/builds/$n" ]; then echo "BUILD${n}_EXISTS"; grep -oE '<(building|result|duration|timestamp)>[^<]*</[^>]+>' "$JDIR/builds/$n/build.xml" 2>&1 | head -6; stat -c '%y %n' "$JDIR/builds/$n/build.xml" 2>&1; if [ -f "$JDIR/builds/$n/log" ]; then echo "log_counts_$n:"; grep -inE 'passed|failed' "$JDIR/builds/$n/log" 2>&1 | tail -15; echo "log_FAIL_$n:"; grep -E 'FAIL' "$JDIR/builds/$n/log" 2>&1 | head -80; echo "log_FAIL_end_$n"; fi; else echo "BUILD${n}_ABSENT"; fi; done
else echo "ERROR_JENKINS_JOB_DIR_NOT_FOUND"; fi
for n in 39 40 41; do if [ -d /tmp/nf-e2e-$n ]; then echo "tmp_nf_e2e_$n EXISTS"; ls -la /tmp/nf-e2e-$n/ 2>&1 | head; grep -inE 'passed|failed' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -10; else echo "tmp_nf_e2e_$n ABSENT"; fi; done
echo "prior_39: FINAL FAILURE 253 passed / 6 failed"

echo "=== 6 CONSUMER DEMO69 ==="
ls -ld ~/nf-a2-consumer 2>&1
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-consumer branch --show-current 2>&1)"
echo "consumer_status:"; git -C ~/nf-a2-consumer status --short 2>&1 | head -40; echo "consumer_status_end"
p=~/nf-a2-consumer/builds/demo69/index.html
if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "NF_SHIP_EE_tokens:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; else echo "ERROR_MISSING $p"; fi
echo "prior_consumer: HEAD cbbafe1 sha=775eb5e1bf297de4882d8af4bf6cadcc9eb6daf38cb97ea80a244ca4609db6c3 size=6018401 token=NF_SHIP_EE:1207"

echo "=== 7 AWSBOX VIA HUB ROUTE ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -20
echo "awsbox_done prior sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token=NF_SHIP_EE:1207"

echo "=== 9 OTHER PRODUCTION MOVEMENT SINCE CUTOFF ==="
echo "--- inspect scripts noted 03:57 CST ---"; ls -lt --time-style=full-iso ~/a2gravfix* ~/a2load5* ~/a2skyfix* ~/*a2grav* ~/*a2load* ~/*a2sky* 2>&1 | head -60
for f in ~/a2gravfix* ~/a2load5* ~/a2skyfix*; do if [ -f "$f" ]; then echo "FILE $f:"; stat -c '%s %y %n' "$f" 2>&1; head -60 "$f" 2>&1; echo "file_end $f"; fi; done
echo "--- home files newer than cutoff maxdepth3 excl .git ---"; find ~ -maxdepth 3 -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "home_newer_done"
echo "--- tmp files newer than cutoff maxdepth2 excl caches ---"; find /tmp -maxdepth 2 -type f -newermt "$CUT" -not -path '*GPUCache*' -not -path '*/nf-fv-*/*' -not -path '*/nf-dbg*/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "tmp_newer_done"
echo "--- worktree files newer than cutoff ---"; find ~/nf-a2-* ~/nf-repo -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "wt_newer_done"
echo "--- processes fixture/packet/coordinator ---"; ps aux 2>&1 | grep -iE 'fixture|F-GAME|packet|investigat|coordinat|cdp_test3|harness' | grep -v grep | head -20; echo "ps_extra_done"

echo "=== 8 EE_NOW FINAL + LOAD END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2"
echo "load_end:"; cat /proc/loadavg; uptime
echo "=== DONE ==="
