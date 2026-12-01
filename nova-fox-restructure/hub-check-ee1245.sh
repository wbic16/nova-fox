#!/bin/bash
# READ-ONLY verifier EE 1245. No edits/commits/pushes/triggers/restarts/staging writes except /tmp script itself.
set -u
THRESH='2026-11-28 06:53:00 UTC'
echo "=== TIME / EE / LOAD (start) ==="
hostname; TZ=America/Chicago date '+CST %Y-%m-%d %H:%M:%S %Z'; date -Is; date -u -Is
NOW=$(date +%s); echo "now_unix=$NOW EE=$(( (NOW - 1795327200) / 420 + 1 ))"
cat /proc/loadavg; uptime
echo "=== 1. EXO HEAD ~/nf-repo ==="
cd /home/wbic16/nf-repo 2>/dev/null || { echo NF_REPO_MISSING; exit 0; }
echo "local_HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "--- ls-remote exo ---"; timeout 30 git ls-remote origin refs/heads/exo 2>&1; echo "lsremote_exit=$?"
echo "prior_tip=86ba3f945722af3d53f0864b5f2d038c31d00c4e baseline_local=cbbafe1"
echo "--- origin/exo log -8 ---"; git log --oneline -8 origin/exo 2>&1
if git cat-file -e 86ba3f945722af3d53f0864b5f2d038c31d00c4e 2>/dev/null; then git merge-base --is-ancestor 86ba3f945722af3d53f0864b5f2d038c31d00c4e origin/exo && echo "prior_tip_ancestor_YES" || echo "prior_tip_ancestor_NO"; git log -1 --format='%H %ci %s' 86ba3f945722af3d53f0864b5f2d038c31d00c4e 2>&1; else echo "prior_tip_object_ABSENT"; fi
echo "=== 2. BRANCH TIPS a2-* ==="
git for-each-ref --format="%(refname) %(objectname)" "refs/heads/a2-*" "refs/remotes/origin/a2-*" 2>&1 | sort
echo "--- expected prior tips ---"
echo "a2-move c380bf8 a2-load 3df3b76 a2-portal f156e2a a2-grav 46869e4 a2-monster c166396 a2-carve 6cc00f3 a2-skysso a95382b a2-harness 542d221->1d76d1a? a2-dial 65f7dcb"
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-harness a2-dial; do
  if git show-ref --verify --quiet "refs/heads/$b"; then echo "$b local $(git rev-parse refs/heads/$b)"; git log -1 --format='  %ci %s' "refs/heads/$b" 2>&1;
  elif git show-ref --verify --quiet "refs/remotes/origin/$b"; then echo "$b origin-only $(git rev-parse refs/remotes/origin/$b)";
  else echo "$b MISSING"; fi
done
echo "--- harness 1d76d1a resolve ---"
git rev-parse 1d76d1a 2>&1; git log -1 --format='%H %ci %s' 1d76d1a 2>&1; git log --oneline -5 a2-harness 2>&1
echo "--- worktree list ---"; git worktree list 2>&1
echo "--- nf-a2-* dirs ---"; ls -ld /home/wbic16/nf-a2-* 2>&1
echo "=== 3. CONSUMER + ALL nf-a2-* WORKTREES ==="
for d in /home/wbic16/nf-a2-*; do
  [ -d "$d" ] || continue
  echo "===== WORKTREE $d ====="
  cd "$d" 2>/dev/null || continue
  echo "HEAD=$(git rev-parse HEAD 2>&1) branch=$(git branch --show-current 2>&1)"
  git log -1 --format='%ci %s' HEAD 2>&1
  echo "--status-short (head 80)--"; git status --short 2>&1 | head -80; echo "status_done_$d"
  echo "--log -3--"; git log --oneline -3 2>&1
done
echo "=== 3b. CONSUMER demo69 detail ==="
cd /home/wbic16/nf-a2-consumer 2>/dev/null && {
  if [ -f builds/demo69/index.html ]; then sha256sum builds/demo69/index.html; stat -c '%s %y %n' builds/demo69/index.html; echo "NF_values:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo69/index.html | sort | uniq -c; echo "NF_total=$(grep -o NF_SHIP_EE builds/demo69/index.html | wc -l)"; else echo "demo69_index_MISSING"; fi
  echo "--newest demo69 files--"; find builds/demo69 -type f -printf '%T@ %TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort -n | tail -12
  echo "--demo69 files newer than thresh--"; find builds/demo69 -type f -newermt "$THRESH" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -60; echo "demo69_newer_done"
  echo "--gdial-sos / SOS_PATTERN in demo69--"; grep -rIn -e 'gdial-sos' -e 'SOS_PATTERN' builds/demo69 2>/dev/null | head -40; echo "grep_dial_done count=$(grep -rI -e 'gdial-sos' -e 'SOS_PATTERN' builds/demo69 2>/dev/null | wc -l)"
  echo "--cdp_test3.mjs locations in consumer--"; find . -name 'cdp_test3.mjs' -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | head -20
  for f in $(find . -name 'cdp_test3.mjs' 2>/dev/null | head -5); do echo "--- $f ---"; stat -c '%s %y %n' "$f"; grep -n -e 'walkThroughRift' -e 'faceTheRing' "$f" 2>/dev/null | head -40; echo "polling_check:"; grep -n -A3 -B3 'walkThroughRift' "$f" 2>/dev/null | head -80; done
}
echo "=== 3c. HARNESS worktree cdp_test3 check ==="
for d in /home/wbic16/nf-a2-harness /home/wbic16/nf-a2-harness2; do if [ -d "$d" ]; then echo "-- $d --"; find "$d" -name 'cdp_test3.mjs' 2>/dev/null | head -5 | while read f; do echo "--- $f ---"; stat -c '%s %y %n' "$f"; grep -n -e 'walkThroughRift' -e 'faceTheRing' "$f" | head -40; done; fi; done
echo "-- gdial in any nf-a2-*/builds/demo* --"; grep -rIl -e 'gdial-sos' -e 'SOS_PATTERN' /home/wbic16/nf-a2-*/builds 2>/dev/null | head -20; echo "gdial_any_done"
echo "=== 4. UNIT / TEST3 evidence newer than thresh ==="
find /tmp /home/wbic16/nf-a2-consumer /home/wbic16/nf-a2-harness /home/wbic16/nf-repo -maxdepth 4 -type f -newermt "$THRESH" \( -iname '*test3*' -o -iname '*unit*' -o -iname '*consumer*' -o -iname '*final*' -o -iname '*gate*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -120; echo "unit_find_done"
for f in $(find /tmp -maxdepth 3 -type f -newermt "$THRESH" \( -iname '*unit*' -o -iname '*test3*' -o -iname '*consumer*' -o -iname '*final*' -o -iname '*gate*' \) 2>/dev/null | head -20); do echo "===== TAIL40 $f ====="; tail -40 "$f" 2>&1; done
echo "unit_tail_done"
echo "=== 5. JENKINS nova-fox-e2e ==="
echo "nextBuildNumber_file=$(cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>&1)"
ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -8
for n in $(ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -4); do echo "--build $n--"; f=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/build.xml; [ -f "$f" ] && { grep -o '<result>[^<]*</result>' "$f" | head -1; grep -o '<duration>[0-9]*</duration>' "$f" | head -1; grep -o '<timestamp>[0-9]*</timestamp>' "$f" | head -1; stat -c '%s %y %n' "$f"; }; [ -f "/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log" ] && { stat -c '%s %y %n' "/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log"; grep -Eo '[0-9]+ passed|[0-9]+ failed' "/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log" 2>/dev/null | tail -6; tail -20 "/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log" 2>/dev/null; }; done
echo "--queue dir--"; ls -l /var/lib/jenkins/queue.xml 2>&1 | head -5; grep -c 'nova-fox-e2e' /var/lib/jenkins/queue.xml 2>/dev/null || echo "queue_grep_unreadable_or_absent"
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r' || true)
echo "token_present_as_wbic16=$([ -n "${TOKEN:-}" ] && echo yes || echo no_or_unreadable)"
if [ -n "${TOKEN:-}" ]; then BASE="http://100.88.154.1:8080"; echo "--job api--"; curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration]" 2>&1 | head -c 2000; echo; echo "--queue api--"; curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/queue/api/json" 2>&1 | head -c 2000; echo; else echo "API_SKIPPED_no_token_as_wbic16_gap_recorded"; fi
echo "=== 6. FIXTURES F-GAME ==="
grep -rIl 'F-GAME' /tmp /home/wbic16/nf-a2-consumer /home/wbic16/nf-repo /home/wbic16/nf-a2-harness 2>/dev/null | head -30; echo "fgame_files_done"
find /tmp /home/wbic16/nf-a2-consumer -maxdepth 4 -type f -newermt "$THRESH" -iname '*fixture*' -o -maxdepth 4 -type f -newermt "$THRESH" -iname '*F-GAME*' 2>/dev/null | head -20; echo "fgame_find_done"
echo "=== 7. REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-repo --include='*.md' 2>/dev/null | head -20; echo "grep_nf-repo_done"
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-a2-consumer --include='*.md' 2>/dev/null | head -20; echo "grep_consumer_done"
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-a2-* --include='*.md' 2>/dev/null | head -20; echo "grep_all_done"
echo "=== 8. /tmp newer than thresh relevant ==="
find /tmp -maxdepth 3 -type f -newermt "$THRESH" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -150; echo "find_tmp_newer_done"
echo "-- tails of new verdict/result/consumer/final/gate/unit/e2e logs --"
for f in $(find /tmp -maxdepth 3 -type f -newermt "$THRESH" \( -iname '*verdict*' -o -iname '*result*' -o -iname '*consumer*' -o -iname '*final*' -o -iname '*gate*' -o -iname '*unit*' -o -iname '*e2e*' -o -iname '*jenkins*' -o -iname '*fixture*' \) 2>/dev/null | head -20); do echo "===== TAIL50 $f ====="; tail -50 "$f" 2>&1; echo "===== END $f ====="; done
echo "tmp_tails_done"
echo "=== 9. PROCESSES ==="
ps -eo pid,etime,lstart,cmd 2>/dev/null | grep -Ei 'demo69|demo70|test3|cdp|jenkins|consumer|final|dial|harness' | grep -v grep | head -80; echo "ps_done"
cat /proc/loadavg; uptime
echo "=== 10. AWSBOX STAGING via hub ==="
timeout 40 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'for fn in index.html nova-fox-full.html; do f=~/fox-phext-launch/site/$fn; if [ -f "$f" ]; then sha256sum "$f"; stat -c "%s %y %n" "$f"; grep -o "NF_SHIP_EE:[0-9]*" "$f" | sort | uniq -c; echo NF_total_$(grep -o NF_SHIP_EE "$f" | wc -l); else echo "$fn ABSENT"; fi; done' 2>&1; echo "awsbox_exit=$?"
echo "=== TIME/EE end ==="; TZ=America/Chicago date '+CST %Y-%m-%d %H:%M:%S %Z'; NOW2=$(date +%s); echo "now_unix=$NOW2 EE=$(( (NOW2 - 1795327200) / 420 + 1 ))"; cat /proc/loadavg
echo "=== DONE ==="
