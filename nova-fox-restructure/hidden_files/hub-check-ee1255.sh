#!/bin/bash
# Read-only verifier EE1255 - Nova Fox. No edits/commits/push/stamp/stage/Jenkins API/trigger. No credential files.
set +e
CUT='2026-11-28 08:05:19 UTC'
echo "=== 0 SNAPSHOT TIME LOAD START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 02:05:19 CST"

echo "=== 1 EXO / NF-REPO ==="
cd ~/nf-repo 2>&1 || echo "NO_NF_REPO"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1
echo "ls_remote_all_heads_count:"; git ls-remote origin 2>&1 | head -80
echo "HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_local=$(git rev-parse origin/exo 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "local_status_short:"; git status --short 2>&1 | head -60; echo "status_end"
git log --oneline -3 origin/exo 2>&1

echo "=== 2 BRANCH TIPS ==="
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-harness a2-dial a2-polish a2-narr; do echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"; git log --oneline -1 "$b" 2>&1; done
echo "EE1254_priors exo=86ba3f945722af3d53f0864b5f2d038c31d00c4e nf_repo_HEAD=cbbafe1 polish=2b0b2d8 narr=a54c94d harness=110c54a move=c380bf8 load=3df3b76 portal=f156e2a grav=46869e4 monster=c166396 carve=6cc00f3 skysso=a95382b dial=65f7dcb"
echo "--- commits since cutoff on any a2-* branch ---"
git log --all --branches='a2-*' --since='2026-11-28 08:05:19 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "a2_since_done empty_above=zero"
echo "--- commits since cutoff any branch ---"
git log --all --since='2026-11-28 08:05:19 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_done empty_above=zero"
echo "worktree_list:"; git worktree list 2>&1

echo "=== 3 REBASE-NEEDED ==="
echo "grep in nf-repo and nf-a2-* worktrees:"
grep -rn 'REBASE-NEEDED' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null; echo "REBASE_GREP_EXIT=$? (1=no hits)"
grep -rc 'REBASE-NEEDED' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | grep -v ':0$' | head -20; echo "rebase_count_lines_done empty_above=zero_hits"

echo "=== 4 HARNESS WORKTREE ==="
echo "harness_dir:"; ls -ld ~/nf-a2-harness 2>&1
echo "harness_HEAD=$(git -C ~/nf-a2-harness rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-harness branch --show-current 2>&1)"
echo "expected_prior_tip=110c54a"
git -C ~/nf-a2-harness log --oneline -3 2>&1
echo "harness_status:"; git -C ~/nf-a2-harness status --short 2>&1 | head -60; echo "harness_status_end"
echo "harness_diff_stat_all:"; git -C ~/nf-a2-harness diff --stat 2>&1 | head -40
echo "harness_diff_stat_cdp_test3:"; git -C ~/nf-a2-harness diff --stat -- builds/demo69/cdp_test3.mjs 2>&1 | head -20
echo "harness_diff_name_status_cdp:"; git -C ~/nf-a2-harness diff --name-status -- builds/demo69/cdp_test3.mjs 2>&1
echo "commits_since_110c54a_on_harness:"; git -C ~/nf-repo log --oneline 110c54a..a2-harness 2>&1 | head -20; echo "harness_commits_done empty=none_since_tip"

echo "=== 5 GROK / PENELOPE MAIL ==="
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do echo "DIR $d:"; ls -ld "$d" 2>&1; if [ -d "$d" ]; then echo "newest_10:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -12; echo "files_newer_than_cutoff:"; find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done_for $d empty_above=zero"; fi; done
echo "--- also ~/chat variants ---"
for d in ~/chat/penelope/inbox ~/chat/grok/inbox ~/chat/grok/outbox; do echo "DIR $d:"; ls -ld "$d" 2>&1 | head -2; done
echo "--- headers newer grok/penelope files ---"
for f in $(find /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox -maxdepth 1 -type f -newermt "$CUT" 2>/dev/null | sort | head -30); do echo "FILE $f"; grep -m5 -iE '^(from|re|subject):' "$f" 2>/dev/null; done; echo "mail_headers_done"

echo "=== 6 JENKINS ON DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
[ -d "$JDIR" ] || JDIR=$(find /var/lib/jenkins -maxdepth 4 -type d -name 'nova-fox-e2e' 2>/dev/null | head -1)
echo "JDIR=$JDIR"
if [ -n "$JDIR" ] && [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  LATEST=$(ls "$JDIR/builds" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1); echo "latest_build_num=$LATEST"
  for n in 37 38 $LATEST; do if [ -d "$JDIR/builds/$n" ]; then echo "--- build $n EXISTS ---"; grep -o '<result>[^<]*</result>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<number>[^<]*</number>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<duration>[^<]*</duration>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; stat -c '%y %n' "$JDIR/builds/$n/build.xml" 2>&1; ls -la "$JDIR/builds/$n/" 2>&1 | head -20; if [ -f "$JDIR/builds/$n/log" ]; then echo "jenkins_log_tail_$n:"; tail -60 "$JDIR/builds/$n/log" 2>&1; echo "log_counts_$n:"; grep -iE 'passed|failed|tests run|FAILURE|SUCCESS' "$JDIR/builds/$n/log" 2>&1 | tail -25; fi; else echo "--- build $n ABSENT ---"; fi; done
  echo "build38_explicit:"; if [ -d "$JDIR/builds/38" ]; then echo "BUILD38_EXISTS"; else echo "BUILD38_ABSENT"; fi
else echo "JENKINS_JOB_DIR_NOT_FOUND=GAP"; ls -ld /var/lib/jenkins /var/lib/jenkins/jobs 2>&1 | head; fi
if [ -d /tmp/nf-e2e-37 ]; then echo "tmp_nf_e2e_37 EXISTS"; ls -la /tmp/nf-e2e-37/ 2>&1|head -20; echo "e2e37_stat:"; stat -c '%s %y %n' /tmp/nf-e2e-37/e2e.log 2>&1; echo "e2e37_wc:"; wc -l -c /tmp/nf-e2e-37/e2e.log 2>&1; echo "e2e37_ok_count:"; grep -c ' ok' /tmp/nf-e2e-37/e2e.log 2>&1; echo "e2e37_FAIL_lines_verbatim:"; grep -n 'FAIL' /tmp/nf-e2e-37/e2e.log 2>&1; echo "e2e37_summary_lines:"; grep -inE 'passed|failed|summary|total|[0-9]+ ok|[0-9]+ passed' /tmp/nf-e2e-37/e2e.log 2>&1 | tail -30; echo "e2e37_full_cat:"; cat /tmp/nf-e2e-37/e2e.log 2>&1; echo "e2e37_cat_end"; else echo "tmp_nf_e2e_37 ABSENT"; fi
if [ -d /tmp/nf-e2e-38 ]; then echo "tmp_nf_e2e_38 EXISTS"; ls -la /tmp/nf-e2e-38/ 2>&1|head -20; stat -c '%s %y %n' /tmp/nf-e2e-38/e2e.log 2>&1; grep -n 'FAIL' /tmp/nf-e2e-38/e2e.log 2>&1; grep -inE 'passed|failed|summary' /tmp/nf-e2e-38/e2e.log 2>&1 | tail -20; cat /tmp/nf-e2e-38/e2e.log 2>&1 | tail -40; else echo "tmp_nf_e2e_38 ABSENT"; fi
if [ -d /tmp/nf-e2e-36 ]; then echo "tmp_nf_e2e_36 EXISTS"; grep -iE 'passed|failed' /tmp/nf-e2e-36/e2e.log 2>&1 | tail -5; else echo "tmp_nf_e2e_36 ABSENT"; fi

echo "=== 7 CONSUMER TREE ==="
ls -ld ~/nf-a2-consumer 2>&1
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-consumer branch --show-current 2>&1)"
echo "consumer_status:"; git -C ~/nf-a2-consumer status --short 2>&1 | head -40; echo "consumer_status_end"; echo "consumer_log_oneline_3:"; git -C ~/nf-a2-consumer log --oneline -3 2>&1; echo "consumer_commits_since_cutoff:"; git -C ~/nf-a2-consumer log --all --since="2026-11-28 08:05:19 UTC" --format="%H %ci %d %s" 2>&1 | head -20; echo "consumer_since_done empty=zero"
p=~/nf-a2-consumer/builds/demo69/index.html
if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "NF_SHIP_EE_tokens:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; else echo "MISSING $p"; fi
echo "expected_prior sha=775eb5e1bf297de4882d8af4bf6cadcc9eb6daf38cb97ea80a244ca4609db6c3 size=6018401 mtime=2026-11-28_01:50:46_CST token=NF_SHIP_EE:1207_only"

echo "=== 8 F-GAME 1..6 RUN EVIDENCE ==="
echo "--- /tmp logs ---"
grep -rn 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' --include='*.md' 2>/dev/null | head -60; echo "fgame_tmp_done empty=zero_in_tmp_logs"
echo "--- repos (all hits, classify) ---"
grep -rn 'F-GAME' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -80; echo "fgame_repo_done"
echo "--- test3.mjs hits specifically (comment vs code) ---"
grep -rn 'F-GAME' ~/nf-a2-*/builds/demo69/test3.mjs ~/nf-repo/builds/demo69/test3.mjs 2>/dev/null | head -40; echo "fgame_test3_done"
echo "--- files newer than cutoff named fixture/fgame ---"
find /tmp ~/nf-repo ~/nf-a2-* -newermt "$CUT" \( -iname '*F-GAME*' -o -iname '*fixture*' -o -iname '*fgame*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -40; echo "fgame_new_files_done empty=zero"
echo "--- any F-GAME run log evidence since cutoff in /tmp ---"
find /tmp -maxdepth 3 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "tmp_newer_all_done"

echo "=== 9 AWSBOX VIA HUB ROUTE ==="
timeout 25 ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -30
echo "awsbox_ssh_exit=$?"
echo "expected_prior sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token=NF_SHIP_EE:1207 mtime=2026-11-27_20:44:41_CST"

echo "=== 10 WORKTREES / NEW FILES SINCE CUTOFF ==="
echo "all_worktrees:"; git -C ~/nf-repo worktree list 2>&1
echo "ls_nf_a2:"; ls -ldt ~/nf-a2-* 2>&1
echo "--- files modified newer than cutoff in worktrees (excl .git) ---"
find ~/nf-a2-* ~/nf-repo -newermt "$CUT" -type f -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "wt_newer_done empty=zero"
echo "--- /tmp patterns inv36/a2fix2/a2narr and a2/narr/fix ---"
find /tmp -maxdepth 3 \( -iname '*inv36*' -o -iname '*a2fix2*' -o -iname '*a2narr*' -o -iname '*a2*' -o -iname '*narr*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | tail -60; echo "tmp_patterns_done"
ls -ld /tmp/inv36* /tmp/a2fix2* /tmp/a2narr* 2>&1 | head -20
echo "--- home maxdepth3 newer pattern files ---"
find ~ -maxdepth 3 -newermt "$CUT" -type f -not -path '*/.git/*' \( -iname 'a2*' -o -iname 'narr*' -o -iname '*inv36*' -o -iname '*a2fix2*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80; echo "home_newer_done empty=zero"

echo "=== 11 EE_NOW FINAL + LOAD END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2"
echo "load_end:"; cat /proc/loadavg
echo "=== DONE ==="
