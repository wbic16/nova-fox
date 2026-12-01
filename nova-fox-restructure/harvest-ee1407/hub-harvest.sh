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
echo "--- builds/demo* list ---"
ls -d builds/demo* 2>/dev/null | sort -V
echo "--- next free demo number ---"
ls -d builds/demo* 2>/dev/null | sed 's/.*demo//' | sort -n | tail -1
echo "--- REBASE-NEEDED counts ---"
echo "nf-repo top-level *.md:"
grep -c "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null; echo "grep_exit=$?"
echo "nf-repo top-level *.md total:"
grep -h "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | wc -l
echo "hub home *.md total:"
grep -h "REBASE-NEEDED" ~/*.md 2>/dev/null | wc -l
echo "builds/demo80 *.md total:"
grep -h "REBASE-NEEDED" ~/nf-repo/builds/demo80/*.md 2>/dev/null | wc -l
echo "docs *.md total:"
grep -h "REBASE-NEEDED" ~/nf-repo/docs/*.md 2>/dev/null | wc -l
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
echo "=== HARVEST RECON DONE ==="
