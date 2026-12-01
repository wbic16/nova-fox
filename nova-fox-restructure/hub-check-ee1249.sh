#!/bin/bash
# Read-only verifier EE1249 - Nova Fox. No edits/commits/push/stamp/stage/Jenkins trigger/API. No credential files.
set +e
echo "=== 0 SNAPSHOT TIME LOAD ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"; echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami)"
echo "loadavg:"; cat /proc/loadavg; uptime

echo "=== 1 EXO STATE nf-repo ==="
cd ~/nf-repo 2>&1 || echo "NO_NF_REPO"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "HEAD=$(git rev-parse HEAD 2>&1)"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1
echo "known_86ba3f945722af3d53f0864b5f2d038c31d00c4e:"
[ "$(git rev-parse origin/exo 2>&1)" = "86ba3f945722af3d53f0864b5f2d038c31d00c4e" ] && echo "86ba_is_origin_exo_tip=YES_UNCHANGED" || echo "86ba_is_origin_exo_tip=NO_ADVANCED_OR_DIFF"
git log --oneline -3 origin/exo 2>&1
echo "local_status_names_only:"; git status --short 2>&1 | head -60
echo "local_branch=$(git branch --show-current 2>&1)"

echo "=== 2 BRANCH TIPS ==="
echo "expected: move c380bf8 load 3df3b76 portal f156e2a grav 46869e4 monster c166396 carve 6cc00f3 skysso a95382b harness 1d76d1a dial 65f7dcb"
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-harness a2-dial; do
  printf "%s local=%s remote=%s log=" "$b" "$(git rev-parse --short refs/heads/$b 2>&1)" "$(git rev-parse --short refs/remotes/origin/$b 2>&1)"; git log --oneline -1 $b 2>&1
done
echo "all_local_branches:"; git branch 2>&1
echo "all_remote_branches:"; git branch -r 2>&1 | head -80
echo "worktree_list:"; git worktree list 2>&1
echo "ls_nf_a2_dirs:"; ls -ld ~/nf-a2-* 2>&1; ls -ldt ~/nf-* 2>&1 | head -40

echo "=== 3 REBASE-NEEDED grep ==="
echo "nf-repo:"; grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -20; echo "nf_repo_hits_above (empty=zero)"
echo "consumer:"; grep -rn 'REBASE-NEEDED' ~/nf-a2-consumer --exclude-dir=.git 2>/dev/null | head -20; echo "consumer_hits_above (empty=zero)"

echo "=== 4 CONSUMER WORKTREE ==="
cd ~/nf-a2-consumer 2>&1 || echo "NO_CONSUMER"
echo "consumer_HEAD=$(git rev-parse HEAD 2>&1)"; echo "consumer_branch=$(git branch --show-current 2>&1)"
echo "consumer_status:"; git status --short 2>&1 | head -60
for p in builds/demo69/index.html demo69/index.html; do if [ -f "$p" ]; then echo "FOUND $p"; sha256sum "$p"; stat -c '%s %y %n' "$p"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" 2>&1 | sort | uniq -c | head; fi; done
echo "expected_index_sha=d0139201d29320820b73ccc746a1054705be3464ecc499fbf66b90501a4d904e size=6018014 token=NF_SHIP_EE:1207"

echo "=== 5 JENKINS ON DISK ONLY (no API, no credentials) ==="
JDIR=""
for d in /var/lib/jenkins/jobs/nova-fox-e2e; do [ -d "$d" ] && JDIR="$d"; done
if [ -z "$JDIR" ]; then JDIR=$(find /var/lib/jenkins -maxdepth 4 -type d -name 'nova-fox-e2e' 2>/dev/null | head -1); fi
echo "JDIR=$JDIR"
if [ -n "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds_list:"; ls "$JDIR/builds" 2>&1 | sort -n | tail -20
  LATEST=$(ls "$JDIR/builds" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1); echo "latest_build_num=$LATEST"
  for n in 36 37 $LATEST; do if [ -d "$JDIR/builds/$n" ]; then echo "--- build $n EXISTS ---"; grep -o '<result>[^<]*</result>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<duration>[^<]*</duration>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; grep -o '<startTime>[^<]*</startTime>' "$JDIR/builds/$n/build.xml" 2>&1|head -2; stat -c '%y %n' "$JDIR/builds/$n/build.xml" 2>&1; else echo "--- build $n ABSENT ---"; fi; done
else echo "JENKINS_JOB_DIR_NOT_FOUND_OR_NOT_READABLE=GAP"; ls -ld /var/lib/jenkins /var/lib/jenkins/jobs 2>&1 | head; fi
if [ -d /tmp/nf-e2e-37 ]; then echo "tmp_nf_e2e_37 EXISTS"; ls -la /tmp/nf-e2e-37/ 2>&1|head -20; else echo "tmp_nf_e2e_37 ABSENT"; fi
if [ -d /tmp/nf-e2e-36 ]; then echo "tmp_nf_e2e_36 EXISTS"; ls -la /tmp/nf-e2e-36/ 2>&1|head -20; else echo "tmp_nf_e2e_36 ABSENT"; fi

echo "=== 6 INVESTIGATOR/FIX ACTIVITY SINCE 2026-11-28 01:22 CST = 07:22 UTC ==="
echo "--- matching files newer than cutoff in /tmp (names/time/size) ---"
find /tmp -maxdepth 4 -newermt '2026-11-28 07:22:00 UTC' \( -iname '*inv36*' -o -iname '*r4-*' -o -iname '*fix*' -o -iname '*harness*' -o -iname '*fixture*' -o -iname '*grok*' -o -iname '*verdict*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100
echo "--- matching files newer than cutoff in home/nf-repo/nf-a2-consumer ---"
find ~/ ~/nf-repo ~/nf-a2-consumer -maxdepth 4 -newermt '2026-11-28 07:22:00 UTC' \( -iname '*inv36*' -o -iname '*r4-*' -o -iname '*fix*' -o -iname '*harness*' -o -iname '*fixture*' -o -iname '*grok*' -o -iname '*verdict*' \) -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -100
echo "--- ALL newest files in /tmp since cutoff (names/time/size, top 80) ---"
find /tmp -maxdepth 3 -newermt '2026-11-28 07:22:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80
echo "--- ALL newest files in home (excl .git) since cutoff ---"
find ~ -maxdepth 3 -newermt '2026-11-28 07:22:00 UTC' -type f -not -path '*/.git/*' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -80
echo "--- conclusion search: files stating conclusion about #36 clusters ---"
grep -rn -iE 'touch suite-context|fight audio|fox-vision|console chain|veer.*disproven|cluster A|cluster B|cluster C|cluster D' /tmp ~/nf-repo ~/nf-a2-consumer --include='*.txt' --include='*.log' --include='*.md' --include='*.out' 2>/dev/null | grep -v '/.git/' | head -100
echo "--- harness fixes landed? git log all branches since cutoff / mentioning harness ---"
cd ~/nf-repo; git log --all --oneline --since='2026-11-28 07:22:00 UTC' 2>&1 | head -40; echo "log_since_done"
git log --all --oneline --grep=harness -i 2>&1 | head -20; git log --all --oneline --grep=fix -i 2>&1 | head -20
echo "--- worktree modified/untracked names in all nf-a2 worktrees ---"
for d in ~/nf-a2-* ~/nf-repo; do if [ -d "$d/.git" ] || [ -f "$d/.git" ]; then echo "WT $d HEAD=$(git -C $d rev-parse --short HEAD 2>&1)"; git -C "$d" status --short 2>&1 | head -20; fi; done
echo "--- grep F-GAME in /tmp logs ---"
grep -rn 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' 2>/dev/null | head -60; echo "fgame_tmp_done"
echo "--- grep F-GAME in repos ---"
grep -rn 'F-GAME' ~/nf-repo ~/nf-a2-consumer --exclude-dir=.git 2>/dev/null | head -60; echo "fgame_repo_done"
find /tmp ~ -maxdepth 4 \( -iname '*F-GAME*' -o -iname '*fixture*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort -r | head -40

echo "=== 7 GROK MAILBOX ==="
for g in /chat/grok ~/chat/grok /home/wbic16/chat/grok; do echo "try $g:"; ls -ldt "$g" 2>&1 | head -3; ls -lt "$g" 2>&1 | head -40; done
echo "--- grok files since cutoff (names/time/size only) ---"
find /chat ~/chat -maxdepth 4 -path '*grok*' -newermt '2026-11-28 07:22:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60
echo "--- grok subject lines if present in newer files ---"
for f in $(find /chat ~/chat -maxdepth 4 -path '*grok*' -newermt '2026-11-28 07:22:00 UTC' -type f 2>/dev/null | head -20); do echo "FILE $f"; grep -m2 -iE '^subject:|^re:|^from:' "$f" 2>/dev/null | head -3; done

echo "=== 8 AWSBOX VIA HUB ==="
timeout 20 ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo AWS_OK $(hostname); sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -30
echo "awsbox_exit=$?"
echo "expected_aws_sha=9c9a99379c0952be0c08edbe3557282600a69316ebd5dfb3d0f4f1eb13731a4e token EE1207"

echo "=== 9 LOAD FINAL ==="
cat /proc/loadavg
echo "=== DONE ==="; date -u; TZ='America/Chicago' date
