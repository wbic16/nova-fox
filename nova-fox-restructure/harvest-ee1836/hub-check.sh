#!/bin/bash
set +e
cd ~/nf-repo || { echo "NO_REPO"; exit 1; }
echo "PWD=$(pwd)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "lsremote_exo=$(git ls-remote origin exo 2>&1)"
echo "head=$(git rev-parse HEAD 2>&1)"
echo "branch=$(git rev-parse --abbrev-ref HEAD 2>&1)"
c=$(grep -l 'REBASE-NEEDED' *.md 2>/dev/null | wc -l); echo "files_with_REBASE_NEEDED=$c"
echo "rebase_needed_occurrences=$(grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l)"
grep -H 'REBASE-NEEDED' *.md 2>/dev/null | head -20
