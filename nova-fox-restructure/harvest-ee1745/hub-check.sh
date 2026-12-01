#!/bin/bash
set +e
echo "date=$(date -Is)"
NOW=$(date +%s); echo "EE=$(( (NOW - 1795327200) / 420 + 1 ))"
cd ~/nf-repo || { echo "ERROR: cd ~/nf-repo failed"; exit 1; }
echo "pwd=$(pwd)"
echo "=== REBASE-NEEDED top-level *.md ==="
ls *.md 2>/dev/null
echo "per_file:"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "total_occurrences=$(grep -o "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "total_lines=$(grep "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "=== EXO HEAD ==="
git fetch origin 2>&1 | tail -5
echo "fetch_rc=$?"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "lsremote_exo=$(git ls-remote origin exo 2>&1)"
echo "head=$(git rev-parse HEAD 2>&1)"
echo "head_subject=$(git log -1 --format=%s origin/exo 2>&1)"
echo "stamp_bc23c7f_is_ancestor=$(git merge-base --is-ancestor bc23c7f4084f6b8337b18ef0a492a20492f23f92 origin/exo 2>&1; echo rc=$?)"
echo "rev_list_stamp_to_exo=$(git rev-list --count bc23c7f4084f6b8337b18ef0a492a20492f23f92..origin/exo 2>&1)"
echo "log_stamp_to_exo:"
git log --oneline bc23c7f4084f6b8337b18ef0a492a20492f23f92..origin/exo 2>&1 | head -20
echo "=== MR QUEUE hub-side ==="
grep -l "MERGE REQUEST" *.md 2>/dev/null || echo "no_top_level_md_with_MERGE_REQUEST"
