#!/bin/bash
# Read-only verifier EE1271 part2 - lean final-tips recheck. Hub-side via fleet-ssh.sh only.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
CUT='2026-11-28 10:05:43 UTC'
echo "=== P2 SNAPSHOT START ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW=$EE"
echo "load_start:"; cat /proc/loadavg
echo "=== P2 EXO / TIPS ==="
cd ~/nf-repo || echo ERROR_NO_NF_REPO
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1
echo "HEAD=$(git rev-parse HEAD) status:"; git status --porcelain | head -20
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do
  echo "BRANCH $b tip=$(git rev-parse $b) short=$(git rev-parse --short $b)"
  git log -1 --format='commit_time %ci %H %s' "$b" | head -c 300; echo
done
echo "--- commits since cutoff all branches ---"
git log --all --since='2026-11-28 10:05:43 UTC' --format='%H %ci %d %s' | head -60; echo "since_done"
echo "=== P2 REBASE-NEEDED ==="
grep -rn 'REBASE-NEEDED' ~/nf-repo ~/nf-a2-* --exclude-dir=.git 2>/dev/null | head -20; echo "REBASE_DONE empty=zero"
echo "=== P2 WORKTREES ==="
for d in ~/nf-repo ~/nf-a2-* ~/nf-a2-consumer; do if [ -d "$d" ]; then echo "WT $d HEAD=$(git -C $d rev-parse HEAD 2>&1) branch=$(git -C $d branch --show-current 2>&1)"; git -C "$d" status --porcelain 2>&1 | head -20; echo "wt_end $d"; fi; done
echo "=== P2 JENKINS ==="
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>&1)"
ls "$JDIR/builds" | sort -n | tail -5
for n in 39 40 41; do if [ -d "$JDIR/builds/$n" ]; then echo "BUILD${n}_EXISTS"; grep -oE '<(building|result|duration|timestamp)>[^<]*</[^>]+>' "$JDIR/builds/$n/build.xml" | head -6; stat -c '%y %n' "$JDIR/builds/$n/build.xml"; if [ -f "$JDIR/builds/$n/log" ]; then grep -inE 'passed|failed' "$JDIR/builds/$n/log" | tail -5; grep -E 'FAIL' "$JDIR/builds/$n/log" | head -20; fi; else echo "BUILD${n}_ABSENT"; fi; done
for n in 40 41; do if [ -d /tmp/nf-e2e-$n ]; then echo "tmp_nf_e2e_$n EXISTS"; ls -l /tmp/nf-e2e-$n/; grep -inE 'passed|failed' /tmp/nf-e2e-$n/e2e.log 2>&1 | tail -5; grep -E 'FAIL' /tmp/nf-e2e-$n/e2e.log 2>&1 | head -20; else echo "tmp_nf_e2e_$n ABSENT"; fi; done
echo "=== P2 CONSUMER DEMO69 ==="
echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD) branch=$(git -C ~/nf-a2-consumer branch --show-current)"
git -C ~/nf-a2-consumer status --porcelain | head -20
p=~/nf-a2-consumer/builds/demo69/index.html
sha256sum "$p"; stat -c '%s %y %n' "$p"; grep -o 'NF_SHIP_EE:[0-9]*' "$p" | sort | uniq -c
echo "demo69_files_newer_than_cutoff:"; find ~/nf-a2-consumer/builds/demo69 -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | head -40; echo "demo69_newer_done"
echo "=== P2 AWSBOX ==="
timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %y %n" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -20
echo "=== P2 FIXTURE / GROK LEAN ==="
ps aux | grep -E 'fv-run|fv-f[0-9]' | grep -v grep | head -10; echo "ps_fv_done empty=no_live"
grep -rn -E 'PASS ::|FAIL ::|RESULT|ALL-PASS|FAILURES=' ~/fv-* 2>/dev/null | head -20; echo "fv_verdict_done"
grep -rln "Packet 4" /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox 2>/dev/null | head -10; echo "packet4_done empty=zero"
for d in /chat/penelope/inbox /chat/grok/inbox /chat/grok/outbox; do echo "DIR $d newer:"; find "$d" -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort; echo "newer_end $d"; done
echo "=== P2 SNAPSHOT END ==="
NOW2=$(date +%s); EE2=$(( (NOW2 - 1795327200)/420 + 1 ))
echo "now_unix_end=$NOW2 now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW_END=$EE2"
echo "load_end:"; cat /proc/loadavg
echo "=== DONE ==="
