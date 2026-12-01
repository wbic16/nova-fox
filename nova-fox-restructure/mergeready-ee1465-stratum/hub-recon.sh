#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== pwd / branch ==="
pwd
git rev-parse --abbrev-ref HEAD
echo "=== git fetch origin exo ==="
git fetch origin exo
echo "fetch_exit=$?"
echo "=== git fetch --all (pattern) ==="
git fetch --all
echo "fetch_all_exit=$?"
echo "=== HEAD ==="
git rev-parse HEAD
git log -1 --format='%H %s %ci' HEAD
echo "=== origin/exo ==="
git rev-parse origin/exo
echo "=== git ls-remote origin exo ==="
git ls-remote origin exo
echo "=== expected checks ==="
EXP=613185187a4939273710bc6f79c08d1fd0461ac8
if [ "$(git rev-parse HEAD)" = "$EXP" ]; then echo "HEAD_eq_expected_6131851=yes"; else echo "HEAD_eq_expected_6131851=no"; fi
if [ "$(git rev-parse origin/exo)" = "$EXP" ]; then echo "origin_exo_eq_expected=yes"; else echo "origin_exo_eq_expected=no"; fi
echo "=== tracked dirty count ==="
git status --porcelain --untracked-files=no | wc -l
echo "--- tracked status (full) ---"
git status --porcelain --untracked-files=no
echo "--- untracked count (for context) ---"
git status --porcelain | wc -l
git status --porcelain | head -50
echo "=== log range / ancestors ==="
git log --oneline -12 HEAD
echo "--- parents of HEAD ---"
git log -1 --format='%H parents:%P %s' HEAD
echo "--- commits b313975..6131851 ---"
git log --oneline b31397578673e0af4bd6ffa24adb063d79b65166..613185187a4939273710bc6f79c08d1fd0461ac8
git merge-base --is-ancestor 613185187a4939273710bc6f79c08d1fd0461ac8 HEAD; echo "is_ancestor_6131851_of_HEAD_exit=$?"
git merge-base --is-ancestor 6773936c9993aa0fd20a829902d5bd49bed18098 HEAD; echo "is_ancestor_6773936_of_HEAD_exit=$?"
git merge-base --is-ancestor b31397578673e0af4bd6ffa24adb063d79b65166 HEAD; echo "is_ancestor_b313975_of_HEAD_exit=$?"
echo "=== REBASE-NEEDED grep in top-level *.md ==="
ls -1 *.md
for f in *.md; do printf '%s: ' "$f"; grep -c 'REBASE-NEEDED' "$f"; done
echo "total:"
grep -c 'REBASE-NEEDED' *.md | awk -F: '{s+=$2} END{print s}'
grep -n 'REBASE-NEEDED' *.md
echo "grep_exit=$?"
