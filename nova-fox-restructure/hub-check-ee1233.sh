#!/bin/bash
# READ-ONLY verifier EE 1233 — no edits/commits/pushes/triggers/staging.
set -u
echo "=== HOST/TIME ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; uptime
echo "=== 1. EXO HEAD (~/nf-repo) ==="
cd /home/wbic16/nf-repo || { echo NF_REPO_MISSING; }
if [ -d /home/wbic16/nf-repo ]; then
  echo "local_HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
  git fetch origin exo 2>&1; echo "fetch_exit=$?"
  echo "origin_exo=$(git rev-parse origin/exo)"
  echo "--- origin/exo log -8 ---"; git log --oneline -8 origin/exo
  echo "--- ls-remote exo ---"; timeout 30 git ls-remote origin refs/heads/exo 2>&1; echo "lsremote_exit=$?"
  echo "--- all remote branches ---"; git branch -r 2>/dev/null
  echo "--- local branches (a2 / carve / harness / skysso) ---"; git branch -a 2>/dev/null | grep -Ei 'a2|carve|harness|skysso' || echo "none matched in nf-repo branch list"
fi
echo "=== 2. TRUE-REBASE BRANCH TIPS ==="
# branches may live in nf-repo or in per-area worktrees; check both
if [ -d /home/wbic16/nf-repo ]; then
  for b in a2-move a2-load a2-portal a2-grav a2-monster a2-skysso a2-carve a2-harness; do
    for ref in "refs/heads/$b" "refs/remotes/origin/$b"; do
      if git show-ref --verify --quiet "$ref" 2>/dev/null; then echo "$ref = $(git rev-parse $ref) $(git log -1 --format='%ci %s' $ref | head -c 200)"; fi
    done
  done
fi
echo "--- nf-a2-* worktree dirs ---"
ls -dlt --time-style=full-iso /home/wbic16/nf-a2-* /home/wbic16/nf-*carve* /home/wbic16/nf-*harness* 2>/dev/null
for d in /home/wbic16/nf-a2-move /home/wbic16/nf-a2-load /home/wbic16/nf-a2-portal /home/wbic16/nf-a2-grav /home/wbic16/nf-a2-monster /home/wbic16/nf-a2-skysso /home/wbic16/nf-a2-carve /home/wbic16/nf-a2-harness /home/wbic16/nf-a2-consumer; do
  if [ -d "$d/.git" ] || [ -f "$d/.git" ]; then
    echo "--- $d ---"
    ( cd "$d" && echo "HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)" && git log --oneline -3 && echo "-- status --" && git status --porcelain=v1 | head -40 )
  fi
done
echo "--- worktree list (nf-repo) ---"
[ -d /home/wbic16/nf-repo ] && (cd /home/wbic16/nf-repo && git worktree list 2>&1)
echo "=== 3. CORRECTION WORK STATE ==="
if [ -d /home/wbic16/nf-a2-load ]; then
  echo "--- nf-a2-load dirty files + mtimes ---"
  ( cd /home/wbic16/nf-a2-load && git status --porcelain=v1 | head -60 )
  ls -lt --time-style=full-iso /home/wbic16/nf-a2-load/builds/demo69/ 2>/dev/null | head -30
  find /home/wbic16/nf-a2-load -maxdepth 4 -type f -newermt '2026-11-27 23:28:00' -printf '%TY-%Tm-%TdT%TH:%TM:%TS %p\n' 2>/dev/null | grep -v '/.git/' | sort | tail -40
fi
if [ -d /home/wbic16/nf-a2-harness ]; then
  echo "--- nf-a2-harness state ---"
  ( cd /home/wbic16/nf-a2-harness && echo "HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)" && git status --porcelain=v1 | head -40 && ls -lt builds/ 2>/dev/null | head )
fi
echo "--- carve areas ---"
find /home/wbic16 -maxdepth 2 -iname '*carve*' -printf '%TY-%Tm-%TdT%TH:%TM %p\n' 2>/dev/null | head -20
echo "--- probe processes ---"
pgrep -af 'cdp_test3|probe|inv-' 2>/dev/null | head -30; echo "pgrep_exit=$?"
ps aux 2>/dev/null | grep -Ei 'cdp_test3|inv-|probe' | grep -v grep | head -20
echo "--- load ---"; cat /proc/loadavg
echo "=== 4. CONSUMER WORKTREE ~/nf-a2-consumer ==="
if [ -d /home/wbic16/nf-a2-consumer ]; then
  cd /home/wbic16/nf-a2-consumer
  echo "HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
  git status --porcelain=v1 | head -40
  if [ -f builds/demo69/cdp_test3.mjs ]; then sha256sum builds/demo69/cdp_test3.mjs; stat -c '%s %y %n' builds/demo69/cdp_test3.mjs; fi
  if [ -f builds/demo69/index.html ]; then sha256sum builds/demo69/index.html; stat -c '%s %y %n' builds/demo69/index.html; echo "-- NF_SHIP_EE in demo69/index.html --"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo69/index.html | sort | uniq -c; echo "NF_SHIP_EE_count=$(grep -o 'NF_SHIP_EE' builds/demo69/index.html | wc -l)"; fi
  ls -lt builds/ 2>/dev/null | head -10
  echo "--- REBASE flags/files near consumer demo69 ---"
  find /home/wbic16/nf-a2-consumer -maxdepth 3 -iname '*REBASE*' 2>/dev/null | head
  grep -l 'REBASE-NEEDED' builds/demo69/* 2>/dev/null | head
else echo NF_A2_CONSUMER_MISSING; fi
echo "=== 5. JENKINS nova-fox-e2e ==="
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
if [ -n "${TOKEN:-}" ]; then
  echo "--- job api ---"
  curl -s -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration],builds[number,result,building]{0,4}"
  echo; echo "--- queue ---"
  curl -s -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name],why]"
  echo; echo "--- running executors ---"
  curl -s -u "builders:$TOKEN" "$BASE/computer/api/json?tree=computer[displayName,executors[currentExecutable[url,fullDisplayName]]]" | head -c 2000; echo
fi
echo "--- build dirs on disk ---"
ls -lt /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>&1 | head -12
for n in 35 34; do
  f=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/build.xml
  if [ -f "$f" ]; then echo "build $n:"; grep -o '<result>[^<]*</result>' "$f" | head -1; grep -o '<timestamp>[0-9]*</timestamp>' "$f" | head -1; grep -o '<duration>[0-9]*</duration>' "$f" | head -1; fi
done
echo "--- REBASE-NEEDED anywhere obvious ---"
find /home/wbic16/nf-repo /home/wbic16/nf-a2-consumer -maxdepth 2 -iname '*REBASE*' 2>/dev/null | head
echo "=== 6. ACCEPTANCE FIXTURES F-GAME evidence (newer than 2026-11-27 23:28 CST) ==="
find /tmp /home/wbic16/nf-a2-consumer /home/wbic16/nf-a2-load /home/wbic16/nf-a2-harness -type f -newermt '2026-11-27 23:28:00' \( -iname '*fixture*' -o -iname '*F-GAME*' -o -iname '*fgame*' -o -iname '*acceptance*' \) -printf '%TY-%Tm-%TdT%TH:%TM:%TS %p\n' 2>/dev/null | head -30; echo "fixture_search_done"
grep -rl 'F-GAME' /tmp --include='*.txt' --include='*.log' --include='*.out' 2>/dev/null | head -10
ls -lt /tmp 2>/dev/null | head -25
echo "=== 7. AWSBOX STAGING (via hub ssh) ==="
timeout 40 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'echo STAGING; sha256sum ~/fox-phext-launch/site/index.html 2>&1; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html 2>&1; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html 2>&1 | sort | uniq -c; ls -lt ~/fox-phext-launch/site/ 2>&1 | head -12; echo WEBROOT; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>&1 | sort | uniq -c; sha256sum /sites/web/fox.phext.io/index.html 2>&1; stat -c "%s %y %n" /sites/web/fox.phext.io/index.html 2>&1' 2>&1; echo "awsbox_exit=$?"
echo "=== DONE ==="
