#!/bin/bash
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
CUT='2026-11-28 10:02:49 UTC'
echo "=== PART2 START ==="
NOW=$(date +%s); echo "EE_NOW=$(( (NOW - 1795327200)/420 + 1 )) now_unix=$NOW now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
echo "load_start:"; cat /proc/loadavg
cd ~/nf-repo 2>&1
echo "ls_remote_exo:"; git ls-remote origin exo 2>&1
echo "repo_HEAD=$(git rev-parse HEAD 2>&1)"; git status --porcelain 2>&1 | head
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do echo "BRANCH $b short=$(git rev-parse --short $b 2>&1) full=$(git rev-parse $b 2>&1)"; git log -1 --format='%ci %s' "$b" 2>&1 | head -c 250; echo; done
echo "--- commits since cutoff all branches ---"; git log --all --since='2026-11-28 10:02:49 UTC' --format='%H %ci %d %s' 2>&1 | head -c 3000; echo; echo "since_done"
for d in ~/nf-a2-grav ~/nf-a2-load ~/nf-a2-skysso; do echo "WT $d HEAD=$(git -C $d rev-parse HEAD 2>&1)"; git -C "$d" status --porcelain 2>&1 | head -20; echo "wt_end $d"; done
echo "--- grav/load test log tallies ---"
for f in /tmp/gravfix-headtest.log /tmp/gravfix-oldtest.log /tmp/a2gravfix-smoke.log /tmp/a2gravfix-test.log /tmp/skyfix-test.log; do if [ -f "$f" ]; then echo "LOG $f:"; stat -c '%s %y %n' "$f"; grep -E 'passed|failed' "$f" 2>&1 | tail -3; tail -3 "$f" 2>&1; echo "log_end $f"; else echo "LOG $f ABSENT"; fi; done
echo "--- fv live + verdict recheck ---"; ps aux 2>&1 | grep -E 'fv-run|fv-f[0-9]' | grep -v grep | head; echo "ps_fv_done empty=no_live"
grep -rn -E 'PASS ::|FAIL ::' ~/fv-* 2>/dev/null | head; echo "fv_passfail_done only_emitter_lines_if_any"
echo "--- jenkins recheck ---"; echo "nextBuildNumber=$(cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>&1)"; if [ -d /var/lib/jenkins/jobs/nova-fox-e2e/builds/40 ]; then echo BUILD40_EXISTS; else echo BUILD40_ABSENT; fi; if [ -d /tmp/nf-e2e-40 ]; then echo TMP40_EXISTS; else echo TMP40_ABSENT; fi
echo "--- consumer recheck ---"; echo "consumer_HEAD=$(git -C ~/nf-a2-consumer rev-parse HEAD 2>&1)"; git -C ~/nf-a2-consumer status --porcelain 2>&1 | head; sha256sum ~/nf-a2-consumer/builds/demo69/index.html 2>&1; stat -c '%s %y %n' ~/nf-a2-consumer/builds/demo69/index.html 2>&1; grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-a2-consumer/builds/demo69/index.html 2>&1 | sort | uniq -c
echo "--- awsbox recheck ---"; timeout 25 ssh </dev/null -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | grep -v cargo | head
echo "=== FINAL ==="; NOW2=$(date +%s); echo "EE_NOW_END=$(( (NOW2 - 1795327200)/420 + 1 )) now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; cat /proc/loadavg
echo "=== DONE PART2 ==="
