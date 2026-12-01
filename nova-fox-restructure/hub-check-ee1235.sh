#!/bin/bash
# READ-ONLY verifier EE 1235/1236 - no edits/commits/pushes/triggers/staging/builds.
set -u
echo "=== HOST/TIME ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; uptime; echo "loadavg=$(cat /proc/loadavg)"
echo "=== 1. EXO HEAD (~/nf-repo) ==="
cd /home/wbic16/nf-repo || echo NF_REPO_MISSING
if [ -d /home/wbic16/nf-repo ]; then
  echo "local_HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
  git log -1 --format='HEAD_subject=%s HEAD_time=%ci' HEAD
  git fetch origin exo 2>&1; echo "fetch_exit=$?"
  echo "origin_exo=$(git rev-parse origin/exo)"
  git log -1 --format='origin_subject=%s origin_time=%ci' origin/exo
  echo "--- origin/exo log -8 ---"; git log --oneline -8 origin/exo
  echo "--- ls-remote exo ---"; timeout 30 git ls-remote origin refs/heads/exo 2>&1; echo "lsremote_exit=$?"
  echo "advanced_past_cbbafe1=$(git rev-parse HEAD)"
fi
echo "=== 2. BRANCH TIPS ==="
if [ -d /home/wbic16/nf-repo ]; then
  for b in a2-move a2-load a2-portal a2-grav a2-monster a2-skysso a2-carve a2-harness; do
    found=0
    for ref in "refs/heads/$b" "refs/remotes/origin/$b"; do
      if git show-ref --verify --quiet "$ref" 2>/dev/null; then echo "$b $ref = $(git rev-parse $ref) | $(git log -1 --format='%ci | %s' $ref)"; found=1; fi
    done
    [ "$found" = "0" ] && echo "$b NOT_FOUND_in_nf-repo"
  done
fi
echo "--- worktree list ---"; (cd /home/wbic16/nf-repo && git worktree list 2>&1)
for d in /home/wbic16/nf-a2-consumer /home/wbic16/nf-a2-load /home/wbic16/nf-a2-skysso /home/wbic16/nf-a2-carve /home/wbic16/nf-a2-harness /home/wbic16/nf-a2-move /home/wbic16/nf-a2-portal /home/wbic16/nf-a2-grav /home/wbic16/nf-a2-monster; do
  if [ -e "$d/.git" ]; then echo "--- WT $d ---"; ( cd "$d" && echo "HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)" && git log -1 --format='%ci | %s' && echo "--status--" && git status --porcelain=v1 | head -50 ); else echo "--- WT $d MISSING ---"; fi
done
echo "=== 3. CONSUMER DETAIL ==="
if [ -d /home/wbic16/nf-a2-consumer ]; then
  cd /home/wbic16/nf-a2-consumer
  if [ -f builds/demo69/cdp_test3.mjs ]; then sha256sum builds/demo69/cdp_test3.mjs; stat -c '%s %y %n' builds/demo69/cdp_test3.mjs; else echo "cdp_test3.mjs MISSING"; ls builds/demo69/ 2>&1 | head -30; fi
  if [ -f builds/demo69/index.html ]; then sha256sum builds/demo69/index.html; stat -c '%s %y %n' builds/demo69/index.html; echo "--NF_SHIP_EE--"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo69/index.html | sort | uniq -c; echo "NF_SHIP_EE_count=$(grep -o 'NF_SHIP_EE' builds/demo69/index.html | wc -l)"; else echo "demo69/index.html MISSING"; fi
  ls -lt builds/ 2>/dev/null | head -12
fi
echo "=== 4b. PROCESSES / TMP LOGS carve harness load skysso ==="
ps aux 2>/dev/null | grep -Ei 'carve|harness|a2-load|a2-skysso|cdp_test3|inv-' | grep -v grep | head -30; echo "ps_done"
pgrep -af 'carve|harness|skysso' 2>/dev/null | head -20; echo "pgrep_exit=$?"
ls -lt --time-style=full-iso /tmp/*carve* /tmp/*harness* /tmp/*load* /tmp/*skysso* 2>/dev/null | head -40; echo "tmp_glob_done"
find /tmp -maxdepth 1 -type f -newermt '2026-11-27 23:58:00' -printf '%TY-%Tm-%TdT%TH:%TM:%TS %p\n' 2>/dev/null | sort | tail -40
echo "=== 5. JENKINS nova-fox-e2e ==="
ls -l ~/hub-japi.sh /home/wbic16/hub-japi.sh 2>/dev/null; find /home/wbic16 -maxdepth 2 -name 'hub-japi.sh' 2>/dev/null | head
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
if [ -n "${TOKEN:-}" ]; then
  echo "--- job api ---"; curl -sS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration],builds[number,result,building]{0,5}" 2>&1 | head -c 3000; echo
  echo "--- queue ---"; curl -sS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name],why]" 2>&1 | head -c 2000; echo
  echo "--- executors ---"; curl -sS -m 20 -u "builders:$TOKEN" "$BASE/computer/api/json?tree=computer[displayName,executors[currentExecutable[url,fullDisplayName]]]" 2>&1 | head -c 2000; echo
fi
echo "--- build dirs ---"; ls -lt /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>&1 | head -12; cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>&1
for n in 36 35 34; do f=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/build.xml; if [ -f "$f" ]; then echo "build $n:"; grep -o '<result>[^<]*</result>' "$f" | head -1; grep -o '<timestamp>[0-9]*</timestamp>' "$f" | head -1; grep -o '<duration>[0-9]*</duration>' "$f" | head -1; tail -3 /var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log 2>/dev/null; grep -Eo '[0-9]+/[0-9]+|224 passed|25 failed' /var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log 2>/dev/null | tail -5; fi; done
echo "=== 6. REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' /home/wbic16/nf-repo --include='*.md' 2>/dev/null | head -20; echo "grep_repo_done"
find /home/wbic16/nf-repo /home/wbic16/nf-a2-consumer /home/wbic16/nf-a2-load /home/wbic16/nf-a2-skysso /home/wbic16/nf-a2-carve /home/wbic16/nf-a2-harness -maxdepth 3 -iname '*REBASE*' 2>/dev/null | head -20; echo "find_rebase_done"
find /home/wbic16 -maxdepth 2 -type f -newermt '2026-11-27 23:58:00' -printf '%TY-%Tm-%TdT%TH:%TM:%TS %p\n' 2>/dev/null | grep -v '/.git/' | sort | tail -40
echo "=== 7. FIXTURE EVIDENCE F-GAME newer than 2026-11-27 23:28 CST ==="
find /tmp /home/wbic16/nf-a2-consumer /home/wbic16/nf-a2-load /home/wbic16/nf-a2-harness /home/wbic16/nf-a2-carve /home/wbic16/nf-a2-skysso -type f -newermt '2026-11-27 23:58:00' \( -iname '*fixture*' -o -iname '*F-GAME*' -o -iname '*fgame*' -o -iname '*acceptance*' \) -printf '%TY-%Tm-%TdT%TH:%TM:%TS %p\n' 2>/dev/null | head -30; echo "fixture_find_done"
grep -rl 'F-GAME' /tmp 2>/dev/null | head -10; echo "fgame_grep_done"
ls -lt --time-style=full-iso /tmp 2>/dev/null | head -25
echo "=== 8. AWSBOX STAGING via hub ==="
timeout 40 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'echo STAGING; sha256sum ~/fox-phext-launch/site/index.html 2>&1; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html 2>&1 | sort | uniq -c; ls -lt ~/fox-phext-launch/site/ 2>&1 | head -12' 2>&1; echo "awsbox_exit=$?"
echo "=== 9. LOAD ==="; cat /proc/loadavg; uptime
echo "=== DONE ==="
echo "=== 10. EXTRA EE1235: since-23:58 movement ==="
echo "-- all branch logs since 23:58 --"
cd /home/wbic16/nf-repo 2>/dev/null && git log --all --oneline --since='2026-11-27 23:58:00' --format='%h %ci %d %s' 2>&1 | head -40
echo "-- consumer processes broad --"
ps aux 2>/dev/null | grep -Ei 'consumer|jenkins|cdp|chrom|node|build3|test3|skysso|carve|harness' | grep -v grep | head -50; echo ps_broad_done
echo "-- tmp newer than 23:58 --"
find /tmp -maxdepth 2 -newermt '2026-11-27 23:58:00' -printf '%TY-%Tm-%TdT%TH:%TM:%TS %y %p\n' 2>/dev/null | sort | tail -60
echo "-- home worktrees newer files (non-git) since 23:58 --"
find /home/wbic16/nf-a2-consumer /home/wbic16/nf-a2-skysso /home/wbic16/nf-a2-harness /home/wbic16/nf-a2-carve -type f -newermt '2026-11-27 23:58:00' 2>/dev/null | grep -v '/.git/' | head -60
echo "-- consumer demo69 listing --"
ls -lt --time-style=full-iso /home/wbic16/nf-a2-consumer/builds/demo69/ 2>/dev/null | head -40
echo "-- consumer demo69 cylinder markers (if sources present) --"
grep -c 'CylinderGeometry' /home/wbic16/nf-a2-consumer/builds/demo69/* 2>/dev/null | grep -v ':0$' | head; echo cyl_done
grep -rn 'REBASE-NEEDED' /home/wbic16/*.md /home/wbic16/nf-repo/*.md 2>/dev/null | head; echo rebase_home_done
echo "=== EXTRA DONE ==="
