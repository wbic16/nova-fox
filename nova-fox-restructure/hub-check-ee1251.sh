#!/bin/bash
# Read-only verifier EE1251 - Nova Fox. No edits/commits/push/stamp/stage/Jenkins trigger/API. No credential files.
set +e
CUT='2026-11-28 07:37:42 UTC'
echo "=== 0 SNAPSHOT TIME LOAD ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 01:37:42 CST"

echo "=== 1 EXO / NF-REPO ==="
cd ~/nf-repo 2>&1 || echo "NO_NF_REPO"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1
git log --oneline -3 origin/exo 2>&1
echo "local_status:"; git status --short 2>&1 | head -60
echo "local_branch=$(git branch --show-current 2>&1)"

echo "=== 2 ALL BRANCH TIPS ==="
git for-each-ref --format='%(refname:short) %(objectname) %(objectname:short)' refs/heads/ 2>&1 | sort
echo "--- a2 tips detail ---"
for b in $(git for-each-ref --format='%(refname:short)' refs/heads/ 2>/dev/null | grep -E '^a2' | sort); do printf "%s " "$b"; git log --oneline -1 "$b" 2>&1; done
echo "--- explicit a2-polish/a2-narr/a2-harness tips vs EE1250 ---"
echo "EE1250_refs polish=2b0b2d8 narr=a54c94d harness=1d76d1a move=c380bf8 load=3df3b76 portal=f156e2a grav=46869e4 monster=c166396 carve=6cc00f3 skysso=a95382b dial=65f7dcb"
for b in a2-polish a2-narr a2-harness a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial; do echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"; git log --oneline -3 "$b" 2>&1; done
echo "all_remote_branches:"; git branch -r 2>&1 | head -80
echo "worktree_list:"; git worktree list 2>&1

echo "=== 3 COMMITS NEWER THAN CUTOFF ANY BRANCH ==="
git log --all --since='2026-11-28 07:37:42 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "log_since_done empty_above=zero"
echo "--- reflog nf-repo since cutoff ---"
git reflog --date=iso 2>&1 | head -40
echo "--- commits mentioning narr/polish (all, recent 30) ---"
git log --all --oneline -i --grep=narr 2>&1 | head -20; echo "narr_grep_done"
git log --all --oneline -i --grep=polish 2>&1 | head -20; echo "polish_grep_done"
git log --all --oneline -i --grep=A2-NARR 2>&1 | head -20; echo "a2narr_grep_done"

echo "=== 4 WORKTREES nf-a2-* ==="
ls -ld ~/nf-a2-* 2>&1
for d in ~/nf-a2-* ~/nf-repo; do if [ -e "$d/.git" ]; then echo "WT $d HEAD=$(git -C $d rev-parse HEAD 2>&1) branch=$(git -C $d branch --show-current 2>&1)"; git -C "$d" status --short 2>&1 | head -40; echo "WT_STATUS_END $d"; fi; done
echo "--- files modified newer than cutoff in worktrees (excl .git, top 120) ---"
find ~/nf-a2-* ~/nf-repo -newermt "$CUT" -type f -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "wt_newer_done"

echo "=== 5 REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -40; echo "rebase_grep_done empty_above=zero_searched_all_nf-a2_and_nf-repo"

echo "=== 6 JENKINS ON DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
[ -d "$JDIR" ] || JDIR=$(find /var/lib/jenkins -maxdepth 4 -type d -name 'nova-fox-e2e' 2>/dev/null | head -1)
echo "JDIR=$JDIR"
if [ -n "$JDIR" ] && [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  LATEST=$(ls "$JDIR/builds" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1); echo "latest_build_num=$LATEST"
  for n in 36 37 $LATEST; do if [ -d "$JDIR/builds/$n" ]; then echo "--- build $n EXISTS ---"; grep -o '<result>[^<]*</result>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; stat -c '%y %n' "$JDIR/builds/$n/build.xml" 2>&1; ls "$JDIR/builds/$n" 2>&1 | head; else echo "--- build $n ABSENT ---"; fi; done
  if [ -n "$LATEST" ] && [ -f "$JDIR/builds/$LATEST/log" ]; then echo "latest_log_tail_counts:"; grep -iE 'passed|failed|tests' "$JDIR/builds/$LATEST/log" 2>&1 | tail -20; fi
else echo "JENKINS_JOB_DIR_NOT_FOUND=GAP"; ls -ld /var/lib/jenkins /var/lib/jenkins/jobs 2>&1 | head; fi
for n in 36 37; do if [ -d /tmp/nf-e2e-$n ]; then echo "tmp_nf_e2e_$n EXISTS"; ls -la /tmp/nf-e2e-$n/ 2>&1|head -20; grep -iE 'passed|failed' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -20; else echo "tmp_nf_e2e_$n ABSENT"; fi; done

echo "=== 7 CONSUMER DEMO69 ==="
cd ~/nf-a2-consumer 2>&1 || echo "NO_CONSUMER"
echo "consumer_HEAD=$(git rev-parse HEAD 2>&1) branch=$(git branch --show-current 2>&1)"
git status --short 2>&1 | head -40
for p in builds/demo69/index.html; do if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; else echo "MISSING $p"; fi; done
echo "expected sha=d0139201d29320820b73ccc746a1054705be3464ecc499fbf66b90501a4d904e size=6018014 token=NF_SHIP_EE:1207"

echo "=== 8 F-GAME EVIDENCE ==="
grep -rn 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' --include='*.md' 2>/dev/null | head -60; echo "fgame_tmp_done empty=zero_in_tmp_logs"
grep -rn 'F-GAME' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -60; echo "fgame_repo_done"
grep -rln 'F-GAME-1\|F-GAME-2\|fixture' ~/ --include='*.log' --include='*.out' 2>/dev/null | grep -v '.git' | head -20; echo "fgame_home_logs_done"
find /tmp ~ -maxdepth 4 \( -iname '*F-GAME*' -o -iname '*fixture*run*' -o -iname '*fgame*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort -r | head -40; echo "fgame_files_done"

echo "=== 9 AWSBOX VIA HUB ==="
timeout 25 ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -30
echo "awsbox_exit=$? expected sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token=NF_SHIP_EE:1207 mtime=2026-11-27_20:44:41_CST"

echo "=== 10 GROK MAILBOX ==="
for g in /chat/grok ~/chat/grok /home/wbic16/chat/grok; do echo "try $g:"; ls -ld "$g" 2>&1 | head -2; ls -lt "$g/inbox" "$g/outbox" 2>&1 | head -60; done
echo "--- grok files newer than cutoff ---"
find /chat ~/chat -maxdepth 5 -path '*grok*' -newermt "$CUT" -type f -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "grok_newer_done empty=zero"
echo "--- headers of any newer grok files ---"
for f in $(find /chat ~/chat -maxdepth 5 -path '*grok*' -newermt "$CUT" -type f 2>/dev/null | head -20); do echo "FILE $f"; head -5 "$f" 2>/dev/null; grep -m3 -iE '^subject:|^re:|^from:' "$f" 2>/dev/null; done; echo "grok_headers_done"

echo "=== 11 NEW ACTIVITY FILES HOME > CUTOFF ==="
find ~ -maxdepth 3 -newermt "$CUT" -type f -not -path '*/.git/*' \( -iname 'a2*' -o -iname 'narr*' -o -iname 'polish*' -o -iname 'fix*' -o -iname 'inv36*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100; echo "activity_patterns_done"
echo "--- ALL newest files home maxdepth2 > cutoff ---"
find ~ -maxdepth 2 -newermt "$CUT" -type f -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "activity_all_done"
echo "--- newest files /tmp > cutoff matching patterns ---"
find /tmp -maxdepth 2 -newermt "$CUT" \( -iname '*a2*' -o -iname '*narr*' -o -iname '*polish*' -o -iname '*fix*' -o -iname '*inv36*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "tmp_activity_done"

echo "=== 12 HARNESS FIX CLUSTERS A-D ==="
echo "--- recent commits all branches (last 25) ---"
cd ~/nf-repo; git log --all --oneline -25 2>&1
echo "--- grep commit messages ---"
git log --all --oneline -i --grep='board-close\|Keeper\|glimpse\|console.*realm\|realm.*normal\|fight audio\|audio.*precondition\|syncToGuide\|guideAdvance' 2>&1 | head -40; echo "cluster_commit_grep_done"
echo "--- grep worktree diffs / status names for harness files ---"
for d in ~/nf-a2-*; do echo "WT $d"; git -C "$d" diff --stat 2>&1 | head -20; git -C "$d" diff 2>&1 | grep -iE 'board-close|Keeper|glimpse|realm|fight audio|syncToGuide|guideAdvance' | head -20; done; echo "cluster_diff_done"
echo "--- grep source in a2-harness + a2-polish worktrees ---"
grep -rn -iE 'syncToGuide|guideAdvance' ~/nf-a2-harness ~/nf-a2-polish ~/nf-a2-dial --exclude-dir=.git 2>/dev/null | head -60; echo "syncguide_grep_done"
grep -rn -iE 'A2-NARR|A2-POLISH' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -60; echo "a2narr_polish_source_grep_done"

echo "=== 12B MAILBOXES PENELOPE + GROK NEWER THAN CUTOFF (headers only) ==="
for inbox in /chat/penelope/inbox /chat/grok/inbox ~/chat/penelope/inbox ~/chat/grok/inbox; do echo "INBOX $inbox:"; ls -ld "$inbox" 2>&1 | head -2; if [ -d "$inbox" ]; then find "$inbox" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_list_done_for $inbox empty_above=zero"; for f in $(find "$inbox" -maxdepth 1 -type f -newermt "$CUT" 2>/dev/null | sort | head -30); do echo "FILE $f size=$(stat -c %s "$f" 2>&1) mtime=$(stat -c %y "$f" 2>&1)"; grep -m5 -iE '^(from|re|subject):' "$f" 2>/dev/null; echo "headers_end $f"; done; fi; done
echo "mailbox_newer_done"

echo "=== 12C A2-HARNESS UNCOMMITTED DIFF COMMITTED? ==="
echo "EE1250: a2-harness tip was 1d76d1a with uncommitted cdp_test3.mjs +116/-1"
echo "a2-harness log -3:"; git -C ~/nf-repo log --oneline -3 a2-harness 2>&1 || git log --oneline -3 a2-harness 2>&1
echo "nf-a2-harness status:"; git -C ~/nf-a2-harness status --short 2>&1 | head -60; echo "harness_status_end"
echo "nf-a2-harness diff --stat:"; git -C ~/nf-a2-harness diff --stat 2>&1 | head -40; echo "harness_diff_stat_end"
echo "nf-a2-harness HEAD=$(git -C ~/nf-a2-harness rev-parse HEAD 2>&1)"
echo "cdp_test3 log:"; git -C ~/nf-a2-harness log --oneline -3 -- '*cdp_test3*' 2>&1 | head -20

echo "=== 13 LOAD FINAL ==="; cat /proc/loadavg
echo "=== DONE ==="; date -u; TZ='America/Chicago' date
