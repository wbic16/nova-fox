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
echo "--- log -4 ---"
git log --oneline -4
echo "--- worktrees (git) ---"
git worktree list 2>&1
echo "--- ~/nf-* dirs with HEADs ---"
for d in ~/nf-*; do
  [ -d "$d" ] || continue
  if [ -d "$d/.git" ] || [ -f "$d/.git" ]; then
    echo "$d head=$(git -C "$d" rev-parse HEAD 2>/dev/null) branch=$(git -C "$d" rev-parse --abbrev-ref HEAD 2>/dev/null)"
  else
    echo "$d (no .git)"
  fi
done
echo "--- REBASE-NEEDED counts ---"
echo "nf-repo top-level *.md:"
grep -c "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null; echo "grep_exit=$?"
echo "nf-repo top-level *.md total:"
grep -h "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | wc -l
echo "hub home *.md total:"
grep -h "REBASE-NEEDED" ~/*.md 2>/dev/null | wc -l
grep -c "REBASE-NEEDED" ~/*.md 2>/dev/null | head -60
echo "builds/demo77 *.md total:"
grep -h "REBASE-NEEDED" ~/nf-repo/builds/demo77/*.md 2>/dev/null | wc -l
echo "--- Jenkins on-disk ---"
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -d "$JDIR" ]; then
  echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber 2>/dev/null)"
  ls "$JDIR/builds" 2>/dev/null | sort -n | tail -5
  LAST=$(ls "$JDIR/builds" 2>/dev/null | sort -n | tail -1)
  echo "last_build_dir=$LAST"
  if [ -n "$LAST" ] && [ -f "$JDIR/builds/$LAST/build.xml" ]; then
    grep -o '<result>[^<]*</result>' "$JDIR/builds/$LAST/build.xml" | head -1
    grep -o '<number>[^<]*</number>' "$JDIR/builds/$LAST/build.xml" | head -1
    grep -o '<duration>[^<]*</duration>' "$JDIR/builds/$LAST/build.xml" | head -1
  fi
else
  echo "JENKINS_JOB_DIR_NOT_FOUND"
  ls -ld /var/lib/jenkins /var/lib/jenkins/jobs 2>&1 | head
fi
echo "--- Jenkins REST unauthenticated probe (no token read) ---"
curl -s -o /tmp/japi-probe.json -w "http=%{http_code} bytes=%{size_download}\n" --max-time 10 "http://100.88.154.1:8080/job/nova-fox-e2e/api/json?tree=lastBuild[number,result]" 2>&1
head -c 300 /tmp/japi-probe.json 2>/dev/null; echo
echo "=== HARVEST RECON DONE ==="
