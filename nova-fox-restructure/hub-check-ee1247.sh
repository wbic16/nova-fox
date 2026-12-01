#!/bin/bash
# Read-only verifier EE1247 - Nova Fox dev loop. No edits/commits/push/stamp/stage/Jenkins trigger/API.
# git fetch only. DO NOT access any credential file.
set +e
echo "=== 1 EE_NOW LOAD ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
cat /proc/loadavg; uptime

echo "=== 2 EXO STATE nf-repo ==="
cd ~/nf-repo 2>&1 || echo "NO_NF_REPO"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1
echo "local_HEAD=$(git rev-parse HEAD 2>&1)"; echo "local_branch=$(git branch --show-current 2>&1)"
echo "known_tip_86ba3f945722af3d53f0864b5f2d038c31d00c4e_check:"
git rev-parse 86ba3f945722af3d53f0864b5f2d038c31d00c4e 2>&1
[ "$(git rev-parse origin/exo 2>&1)" = "86ba3f945722af3d53f0864b5f2d038c31d00c4e" ] && echo "86ba_is_origin_exo_tip=YES" || echo "86ba_is_origin_exo_tip=NO"
git merge-base --is-ancestor 86ba3f945722af3d53f0864b5f2d038c31d00c4e origin/exo 2>&1; echo "ancestor_86ba_of_origin_exo_exit=$?"
git log --oneline -3 origin/exo 2>&1; git status --short 2>&1 | head -30
echo "--- branch tips known: move c380bf8 load 3df3b76 portal f156e2a grav 46869e4 monster c166396 carve 6cc00f3 skysso a95382b harness 1d76d1a dial 65f7dcb ---"
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-harness a2-dial; do
  printf "%s local=%s remote=%s log=" "$b" "$(git rev-parse --short refs/heads/$b 2>&1)" "$(git rev-parse --short refs/remotes/origin/$b 2>&1)"; git log --oneline -1 $b 2>&1
done
echo "all_local_branches:"; git branch 2>&1
echo "all_remote_branches:"; git branch -r 2>&1 | head -60
echo "worktree_list:"; git worktree list 2>&1
echo "ls_nf_a2_dirs:"; ls -ld ~/nf-a2-* 2>&1; ls -ldt ~/nf-* 2>&1 | head -30

echo "=== 3 CONSUMER WORKTREE ==="
cd ~/nf-a2-consumer 2>&1 || echo "NO_CONSUMER"
echo "consumer_HEAD=$(git rev-parse HEAD 2>&1)"; echo "consumer_branch=$(git branch --show-current 2>&1)"
echo "consumer_status:"; git status --short 2>&1 | head -60
for p in builds/demo69/index.html demo69/index.html; do if [ -f "$p" ]; then echo "FOUND $p"; sha256sum "$p"; stat -c '%s %y %n' "$p"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c | head; fi; done
echo "newest_demo69:"; find builds/demo69 -type f -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort -r | head -8
echo "newest_consumer:"; find . -type f -not -path './.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %p\n' 2>/dev/null | sort -r | head -8

echo "=== 4 JENKINS ON DISK (no API, no credentials) ==="
echo "JENKINS_API_SKIPPED=GAP_per_instructions"
JDIR=""
for d in /var/lib/jenkins/jobs/nova-fox-e2e; do [ -d "$d" ] && JDIR="$d"; done
if [ -z "$JDIR" ]; then JDIR=$(find /var/lib/jenkins -maxdepth 4 -type d -name 'nova-fox-e2e' 2>/dev/null | head -1); fi
echo "JDIR=$JDIR"
if [ -n "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  for n in 36 37 38; do if [ -d "$JDIR/builds/$n" ]; then echo "--- build $n EXISTS ---"; grep -o '<result>[^<]*</result>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<duration>[^<]*</duration>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<startTime>[^<]*</startTime>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<building>[^<]*</building>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; else echo "--- build $n ABSENT ---"; fi; done
fi
echo "--- /tmp/nf-e2e-36 ---"; ls -la /tmp/nf-e2e-36/ 2>&1 | head -20
if [ -f /tmp/nf-e2e-36/e2e.log ]; then echo "counts:"; grep -c 'FAIL' /tmp/nf-e2e-36/e2e.log; grep 'FAIL' /tmp/nf-e2e-36/e2e.log 2>&1 | head -40; grep -iE 'passed|total|summary' /tmp/nf-e2e-36/e2e.log 2>&1 | tail -20; tail -30 /tmp/nf-e2e-36/e2e.log 2>&1; fi
for n in 37 38; do if [ -d /tmp/nf-e2e-$n ]; then echo "tmp_nf_e2e_$n EXISTS"; ls -la /tmp/nf-e2e-$n/ 2>&1|head; else echo "tmp_nf_e2e_$n ABSENT"; fi; done
echo "runner_processes:"; ps aux 2>&1 | grep -iE 'e2e|playwright|cdp_test' | grep -v grep | head -20; echo "runner_grep_done"

echo "=== 5 INVESTIGATOR BASELINE SINCE 2026-11-28 01:07 CST = 07:07 UTC ==="
echo "files_matching_patterns_in_tmp_and_home_newer_than_cutoff:"
find /tmp ~ -maxdepth 4 -newermt '2026-11-28 07:07:00 UTC' \( -iname '*investigat*' -o -iname '*baseline*' -o -iname '*cluster*' -o -iname '*standalone*' -o -iname '*probe*' -o -iname '*verdict*' -o -iname '*nf-e2e-37*' -o -iname '*fixture*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS UTC %s %p\n' 2>/dev/null | sort | head -100
echo "same_patterns_any_time_tmp_home_maxdepth4:"
find /tmp ~ -maxdepth 4 \( -iname '*investigat*' -o -iname '*baseline*' -o -iname '*cluster*' -o -iname '*standalone*' -o -iname '*verdict*' -o -iname '*nf-e2e-37*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort -r | head -60
echo "newest_tmp_files_since_cutoff:"
find /tmp -maxdepth 2 -newermt '2026-11-28 07:07:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100
echo "newest_home_files_since_cutoff_excl_git:"
find ~ -maxdepth 3 -newermt '2026-11-28 07:07:00 UTC' -type f -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100
echo "grep_NEW_failure_comparison_phrases (bounded):"
grep -rn --include='*.txt' --include='*.log' --include='*.md' --include='*.out' -iE 'NEW failure|new failure names|baseline.*verdict|8 NEW|holdout' /tmp ~/nf-repo ~/nf-a2-consumer 2>/dev/null | grep -v '.git/' | head -80
echo "grep_cluster_terms_in_newer_files:"
for f in $(find /tmp -maxdepth 2 -newermt '2026-11-28 07:07:00 UTC' -type f 2>/dev/null | head -40); do grep -l -iE 'investigat|baseline|cluster|standalone|verdict' "$f" 2>/dev/null; done | head -20
echo "grep_F-GAME_run_evidence_tmp_home:"
grep -rn 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' 2>/dev/null | head -60

echo "=== 6 FIXTURES F-GAME-1..6 RUN EVIDENCE ==="
grep -rn 'F-GAME-[1-6]' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -40
grep -rn 'F-GAME-[1-6]' ~/nf-a2-consumer --exclude-dir=.git 2>/dev/null | head -40
find /tmp ~ -maxdepth 4 -iname '*F-GAME*' -o -maxdepth 4 -iname '*fixture*' 2>/dev/null | head -40
echo "fixtures_section_done (mentions in verifier scripts excluded by searching log/out/txt above)"

echo "=== 7 REBASE-NEEDED ==="
echo "nf-repo hits:"; grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -20; echo "nf_repo_grep_exit=$?"
echo "consumer hits:"; grep -rn 'REBASE-NEEDED' ~/nf-a2-consumer --exclude-dir=.git 2>/dev/null | head -20; echo "consumer_grep_exit=$?"

echo "=== 8 AWSBOX VIA HUB SSH ==="
timeout 20 ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(whoami) $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; sha256sum ~/fox-phext-launch/site/nova-fox-full.html; stat -c "%s %y %n" ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | sort | uniq -c' 2>&1 | head -40
echo "awsbox_exit=$?"
echo "=== DONE ==="; date -u; TZ='America/Chicago' date
