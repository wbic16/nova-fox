#!/bin/bash
set +e
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "untracked_count=$(git status --porcelain | grep -c '^??')"
git status --porcelain | head -20
echo "--- log -3 ---"
git log --oneline -3
echo "--- builds/demo list ---"
ls -d builds/demo* 2>/dev/null | sort -V
echo "highest_demo_builds=$(ls -d builds/demo* 2>/dev/null | sed 's/.*demo//' | grep -E '^[0-9]+$' | sort -n | tail -1)"
echo "--- fleet-wide demo trees ---"
find ~/nf-repo ~/nf-* -maxdepth 3 -type d -name 'demo[0-9]*' 2>/dev/null | sort -V
echo "fleet_highest_demo=$(find ~/nf-repo ~/nf-* -maxdepth 3 -type d -name 'demo[0-9]*' 2>/dev/null | sed 's/.*demo//' | grep -E '^[0-9]+$' | sort -n | tail -1)"
echo "--- REBASE-NEEDED counts ---"
echo "scope_nfrepo_toplevel:"
for f in ~/nf-repo/*.md; do [ -e "$f" ] && echo "$f: $(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null)"; done
echo "total_nfrepo_toplevel=$(grep -h 'REBASE-NEEDED' ~/nf-repo/*.md 2>/dev/null | wc -l)"
echo "scope_hub_home:"
for f in ~/*.md; do [ -e "$f" ] && echo "$f: $(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null)"; done
echo "total_hub_home=$(grep -h 'REBASE-NEEDED' ~/*.md 2>/dev/null | wc -l)"
echo "scope_docs:"
for f in ~/nf-repo/docs/*.md; do [ -e "$f" ] && echo "$f: $(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null)"; done
echo "total_docs=$(grep -h 'REBASE-NEEDED' ~/nf-repo/docs/*.md 2>/dev/null | wc -l)"
echo "--- Jenkins on-disk ---"
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>/dev/null)"
  echo "build_dirs:"; ls "$JDIR/builds" 2>/dev/null | sort -n | tail -10
  LAST=$(ls "$JDIR/builds" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1)
  PREV=$(ls "$JDIR/builds" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -2 | head -1)
  echo "last_build=$LAST prev_build=$PREV"
  for B in $LAST $PREV; do
    echo "=== build $B ==="
    if [ -f "$JDIR/builds/$B/build.xml" ]; then grep -o '<result>[^<]*</result>' "$JDIR/builds/$B/build.xml" | head -1; grep -o '<number>[^<]*</number>' "$JDIR/builds/$B/build.xml" | head -1; fi
    LOG="$JDIR/builds/$B/log"
    if [ -f "$LOG" ]; then
      echo "log_bytes=$(wc -c < "$LOG") log_lines=$(wc -l < "$LOG")"
      echo "counts_retry=$(grep -ci 'retry' "$LOG") counts_timeout=$(grep -ci 'timeout\|timed out' "$LOG") counts_waitFor=$(grep -ci 'waitFor' "$LOG") counts_exhaust=$(grep -ci 'exhaust' "$LOG") counts_crossHome=$(grep -ci 'crossHome' "$LOG") counts_flake=$(grep -ci 'flake\|flaky' "$LOG")"
      echo "--- matching lines (with line numbers) ---"
      grep -n -i 'retry\|timeout\|timed out\|waitFor\|exhaust\|crossHome\|flake\|flaky' "$LOG" | head -120
    else echo "NO_LOG_FILE for $B"; ls -la "$JDIR/builds/$B" 2>&1 | head -20; fi
  done
else
  echo "JENKINS_JOB_DIR_NOT_FOUND"; ls -ld /var/lib/jenkins /var/lib/jenkins/jobs 2>&1 | head
fi
echo "=== HARVEST DONE ==="
