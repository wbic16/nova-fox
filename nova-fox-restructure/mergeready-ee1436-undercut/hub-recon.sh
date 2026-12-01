#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== pwd / branch ==="
pwd
git rev-parse --abbrev-ref HEAD
echo "=== git fetch origin exo ==="
git fetch origin exo
echo "fetch_exit=$?"
echo "=== HEAD ==="
git rev-parse HEAD
git log -1 --oneline HEAD
echo "=== origin/exo ==="
git rev-parse origin/exo
echo "=== git ls-remote origin exo ==="
git ls-remote origin exo
echo "=== tracked dirty count ==="
git status --porcelain --untracked-files=no | wc -l
echo "--- tracked status (full) ---"
git status --porcelain --untracked-files=no
echo "--- untracked count (for context) ---"
git status --porcelain | wc -l
git status --porcelain | head -50
echo "=== ancestor checks for d941342 ==="
git merge-base --is-ancestor d941342774b2769d79ab49fb76e247370370e5e8 HEAD; echo "is_ancestor_d941342_of_HEAD_exit=$?"
if [ "$(git rev-parse HEAD)" = "d941342774b2769d79ab49fb76e247370370e5e8" ]; then echo "d941342_eq_HEAD=yes"; else echo "d941342_eq_HEAD=no"; fi
git merge-base --is-ancestor d115c749dc85e56f16daef5686350e7c5c9846c1 HEAD; echo "is_ancestor_d115c74_of_HEAD_exit=$?"
echo "=== git log --oneline d941342..HEAD ==="
git log --oneline d941342774b2769d79ab49fb76e247370370e5e8..HEAD
echo "log_exit=$? count:"
git log --oneline d941342774b2769d79ab49fb76e247370370e5e8..HEAD | wc -l
echo "=== intervening commits with files touched (name-status) ==="
git log --name-status --format='COMMIT %H %s' d941342774b2769d79ab49fb76e247370370e5e8..HEAD
echo "=== intervening commits stat ==="
git log --stat --format='COMMIT %H %s' d941342774b2769d79ab49fb76e247370370e5e8..HEAD
echo "=== any intervening touch of builds/demo85 or world.js/game3.js/test3.mjs (any tree) ==="
git log --name-only --format='COMMIT %H' d941342774b2769d79ab49fb76e247370370e5e8..HEAD | grep -E 'builds/demo85|world\.js|game3\.js|test3\.mjs' | sort | uniq -c
echo "(end grep)"
echo "=== REBASE-NEEDED grep in top-level *.md ==="
ls -1 *.md
for f in *.md; do printf '%s: ' "$f"; grep -c 'REBASE-NEEDED' "$f"; done
echo "total:"
grep -c 'REBASE-NEEDED' *.md | awk -F: '{s+=$2} END{print s}'
grep -n 'REBASE-NEEDED' *.md
echo "grep_exit=$?"
echo "=== recent log HEAD (last 15) ==="
git log --oneline -15 HEAD
