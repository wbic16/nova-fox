#!/bin/bash
echo "=== EE1291 HUB CHECK START ==="
date -u; date
python3 -c "import time; now=int(time.time()); print('EE_NOW', (now-1795327200)//420+1, now)" 2>/dev/null || echo "EE calc python failed"
echo "--- load start ---"
uptime; cat /proc/loadavg
echo "--- ps nf-gfix start ---"
ps aux | grep -i nf-gfix | grep -v grep || echo "no nf-gfix processes"
ps aux | grep -E 'nf-repo|nova-fox|demo71' | grep -v grep || echo "no other nf processes"

echo "=== 1 nf-repo ==="
cd ~/nf-repo 2>/dev/null || echo "MISSING nf-repo"
pwd
git fetch origin exo 2>&1 || echo "fetch failed"
echo "origin/exo:"
git rev-parse origin/exo 2>&1
echo "HEAD:"
git rev-parse HEAD 2>&1
git branch --show-current 2>&1
git status --porcelain 2>&1 | head -100
echo "status done"
git log --oneline -3 2>&1

echo "=== 2 nf-gfix ==="
cd ~/nf-gfix 2>/dev/null || echo "MISSING nf-gfix"
pwd
git branch --show-current 2>&1
git rev-parse HEAD 2>&1
echo "log since d53e173:"
git log --oneline d53e173396cc6e6ceeef0067864e542b9bd6d612..HEAD 2>&1
echo "log full -5 with time:"
git log -5 --format="%H %ci %s" 2>&1
echo "status porcelain:"
git status --porcelain 2>&1
echo "diff stat:"
git diff --stat 2>&1
echo "diff stat HEAD:"
git diff HEAD --stat 2>&1

echo "=== 3 ladder fix ==="
F=builds/demo71/cdp_test3.mjs
if [ -f "$F" ]; then
  grep -c ladderBase "$F" 2>&1 || true
  grep -n ladderBase "$F" 2>&1 || true
  grep -n "credits === 10" "$F" 2>&1 || true
  grep -n "credits === 5" "$F" 2>&1 || true
  grep -n "credits" "$F" 2>&1 | head -60
else echo "missing $F"; ls builds/demo71/ 2>&1 | head; fi

echo "=== 4 g13 ==="
echo "is 4e0633d ancestor of gfix HEAD?"
git merge-base --is-ancestor 4e0633d0d97b057091e473e9c670e4cc87b015d5 HEAD 2>&1; echo "ancestor_exit=$?"
cd ~/nf-g13 2>/dev/null || echo "MISSING nf-g13"
if [ -d ~/nf-g13 ]; then pwd; git branch --show-current 2>&1; git rev-parse HEAD 2>&1; git status --porcelain 2>&1 | head -50; git log --oneline -3 2>&1; fi

echo "=== 5 Jenkins on-disk ==="
# find jenkins home guesses without credentials
for J in ~/.jenkins /var/lib/jenkins /opt/jenkins /home/wbic16/jenkins ~/jenkins; do if [ -d "$J" ]; then echo "JENKINS_CANDIDATE $J"; ls "$J/jobs" 2>&1 | head -20; fi; done
find ~ -maxdepth 4 -type d -name "nova-fox-e2e" 2>/dev/null | head
# broader locate via ls known paths
ls -d /var/lib/jenkins/jobs/nova-fox-e2e 2>/dev/null || echo "no /var/lib/jenkins/jobs/nova-fox-e2e"
JOBDIR=$(find / -maxdepth 6 -type d -name "nova-fox-e2e" 2>/dev/null | head -1)
echo "JOBDIR=$JOBDIR"
if [ -n "$JOBDIR" ]; then
  cat "$JOBDIR/nextBuildNumber" 2>&1
  ls "$JOBDIR/builds" 2>&1 | tail -20
  for N in 43 44; do echo "--- build $N ---"; if [ -d "$JOBDIR/builds/$N" ]; then ls -l "$JOBDIR/builds/$N" 2>&1; cat "$JOBDIR/builds/$N/build.xml" 2>&1 | grep -E "<result>|<building>|<duration>|<timestamp>" | head -20; grep -a -E "257|FAILURE|SUCCESS|tests|fail" "$JOBDIR/builds/$N/log" 2>/dev/null | tail -40; else echo "build $N dir missing"; fi; done
  echo "running check:"
  ls "$JOBDIR/builds" 2>/dev/null | while read b; do if [ -f "$JOBDIR/builds/$b/build.xml" ]; then if grep -q "<building>true" "$JOBDIR/builds/$b/build.xml" 2>/dev/null; then echo "RUNNING $b"; fi; fi; done; echo "running scan done"
fi

echo "=== 6 REBASE-NEEDED grep ==="
for D in ~/nf-repo ~/nf-gfix ~/nf-g13; do if [ -d "$D" ]; then echo "DIR $D"; grep -r --include="*.md" -c "REBASE-NEEDED" "$D" 2>/dev/null | grep -v ":0$" || echo "count 0 in md"; grep -r "REBASE-NEEDED" "$D" --exclude-dir=.git 2>/dev/null | head -20; echo "grep_exit done $D"; fi; done
ls ~/nf-g* -d 2>/dev/null
for D in ~/nf-g*; do if [ -d "$D" ]; then echo "WORKTREE $D"; grep -r "REBASE-NEEDED" "$D" --exclude-dir=.git 2>/dev/null | wc -l; fi; done
echo "hub home md:"
grep -l "REBASE-NEEDED" ~/*.md 2>/dev/null || echo "none in ~/ *.md"
grep -c "REBASE-NEEDED" ~/*.md 2>/dev/null || echo "grep home md done"

echo "=== 7 Grok mail ==="
echo "newer than 2026-11-28 12:24:00 UTC"
for D in /chat/grok/inbox /chat/grok/outbox /chat/penelope/inbox; do echo "DIR $D"; if [ -d "$D" ]; then find "$D" -type f -newermt "2026-11-28 12:24:00 UTC" -printf "%T@ %Tc %p\n" 2>&1 | sort; ls -lt "$D" 2>&1 | head -20; else echo "missing $D"; ls -ld /chat /chat/grok 2>&1 | head; fi; done
echo "grok playtest search filenames:"
find /chat -type f -newermt "2026-11-28 12:24:00 UTC" 2>/dev/null | head -50

echo "=== 8 awsbox staging via hub route ==="
# hub to awsbox ssh - try fleet style: hub has key? Use ssh wbic16@100.78.221.38 with BatchMode
ssh -o BatchMode=yes -o ConnectTimeout=20 wbic16@100.78.221.38 "sha256sum ~/fox-phext-launch/site/index.html; wc -c ~/fox-phext-launch/site/index.html; grep -c NF_SHIP_EE ~/fox-phext-launch/site/index.html; grep -o NF_SHIP_EE[^<]* ~/fox-phext-launch/site/index.html | head" 2>&1 || echo "awsbox ssh failed above"

echo "=== 9 demo71 / demo69 ==="
cd ~/nf-gfix 2>/dev/null
if [ -f builds/demo71/index.html ]; then sha256sum builds/demo71/index.html; wc -c builds/demo71/index.html; grep -c NF_SHIP_EE builds/demo71/index.html 2>&1; grep -o "NF_SHIP_EE[^<]*" builds/demo71/index.html 2>&1 | head; fi
echo "demo69 search:"
find ~/nf-gfix ~/nf-repo -path "*demo69/index.html" 2>/dev/null | head
for P in builds/demo69/index.html ../nf-repo/builds/demo69/index.html; do if [ -f "$P" ]; then echo "$P"; sha256sum "$P"; fi; done
# also in nf-repo
cd ~/nf-repo 2>/dev/null && if [ -f builds/demo69/index.html ]; then sha256sum builds/demo69/index.html; fi
cd ~/nf-gfix 2>/dev/null && ls builds/ 2>&1 | head -30

echo "=== 10 load end ==="
uptime; cat /proc/loadavg
ps aux | grep -i nf-gfix | grep -v grep || echo "no nf-gfix processes end"
date -u
python3 -c "import time; now=int(time.time()); print('EE_NOW_END', (now-1795327200)//420+1, now)" 2>/dev/null
echo "=== EE1291 HUB CHECK END ==="
