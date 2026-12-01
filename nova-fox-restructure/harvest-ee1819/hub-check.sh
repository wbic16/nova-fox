#!/bin/bash
set +e
echo "date=$(date -Is)"
NOW=$(date +%s); echo "EE=$(( (NOW - 1795327200) / 420 + 1 ))"; echo "now_unix=$NOW"
cd ~/nf-repo || { echo "ERROR cd failed"; exit 1; }
echo "pwd=$(pwd)"
echo "=== REBASE-NEEDED top-level *.md ==="; ls *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null; echo "total_occurrences=$(grep -o "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "=== EXO HEAD (no fetch; ls-remote + rev-parse only) ==="
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"; echo "lsremote_exo=$(git ls-remote origin exo 2>&1)"; echo "head=$(git rev-parse HEAD 2>&1)"; echo "head_subject_exo=$(git log -1 --format=%s origin/exo 2>&1)"
echo "expected_24dca11_is_ancestor_rc:"; git merge-base --is-ancestor 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a origin/exo; echo rc=$?
echo "rev_list_expected_to_exo=$(git rev-list --count 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a..origin/exo 2>&1)"
echo "is_origin_exo_equal_expected:"; if [ "$(git rev-parse origin/exo)" = "24dca1131a9d5bd3e2c20f4f1baca209def8ec7a" ]; then echo yes; else echo no; fi
echo "=== MR QUEUE ==="; grep -l "MERGE REQUEST" *.md 2>/dev/null || echo "no_top_level_md_with_MERGE_REQUEST"
echo "=== END ==="
