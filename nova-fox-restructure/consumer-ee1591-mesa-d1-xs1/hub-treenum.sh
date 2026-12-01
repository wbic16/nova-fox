#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "--- ALL demo dirs across ALL worktrees (full list, unique numbers) ---"
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do ls "$wt/builds" 2>/dev/null | grep -E '^demo[0-9]+$'; done | sort -Vu | tail -20
echo "--- numbers >= 115 with owning worktrees ---"
for n in 115 116 117 118 119 120 121 122 123 124 125; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  echo "demo$n:${OWN:- FREE}"
done
echo "--- demo dirs on remote branches (ls-tree per remote head, numbers >= 115) ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo1(1[5-9]|2[0-9])' | while read d; do echo "$b: $d"; done
done
echo "=== TREENUM DONE ==="
