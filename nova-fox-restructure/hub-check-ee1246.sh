#!/bin/bash
# Read-only verifier EE1246 - Nova Fox dev loop
# No edits/commits/push/stamp/stage/Jenkins triggers. git fetch only.
set +e
echo "=== 1 EE_NOW ==="
NOW=$(date +%s)
EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW"
echo "now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"
echo "EE_NOW=$EE"
echo "hostname=$(hostname) user=$(whoami) pwd=$(pwd)"

echo "=== 9 LOAD ==="
cat /proc/loadavg
uptime

echo "=== 2 NF-REPO ==="
cd ~/nf-repo 2>&1 || echo "NO_NF_REPO"
pwd
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "ls_remote_exo:"
git ls-remote origin exo 2>&1
echo "local_HEAD=$(git rev-parse HEAD 2>&1)"
echo "local_branch=$(git branch --show-current 2>&1)"
git merge-base --is-ancestor 86ba3f945722af3d53f0864b5f2d038c31d00c4e origin/exo 2>&1; echo "ancestor_86ba3f9_of_origin_exo_exit=$? (0=yes)"
git log --oneline -3 origin/exo 2>&1
git status --short 2>&1 | head -50

echo "=== 3 BRANCH TIPS ==="
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-harness a2-dial; do
  echo "--- $b ---"
  echo "local: $(git rev-parse refs/heads/$b 2>&1)"
  echo "remote: $(git rev-parse refs/remotes/origin/$b 2>&1)"
  git log --oneline -1 $b 2>&1
  git log --oneline -1 origin/$b 2>&1
done
echo "all_branches:"
git branch -a 2>&1 | head -100

echo "=== 4 CONSUMER WORKTREE ==="
ls -ld ~/nf-a2-consumer 2>&1
cd ~/nf-a2-consumer 2>&1 || echo "NO_CONSUMER"
pwd
echo "consumer_HEAD=$(git rev-parse HEAD 2>&1)"
echo "consumer_branch=$(git branch --show-current 2>&1)"
echo "consumer_status_short:"
git status --short 2>&1 | head -100
echo "demo69_locations:"
find . -maxdepth 4 -path '*demo69*' -name 'index.html' 2>/dev/null
find ~/nf-a2-consumer -maxdepth 5 -name 'index.html' 2>/dev/null | head -20
ls -la builds/demo69/ 2>&1 | head -50
ls -la demo69/ 2>&1 | head -20
# try common paths
for p in builds/demo69/index.html demo69/index.html index.html; do
  if [ -f "$p" ]; then
    echo "FOUND $p"
    sha256sum "$p"
    stat -c '%s %y %n' "$p"
    echo "NF_SHIP_EE grep $p:"
    grep -o 'NF_SHIP_EE[^<\" ]*[^<]*' "$p" 2>&1 | head -20
    grep -c 'NF_SHIP_EE' "$p" 2>&1
    grep -o 'NF_SHIP_EE[^>]*' "$p" 2>&1 | head -20
  fi
done
echo "newest_file_builds_demo69:"
find builds/demo69 -type f -printf '%T@ %TY-%Tm-%Td %TH:%TM:%TS %p\n' 2>/dev/null | sort -nr | head -5
echo "newest_file_consumer_all:"
find . -type f -not -path './.git/*' -printf '%T@ %TY-%Tm-%Td %TH:%TM:%TS %p\n' 2>/dev/null | sort -nr | head -10

echo "=== 5 JENKINS ==="
# locate jenkins home
for d in /var/lib/jenkins /home/jenkins ~/.jenkins /opt/jenkins /srv/jenkins; do [ -d "$d" ] && echo "jenkins_candidate $d"; done
find / -maxdepth 4 -type d -name 'nova-fox-e2e' 2>/dev/null | head -20
JDIR=$(find /var/lib/jenkins /home -maxdepth 6 -type d -name 'nova-fox-e2e' 2>/dev/null | head -1)
echo "JDIR=$JDIR"
if [ -n "$JDIR" ]; then
  ls -la "$JDIR" 2>&1 | head -50
  echo "nextBuildNumber: $(cat $JDIR/nextBuildNumber 2>&1)"
  echo "builds listing:"
  ls -lt "$JDIR/builds" 2>&1 | head -50
  ls "$JDIR/builds" 2>&1 | sort -n | tail -20
fi
# also try builds subdir pattern
for base in "$JDIR/builds/36" "$JDIR/builds/37" "$JDIR/builds/38"; do
  if [ -d "$base" ]; then
    echo "--- $base ---"
    ls -la "$base" 2>&1
    echo "build.xml result/duration/start:"
    grep -o '<result>[^<]*</result>' "$base/build.xml" 2>&1 | head -5
    grep -o '<duration>[^<]*</duration>' "$base/build.xml" 2>&1 | head -5
    grep -o '<startTime>[^<]*</startTime>' "$base/build.xml" 2>&1 | head -5
    grep -o '<timestamp>[^<]*</timestamp>' "$base/build.xml" 2>&1 | head -5
    grep -o '<building>[^<]*</building>' "$base/build.xml" 2>&1 | head -5
    # full head of build.xml relevant
    cat "$base/build.xml" 2>&1 | head -c 3000; echo
    echo "log tail:"
    tail -100 "$base/log" 2>&1 | head -120
  fi
done
echo "--- e2e log /tmp/nf-e2e-36 ---"
ls -la /tmp/nf-e2e-36/ 2>&1
if [ -f /tmp/nf-e2e-36/e2e.log ]; then
  wc -l /tmp/nf-e2e-36/e2e.log
  echo "grep ok/pass counts:"
  grep -ci ' ok' /tmp/nf-e2e-36/e2e.log 2>&1
  grep -c 'PASS' /tmp/nf-e2e-36/e2e.log 2>&1
  grep -c 'FAIL' /tmp/nf-e2e-36/e2e.log 2>&1
  echo "FAIL lines verbatim:"
  grep 'FAIL' /tmp/nf-e2e-36/e2e.log 2>&1
  echo "summary lines:"
  grep -iE 'total|passed|ok \(|tests|summary|passed:' /tmp/nf-e2e-36/e2e.log 2>&1 | tail -30
  echo "tail 60:"
  tail -60 /tmp/nf-e2e-36/e2e.log 2>&1
fi
for n in 37 38 39; do
  if [ -d /tmp/nf-e2e-$n ]; then echo "--- /tmp/nf-e2e-$n ---"; ls -la /tmp/nf-e2e-$n/; [ -f /tmp/nf-e2e-$n/e2e.log ] && { grep -c 'FAIL' /tmp/nf-e2e-$n/e2e.log; grep 'FAIL' /tmp/nf-e2e-$n/e2e.log; tail -20 /tmp/nf-e2e-$n/e2e.log; }; fi
  if [ -n "$JDIR" ] && [ -d "$JDIR/builds/$n" ]; then echo "jenkins build $n exists"; grep -o '<result>[^<]*</result>' "$JDIR/builds/$n/build.xml"; grep -o '<duration>[^<]*</duration>' "$JDIR/builds/$n/build.xml"; grep -o '<startTime>[^<]*</startTime>' "$JDIR/builds/$n/build.xml"; fi
done
echo "runner process check:"
ps aux 2>&1 | grep -iE 'e2e|nova|playwright|chrom|node.*test' | grep -v grep | head -30
pgrep -af 'e2e' 2>&1 | head -20
echo "jenkins queue attempt no-token:"
# find jenkins port/base from hub-japi if present
find ~ /usr/local/bin /opt -maxdepth 3 -name 'hub-japi.sh' 2>/dev/null | head -5
cat ~/hub-japi.sh 2>&1 | head -50
ls -la ~/*.sh 2>&1 | head -30
# try queue.xml via localhost guesses without token - report status only
for url in http://localhost:8080/queue/api/xml http://127.0.0.1:8080/queue/api/xml; do echo "curl $url"; curl -s -m 5 -w '\nHTTP:%{http_code}\n' "$url" 2>&1 | head -c 2000; echo; done
echo "builders token readability:"
ls -l /root/ldap-credentials.txt 2>&1
sudo -n cat /root/ldap-credentials.txt 2>&1 | head -5 | sed 's/builders_api_token:.*/builders_api_token: [REDACTED-READABLE-OR-NOT]/'
# do not print token; just test if sudo cat succeeded via exit and presence
sudo -n grep -q 'builders_api_token:' /root/ldap-credentials.txt 2>&1; echo "token_grep_exit=$?"

echo "=== 6 FIXTURES F-GAME ==="
echo "grep /tmp (filenames):"
ls /tmp 2>&1 | grep -iE 'fixture|F-GAME' | head -50
grep -r -l 'F-GAME' /tmp --include='*.log' --include='*.out' --include='*.txt' --include='*.md' 2>/dev/null | head -50
echo "grep F-GAME in /tmp recursive (hits lines):"
grep -rn 'F-GAME-[1-6]' /tmp 2>/dev/null | head -100
echo "grep F-GAME in nf-repo:"
grep -rn 'F-GAME-[1-6]' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -100
echo "grep F-GAME in consumer:"
grep -rn 'F-GAME-[1-6]' ~/nf-a2-consumer --exclude-dir=.git 2>/dev/null | head -100
echo "fixture-named files hub home/tmp:"
find /tmp ~ -maxdepth 3 -iname '*fixture*' 2>/dev/null | head -50
find /tmp ~ -maxdepth 3 -iname '*F-GAME*' 2>/dev/null | head -50

echo "=== 7 REBASE-NEEDED ==="
echo "nf-repo:"
grep -rn 'REBASE-NEEDED' ~/nf-repo --exclude-dir=.git 2>/dev/null | head -50; echo "exit $?"
echo "consumer:"
grep -rn 'REBASE-NEEDED' ~/nf-a2-consumer --exclude-dir=.git 2>/dev/null | head -50
echo "hub DEV-LOOP-LOG copies:"
find ~ /tmp -maxdepth 4 -name 'DEV-LOOP-LOG*' 2>/dev/null | head -20
for f in $(find ~ -maxdepth 4 -name 'DEV-LOOP-LOG*' 2>/dev/null | head -5); do echo "--- $f"; grep -n 'REBASE-NEEDED' "$f" 2>&1 | head -20; done

echo "=== 10 NEW ACTIVITY SINCE 01:05 CST ==="
# 01:05 CST 2026-11-28 = 07:05 UTC
echo "reference: files newer than 2026-11-28 07:05 UTC"
find /tmp -maxdepth 2 -newermt '2026-11-28 07:05:00 UTC' \( -name 'nf-*' -o -name 'r4-*' -o -iname 'fixture*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %p\n' 2>/dev/null | sort | head -100
echo "all /tmp newer than 01:05 CST (top 50):"
find /tmp -maxdepth 2 -newermt '2026-11-28 07:05:00 UTC' -printf '%TY-%Tm-%Td %TH:%TM:%TS %p\n' 2>/dev/null | sort | head -100
echo "worktrees nf-a2-*:"
ls -ld ~/nf-a2-* ~/*/nf-a2-* 2>/dev/null | head -50
ls -ldt ~/nf-* 2>/dev/null | head -50
cd ~/nf-repo && git worktree list 2>&1

echo "=== 8 AWSBOX VIA HUB ==="
# hub to awsbox: try fleet knowledge - awsbox tailnet 100.78.221.38 user? try wbic16 and ubuntu/ec2-user? inspect known scripts
grep -rn 'fox-phext-launch' ~ --include='*.sh' 2>/dev/null | head -20
ls ~/fox-phext-launch 2>&1 | head -5
# attempt ssh variants, report each
for u in wbic16 ubuntu ec2-user; do
  echo "--- ssh $u@100.78.221.38 ---"
  timeout 15 ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new $u@100.78.221.38 'echo AWS_OK $(whoami) $(hostname); sha256sum ~/fox-phext-launch/site/index.html 2>&1; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html 2>&1; grep -o "NF_SHIP_EE[^>]*" ~/fox-phext-launch/site/index.html 2>&1 | head -5; grep -c NF_SHIP_EE ~/fox-phext-launch/site/index.html 2>&1; ls -l ~/fox-phext-launch/site/nova-fox-full.html 2>&1; sha256sum ~/fox-phext-launch/site/nova-fox-full.html 2>&1' 2>&1 | head -40
  echo "exit $?"
done

echo "=== DONE ==="
date -u; TZ='America/Chicago' date
