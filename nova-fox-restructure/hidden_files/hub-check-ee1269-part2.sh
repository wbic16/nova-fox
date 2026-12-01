#!/bin/bash
set +e
CUT='2026-11-28 09:57:42 UTC'
echo "=== PART2 START ==="
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') now_utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z')"
NOW=$(date +%s); echo "EE_NOW=$(( (NOW - 1795327200)/420 + 1 )) now_unix=$NOW"
echo "load_start:"; cat /proc/loadavg
echo "=== BRANCH TIPS RECHECK ==="
cd ~/nf-repo 2>&1
git ls-remote origin exo 2>&1; echo "repo_HEAD=$(git rev-parse HEAD 2>&1)"
for b in a2-move a2-load a2-portal a2-grav a2-monster a2-carve a2-skysso a2-dial a2-polish a2-narr a2-harness; do echo "BRANCH $b tip=$(git rev-parse --short $b 2>&1)"; git log -1 --format='%ci %H %s' "$b" 2>&1 | head -c 300; echo; done
echo "--- commits since cutoff all branches ---"; git log --all --since='2026-11-28 09:57:42 UTC' --format='%H %ci %d %s' 2>&1 | head -40; echo "since_done empty=zero"
echo "--- worktree HEAD/status recheck ---"
for d in ~/nf-a2-grav ~/nf-a2-load ~/nf-a2-skysso ~/nf-a2-harness ~/nf-a2-consumer; do echo "WT $d HEAD=$(git -C $d rev-parse HEAD 2>&1) branch=$(git -C $d branch --show-current 2>&1)"; git -C "$d" status --short 2>&1 | head -20; echo "wt_end $d"; git -C "$d" log --oneline -3 2>&1; done
echo "=== SKYFIX COMMIT SCRIPT ==="; cat ~/a2skyfix-commit.sh 2>&1; echo "skyfix_commit_end"
echo "=== TEST LOGS SINCE CUTOFF ==="
for f in /tmp/skyfix-test.log /tmp/a2gravfix-test.log /tmp/a2gravfix-build.log /tmp/narrtree-test.log /tmp/polish-test.log /tmp/mon-test.log /tmp/skyfix-pinrun.log; do if [ -f "$f" ]; then echo "LOG $f:"; stat -c '%s %y %n' "$f" 2>&1; tail -5 "$f" 2>&1; grep -cE '^FAIL|FAIL ' "$f" 2>&1; grep -E 'passed|failed|PASS ::|FAIL ::|RESULT' "$f" 2>&1 | tail -10; echo "log_end $f"; else echo "LOG $f ABSENT"; fi; done
echo "--- home files newer cutoff now ---"; find ~ -maxdepth 1 -type f -newermt "$CUT" -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n' 2>/dev/null | sort | tail -60; echo "home1_newer_done"
echo "--- fv live + verdict recheck ---"; ps aux 2>&1 | grep -E 'fv-run|fv-f[0-9]' | grep -v grep | head; echo "ps_fv_done empty=no_live"; grep -rn -E 'PASS ::|FAIL ::' ~/fv-* 2>/dev/null | head; echo "fv_passfail_done empty=zero"
echo "--- jenkins recheck ---"; cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>&1; if [ -d /var/lib/jenkins/jobs/nova-fox-e2e/builds/40 ]; then echo BUILD40_EXISTS; else echo BUILD40_ABSENT; fi
echo "=== FINAL ==="; NOW2=$(date +%s); echo "EE_NOW_END=$(( (NOW2 - 1795327200)/420 + 1 )) now_cst_end=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"; cat /proc/loadavg
echo "=== DONE PART2 ==="
