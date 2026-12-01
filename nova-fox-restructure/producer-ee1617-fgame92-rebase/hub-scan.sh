#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
echo "lsremote_exo=$(git ls-remote origin exo)"
for n in 130 131 132 133 134 135 136 137 138; do
  echo "--- demo$n ---"
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do
    if [ -d "$wt/builds/demo$n" ]; then echo "  WT $wt"; fi
  done
  git ls-tree --name-only origin/exo builds/demo$n >/dev/null 2>&1 && git ls-tree origin/exo builds/ | grep -w "demo$n" | sed 's/^/  EXO /'
done
echo "--- threat worktree builds ---"
ls ~/nf-threat-ee1616/builds/ | grep -E 'demo13[0-9]' ; git -C ~/nf-threat-ee1616 status --porcelain | head; git -C ~/nf-threat-ee1616 log --oneline -2
echo "--- portal worktree builds ---"
ls ~/nf-portal-ee1617/builds/ | grep -E 'demo13[0-9]'; git -C ~/nf-portal-ee1617 status --porcelain | head; git -C ~/nf-portal-ee1617 log --oneline -2
echo "--- all remote branch names ee1617 ---"
git ls-remote --heads origin | grep -i 1617
echo "=== SCAN DONE ==="
