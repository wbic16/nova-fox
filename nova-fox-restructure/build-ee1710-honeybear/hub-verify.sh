#!/bin/bash
set -u
echo "== fetch =="
git -C ~/nf-repo fetch origin 2>&1; echo fetch_exit:$?
echo "== heads =="
git -C ~/nf-repo ls-remote origin exo
git -C ~/nf-repo rev-parse origin/exo
git -C ~/nf-repo rev-parse HEAD
git -C ~/nf-repo status --porcelain | head -20
echo "== REBASE-NEEDED =="
grep -l "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null || echo "none-files"
grep -c "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null || true
grep -rn "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | head || echo "total 0"
echo "== demo163 free =="
ls -d ~/nf*/builds/demo163 2>/dev/null || echo "no nf*/builds/demo163"
find ~ -maxdepth 4 -name demo163 2>/dev/null | head
ls -d ~/nf-build-ee1710 2>/dev/null && echo "WT1710 EXISTS" || echo "WT1710 free"
echo "== worktrees =="
git -C ~/nf-repo worktree list
echo "== builds tail =="
ls ~/nf-repo/builds/ | tail -20
echo "== copy-tree locations =="
find ~ -maxdepth 3 -name copy-tree.sh 2>/dev/null | head
echo "== demo162 location search =="
ls -d ~/nf*/builds/demo162 2>/dev/null || echo "no demo162 in nf*/builds"
find ~ -maxdepth 4 -name demo162 2>/dev/null | head
