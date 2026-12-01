#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== git branch -a ==="
git branch -a
echo "=== git ls-remote origin (all) ==="
git ls-remote origin
echo "=== git worktree list ==="
git worktree list
echo "=== ~/nf-* dirs ==="
ls -ld ~/nf-* 2>&1
for d in ~/nf-*; do echo "--- $d ---"; if [ -e "$d/.git" ]; then git -C "$d" rev-parse --abbrev-ref HEAD 2>&1; git -C "$d" rev-parse HEAD 2>&1; echo "tracked dirty:"; git -C "$d" status --porcelain --untracked-files=no 2>&1 | head -20; TIP=$(git -C "$d" rev-parse HEAD 2>/dev/null); echo "tip=$TIP"; git merge-base --is-ancestor "$TIP" origin/exo 2>/dev/null; echo "tip_is_ancestor_of_origin_exo_exit=$?"; else echo "no .git"; ls "$d" 2>&1 | head -20; fi; done
echo "=== local branch tips ancestor vs origin/exo ==="
for b in $(git for-each-ref --format='%(refname:short)' refs/heads/); do TIP=$(git rev-parse "$b" 2>/dev/null); git merge-base --is-ancestor "$TIP" origin/exo 2>/dev/null; EC=$?; echo "branch=$b tip=$TIP is_ancestor_of_origin_exo_exit=$EC"; done
echo "=== remote branch tips ancestor vs origin/exo ==="
for b in $(git for-each-ref --format='%(refname:short)' refs/remotes/origin/ | grep -v 'origin/HEAD'); do TIP=$(git rev-parse "$b" 2>/dev/null); git merge-base --is-ancestor "$TIP" origin/exo 2>/dev/null; EC=$?; echo "branch=$b tip=$TIP is_ancestor_of_origin_exo_exit=$EC"; done
