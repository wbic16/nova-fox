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
git fetch origin 2>&1 | tail -3
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "lsremote_exo=$(git ls-remote origin exo 2>&1)"
echo "head=$(git rev-parse HEAD 2>&1)"
echo "head_subject=$(git log -1 --format=%s origin/exo 2>&1)"
echo "previous_head_341ed595_is_ancestor=$(git merge-base --is-ancestor 341ed59537f0b131556f312548b47e42ff12cdde origin/exo 2>&1; echo rc=$?)"
echo "rev_list_prev_to_exo=$(git rev-list --count 341ed59537f0b131556f312548b47e42ff12cdde..origin/exo 2>&1)"
echo "=== MR QUEUE hub-side checkable ==="
echo "note: MR queue lives in DEV-LOOP-LOG.md (design/log state, not in nf-repo); hub-side git state only shows exo head above"
grep -l "MERGE REQUEST" *.md 2>/dev/null || echo "no_top_level_md_with_MERGE_REQUEST"
