#!/bin/bash
# Read-only verifier EE1268 - Nova Fox. No edits/commits/push/stamp/stage/Jenkins API/trigger. No credential files. No restarts.
set +e
CUT='2026-11-28 09:50:42 UTC'
CUT_UNIX=1795859442
echo "=== 0 SNAPSHOT TIME LOAD START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "load_start:"; cat /proc/loadavg; uptime
echo "cutoff_utc=$CUT cutoff_cst=2026-11-28 03:50:42 CST cutoff_unix=$CUT_UNIX prior_snapshot=EE1267_snapshot_end_2026-11-28_03:50:42_CST"

echo "=== 1 EXO / NF-REPO ==="
cd ~/nf-repo 2>&1 || echo "ERROR_NO_NF_REPO"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1; echo "ls_remote_exit=$?"
echo "HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo_local=$(git rev-parse origin/exo 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
echo "local_status_short:"; git status --short 2>&1 | head -60; echo "status_end"
echo "prior exo_remote=86ba3f945722af3d53f0864b5f2d038c31d00c4e nf_repo_HEAD=cbbafe1da39f69b574e3899eebe30db800db13a3"
git log --oneline -3 origin/exo 2>&1
git log --oneline -3 HEAD 2>&1
echo "--- c1c1749 presence ---"
git cat-file -t c1c1749 2>&1; echo "catfile_exit=$?"
git log --all --oneline --grep='c1c1749' 2>&1 | head; echo "grep_c1c1749_done"
git branch -a --contains c1c1749 2>&1 | head -20; echo "contains_c1c1749_done empty=no_branch_contains_or_unknown"
git log --all --oneline 2>&1 | grep -i c1c1749 | head; echo "log_grep_c1c1749_done"
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness exo; do echo "contains_check $b:"; git merge-base --is-ancestor c1c1749 $b 2>&1; echo "ancestor_exit_$b=$? (0=yes_contains,1=no,128=unknown_commit)"; done

echo "=== 2 A2 BRANCH TIPS ==="
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do echo "BRANCH $b tip=$(git rev-parse $b 2>&1) short=$(git rev-parse --short $b 2>&1)"; git log --oneline -1 "$b" 2>&1; git log -1 --format='commit_time %ci %H' "$b" 2>&1; done
echo "priors: a2-move=c380bf8 a2-load=3df3b76 a2-portal=f156e2a a2-grav=46869e4 a2-monster=c166396 a2-carve=6cc00f3 a2-skysso=a95382b a2-dial=65f7dcb a2-polish=2b0b2d8 a2-narr=a54c94d a2-harness=c1c1749"
echo "a2_harness_prior_check: compare tip above to c1c1749 (batch4 committed 03:18:08 CST, prior to cutoff)"
echo "--- commits since cutoff on any branch ---"
git log --all --since='2026-11-28 09:50:42 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_since_done empty_above=zero"
echo "--- commits since cutoff per a2 branch (range from prior tip) ---"
for pair in "a2-move c380bf8" "a2-load 3df3b76" "a2-portal f156e2a" "a2-grav 46869e4" "a2-monster c166396" "a2-carve 6cc00f3" "a2-skysso a95382b" "a2-dial 65f7dcb" "a2-polish 2b0b2d8" "a2-narr a54c94d" "a2-harness c1c1749"; do set -- $pair; echo "RANGE $1 since $2:"; git log --oneline $2..$1 2>&1 | head -20; echo "range_done_$1 empty=unchanged"; done
echo "worktree_list:"; git worktree list 2>&1; echo "worktree_count:"; git worktree list 2>&1 | wc -l

echo "=== 3 REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -40; echo "REBASE_GREP_EXIT=${PIPESTATUS[0]} grep_done (no_lines_above=zero_hits_in_worktrees)"
grep -rn 'REBASE-NEEDED' ~/ --max-depth=2 --include='*.md' 2>/dev/null | head -20; echo "rebase_home_md_done"

echo "=== 4 HARNESS WORKTREE ==="
echo "harness_HEAD_full=$(git -C ~/nf-a2-harness rev-parse HEAD 2>&1)"
echo "harness_status:"; git -C ~/nf-a2-harness status --short 2>&1; echo "harness_status_end"
echo "harness_diff_stat:"; git -C ~/nf-a2-harness diff --stat 2>&1; echo "harness_diff_stat_end"
echo "harness_diff_stat_cdp:"; git -C ~/nf-a2-harness diff --stat -- builds/demo69/cdp_test3.mjs 2>&1; echo "harness_diff_cdp_end"
echo "harness_log_since_cutoff:"; git -C ~/nf-a2-harness log --oneline --since='2026-11-28 09:50:42 UTC' HEAD 2>&1 | head; echo "harness_log_done empty=zero_new_commits"
echo "cdp_test3_stat:"; stat -c '%s %y %n' ~/nf-a2-harness/builds/demo69/cdp_test3.mjs 2>&1
echo "prior_harness: HEAD c1c1749 (batch4), prior EE1267 tip c1c1749"

echo "=== 5 ALL WORKTREE STATUS ==="
for d in ~/nf-repo ~/nf-a2-*; do if [ -d "$d/.git" ] || [ -f "$d/.git" ]; then echo "--- WT $d HEAD=$(git -C $d rev-parse --short HEAD 2>&1) branch=$(git -C $d branch --show-current 2>&1)"; git -C "$d" status --short 2>&1 | head -40; echo "wt_status_end $d"; fi; done

echo "=== 6 JENKINS ON DISK ONLY ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
echo "JDIR=$JDIR"
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "prior_nextBuildNumber=40"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  for n in 39 40 41 42; do if [ -d "$JDIR/builds/$n" ]; then echo "--- build $n EXISTS ---"; echo "building_flag:"; grep -o '<building>[^<]*</building>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<result>[^<]*</result>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<duration>[^<]*</duration>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<timestamp>[^<]*</timestamp>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; stat -c '%y %n' "$JDIR/builds/$n/build.xml" 2>&1; if [ -f "$JDIR/builds/$n/log" ]; then echo "log_tail_$n:"; tail -40 "$JDIR/builds/$n/log" 2>&1; echo "log_counts_$n:"; grep -iE 'passed|failed' "$JDIR/builds/$n/log" 2>&1 | tail -15; echo "log_FAIL_names_$n:"; grep -E 'FAIL' "$JDIR/builds/$n/log" 2>&1 | head -80; echo "log_FAIL_names_end_$n"; fi; else echo "--- build $n ABSENT ---"; fi; done
  echo "build39_explicit:"; if [ -d "$JDIR/builds/39" ]; then echo "BUILD39_EXISTS"; else echo "BUILD39_ABSENT"; fi
  echo "build40_explicit:"; if [ -d "$JDIR/builds/40" ]; then echo "BUILD40_EXISTS"; else echo "BUILD40_ABSENT"; fi
echo "build41_explicit:"; if [ -d "$JDIR/builds/41" ]; then echo "BUILD41_EXISTS"; else echo "BUILD41_ABSENT"; fi
else echo "ERROR_JENKINS_JOB_DIR_NOT_FOUND"; ls -ld /var/lib/jenkins/jobs/nova-fox-e2e 2>&1; fi
for n in 39 40 41; do if [ -d /tmp/nf-e2e-$n ]; then echo "tmp_nf_e2e_$n EXISTS"; ls -la /tmp/nf-e2e-$n/ 2>&1|head; grep -inE 'passed|failed' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -10; else echo "tmp_nf_e2e_$n ABSENT"; fi; done
echo "prior_38: FAILURE 240 passed / 19 failed"
echo "prior_39_at_EE1267: FINAL FAILURE 253 passed / 6 failed, nextBuildNumber 40, build40 ABSENT, /tmp/nf-e2e-40 ABSENT"
echo "prior_39_fail_names: G again refused; refused shift announces nothing; touch second flip refused; console veer probe; console slope probe runs; console slope probe height gate"
echo "--- live cdp_test3 / harness processes ---"
ps aux 2>&1 | grep -iE 'cdp_test3|harness|chrome.*demo69|chromium' | grep -v grep | head -40; echo "ps_cdp_done empty_above=no_live_matching"
ps aux 2>&1 | head -5; echo "ps_head_done"


echo "=== 6B JENKINS 39 FINAL DETAIL ==="
JDIR2=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -f "$JDIR2/builds/39/build.xml" ]; then echo "build39_buildxml_full_grep:"; grep -oE '<(building|result|duration|timestamp)>[^<]*</[^>]+>' "$JDIR2/builds/39/build.xml" 2>&1; stat -c '%s %y %n' "$JDIR2/builds/39/build.xml" 2>&1; fi
if [ -f "$JDIR2/builds/39/log" ]; then echo "build39_log_tail_120:"; tail -120 "$JDIR2/builds/39/log" 2>&1; echo "build39_log_all_passed_failed:"; grep -inE 'passed|failed|FAILURE|SUCCESS' "$JDIR2/builds/39/log" 2>&1 | tail -60; echo "build39_log_ALL_FAIL_verbatim:"; grep -E 'FAIL' "$JDIR2/builds/39/log" 2>&1; echo "build39_FAIL_end"; fi
if [ -f /tmp/nf-e2e-39/e2e.log ]; then echo "tmp39_e2e_log_stat:"; stat -c '%s %y %n' /tmp/nf-e2e-39/e2e.log 2>&1; echo "tmp39_e2e_tail_120:"; tail -120 /tmp/nf-e2e-39/e2e.log 2>&1; echo "tmp39_e2e_passed_failed:"; grep -inE 'passed|failed' /tmp/nf-e2e-39/e2e.log 2>&1 | tail -60; echo "tmp39_e2e_ALL_FAIL_verbatim:"; grep -E 'FAIL' /tmp/nf-e2e-39/e2e.log 2>&1; echo "tmp39_FAIL_end"; else echo "tmp39_e2e_log_ABSENT"; fi

echo "=== 7 CONSUMER DEMO69 POST-REBUILD ==="
ls -ld ~/nf-a2-consumer 2>&1
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1) branch=$(git -C ~/nf-a2-consumer branch --show-current 2>&1)"
echo "consumer_status:"; git -C ~/nf-a2-consumer status --short 2>&1 | head -40; echo "consumer_status_end"
p=~/nf-a2-consumer/builds/demo69/index.html
if [ -f "$p" ]; then sha256sum "$p"; stat -c '%s %y %n' "$p"; echo "NF_SHIP_EE_tokens:"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c; echo "NF_SHIP_EE_count:"; grep -o 'NF_SHIP_EE' "$p" 2>&1 | wc -l; else echo "ERROR_MISSING $p"; fi
echo "prior_consumer_demo69: sha=775eb5e1bf297de4882d8af4bf6cadcc9eb6daf38cb97ea80a244ca4609db6c3 size=6018401 token=NF_SHIP_EE:1207 inherited (EE1267)"

echo "=== 8 F-GAME RUN EVIDENCE ==="
echo "--- grep F-GAME in /tmp logs/out/txt ---"
grep -rn 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' 2>/dev/null | head -60; echo "fgame_tmp_done"
echo "--- grep F-GAME in repos ---"
grep -rn 'F-GAME' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -60; echo "fgame_repo_done"
echo "prior_FV_at_EE1267_part2_03:52:01_CST: fixture leg STILL RUNNING on F4 (fv-run.sh F4 + fv-run.mjs F4, fv-run.mjs edited 03:44:16 and 03:50:48 CST to 34489 B, fv-recon10.sh, fv-f4dbg.mjs), NO persisted per-fixture PASS/FAIL verdicts on disk (stdout-only)"
echo "focus_this_tick: has the fixture leg COMPLETED? persisted verdicts / live fv processes / fv-run.mjs edits since cutoff"
 echo "--- fixture files newer than cutoff in home and tmp ---"; find ~ /tmp -type f -newermt "$CUT" \( -iname "*F-GAME*" -o -iname "*fixture*" -o -iname "*f-game*" \) -printf "%TY-%Tm-%Td %TH:%TM:%TS %s %p\n" 2>/dev/null | sort; echo "fixture_files_newer_done empty_above=zero"
 echo "--- grep F-GAME in files newer than cutoff (home+tmp, excl .git) ---"; find ~ /tmp -type f -newermt "$CUT" -not -path "*/.git/*" 2>/dev/null | head -500 | xargs grep -l "F-GAME" 2>/dev/null | head -40; echo "fgame_newer_grep_done empty_above=zero"
 echo "--- fixture runner scripts/results in home ---"; ls -lt --time-style=full-iso ~/*fixture* ~/*F-GAME* ~/nf-*fixture* 2>&1 | head -40; find ~ -maxdepth 3 -type f \( -iname "*fixture*" \) -printf "%TY-%Tm-%Td %TH:%TM:%TS %s %p\n" 2>/dev/null | sort | tail -40; echo "fixture_home_list_done"


echo "=== 8B FIXTURE LEG COMPLETION FOCUS ==="
echo "--- fv files in home (all) ---"; ls -lt --time-style=full-iso ~/fv-* 2>&1 | head -40
echo "--- fv-run.mjs / fv-run.sh stat ---"; stat -c '%s %y %n' ~/fv-run.mjs ~/fv-run.sh ~/fv-f4dbg.mjs ~/fv-f5dbg.mjs ~/fv-f5dbg2.mjs ~/fv-recon10.sh ~/fv-http.log 2>&1
echo "fv_run_mjs_newer_than_cutoff:"; find ~/fv-run.mjs -newermt "$CUT" 2>/dev/null; echo "fv_mjs_newer_done empty=not_edited_since_cutoff"
echo "--- live fv processes ---"; ps aux 2>&1 | grep -E 'fv-run|fv-f4|fv-f5|nf-fv-' | grep -v grep | head -30; echo "ps_fv_done empty_above=no_live_fv"
echo "--- fv chrome user-data dirs in /tmp ---"; ls -ldt --time-style=full-iso /tmp/nf-fv-* /tmp/nf-dbg* 2>&1 | head -30
echo "--- persisted verdict search: files newer than cutoff containing verdict markers (home maxdepth3 + /tmp maxdepth2, excl caches/.git) ---"
find ~ -maxdepth 3 -type f -newermt "$CUT" -not -path '*/.git/*' 2>/dev/null | head -1000 | xargs grep -l -E 'F-GAME|PASS ::|FAIL ::|RESULT' 2>/dev/null | head -40; echo "verdict_home_newer_done empty_above=zero"
find /tmp -maxdepth 2 -type f -newermt "$CUT" -not -path '*GPUCache*' -not -path '*/nf-fv-*/*' -not -path '*/nf-dbg*/*' 2>/dev/null | head -1000 | xargs grep -l -E 'F-GAME|PASS ::|FAIL ::|RESULT' 2>/dev/null | head -40; echo "verdict_tmp_newer_done empty_above=zero"
echo "--- grep verdict markers in fv-* files (any age) ---"; grep -rn -E 'F-GAME|PASS ::|FAIL ::|RESULT|PASS:|FAIL:' ~/fv-*.log ~/fv-*.txt ~/fv-*.out ~/fv-*.mjs ~/fv-*.sh 2>/dev/null | head -100; echo "fv_verdict_grep_done"
echo "--- grep PASS/FAIL lines in fv-http.log ---"; grep -n -iE 'pass|fail' ~/fv-http.log 2>&1 | head -40; echo "fv_http_grep_done"
echo "--- any fv/verdict files newer than cutoff anywhere plausible (home+tmp names) ---"; find ~ /tmp -maxdepth 3 -type f -newermt "$CUT" \( -iname '*fv*' -o -iname '*verdict*' -o -iname '*fixture*' \) -not -path '*/.git/*' -not -path '*/nf-fv-*/*' -not -path '*/nf-dbg*/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "fv_newer_names_done empty_above=zero"
echo "--- fv-run.mjs verdict/output lines (how verdicts are emitted) ---"; grep -n -E 'console\.log|PASS|FAIL|process\.exit' ~/fv-run.mjs 2>&1 | head -60; echo "fv_mjs_emit_done"

echo "=== 9 GROK MAIL + PACKET 4 ==="
echo "prior_grok_newest: 2026-11-28 01:33 CST"
echo "coordinator_claim_to_verify: Packet 4 to Grok dispatched"
echo "--- grep Packet 4 / packet4 in chat dirs newer ---"; grep -rln "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -20; echo "packet4_grep_done"
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do echo "DIR $d:"; ls -ld "$d" 2>&1; if [ -d "$d" ]; then echo "newest_5:"; ls -lt --time-style=full-iso "$d" 2>&1 | head -7; echo "files_newer_than_cutoff:"; find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_done_for_$d empty_above=zero"; else echo "ERROR_DIR_MISSING $d"; fi; done

echo "=== 10 AWSBOX VIA HUB ROUTE ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); echo staging:; sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo webroot_try:; ls -l /var/www/html/index.html /srv/www/index.html ~/site/index.html 2>&1 | head; for f in /var/www/html/index.html; do if [ -f "$f" ]; then sha256sum "$f"; stat -c "%s %y %n" "$f"; grep -o "NF_SHIP_EE:[0-9]*" "$f" | sort | uniq -c; fi; done' 2>&1 | head -40
echo "awsbox_ssh_done"
echo "prior_awsbox sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token=NF_SHIP_EE:1207"

echo "=== 11 A2B4 / CONSUMER-RESUME NEWER THAN CUTOFF ==="
echo "--- home files newer than cutoff (maxdepth 3, excl .git) ---"
find ~ -maxdepth 3 -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "home_newer_done empty_above=zero"
echo "--- a2b4 / consumer-resume files newer (home + /tmp) ---"
find ~ /tmp -type f -newermt "$CUT" \( -iname 'a2b4-*' -o -iname '*consumer-resume*' -o -iname '*consumer*resume*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "a2b4_resume_newer_done empty_above=zero"
echo "--- a2b4 files in home (any) ---"
find ~ -maxdepth 2 -type f -iname 'a2b4-*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "a2b4_home_done"
echo "--- /tmp files newer than cutoff (top, excl chrome caches) ---"
find /tmp -maxdepth 2 -type f -newermt "$CUT" -not -path '*a2b4diag*' -not -path '*GPUCache*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "tmp_newer_done empty_above=zero"
echo "--- worktree files newer than cutoff ---"
find ~/nf-a2-* ~/nf-repo -type f -newermt "$CUT" -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "wt_newer_done empty_above=zero"

echo "=== 12 EE_NOW FINAL + LOAD END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_utc_end=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2"
echo "load_end:"; cat /proc/loadavg

echo "=== 13 GROK RETURN NF-PROBE + EXTRA ACTIVITY ==="
echo "--- grep nf-probe / veer / slope in newer files home+tmp ---"
find ~ /tmp -type f -newermt "$CUT" -not -path "*/.git/*" 2>/dev/null | head -500 | xargs grep -l -iE "nf-probe|Packet 4|F-GAME" 2>/dev/null | head -40; echo "probe_newer_grep_done empty=zero"
echo "--- all branches log since cutoff detailed ---"
git -C ~/nf-repo log --all --since='2026-11-28 09:50:42 UTC' --format='%H %ci %d %s' 2>&1 | head -100; echo "all_log_since_done"
echo "--- processes investigator/coordinator ---"
ps aux 2>&1 | grep -iE 'fixture|F-GAME|packet|investigat|coordinat' | grep -v grep | head -20; echo "ps_extra_done"
echo "=== DONE ==="
