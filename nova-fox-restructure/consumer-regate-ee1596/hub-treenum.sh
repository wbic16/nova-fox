#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
echo "--- ALL demo dirs across ALL worktrees (unique) ---"
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do ls "$wt/builds" 2>/dev/null | grep -E '^demo[0-9]+$'; done | sort -Vu | tail -25
echo "--- numbers 118-130 with owning worktrees ---"
for n in $(seq 118 130); do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  echo "demo$n:${OWN:- FREE}"
done
echo "--- demo dirs in ~/nf-repo/builds on disk ---"
ls ~/nf-repo/builds | grep -E '^demo[0-9]+$' | sort -V | tail -10
echo "--- demo dirs on remote branches (numbers >= 118) ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo1(1[89]|2[0-9]|30)' | while read d; do echo "$b: $d"; done
done
echo "=== TREENUM DONE ==="
