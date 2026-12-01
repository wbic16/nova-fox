#!/bin/bash
set -u
C=4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c
cd ~/nf-repo || { echo "NO nf-repo"; exit 1; }
echo "=== HEAD / branch / status ==="
pwd; git rev-parse HEAD; git branch --show-current; git status --porcelain | head -n 50
echo "=== ls-remote origin exo ==="
git ls-remote origin exo 2>&1
echo "=== local origin/exo ==="
git rev-parse origin/exo 2>&1
echo "=== stamp commit ==="
git cat-file -t $C 2>&1
git log --oneline -8 $C 2>&1
echo "=== worktrees ==="
git worktree list 2>&1
echo "=== demo trees on disk ==="
ls builds/ 2>&1 | tail -n 40
ls -d ~/nf-*/builds/demo176 ~/nf-repo/builds/demo176 2>/dev/null
for d in ~/nf-*; do [ -d "$d/builds/demo176" ] && echo "FOUND demo176 in $d"; done
echo "=== ls-tree builds at stamp ==="
git ls-tree --name-only $C builds/ 2>&1 | tail -n 40
echo "=== NF_SHIP_EE demo176 game3.js at stamp ==="
git show $C:builds/demo176/game3.js 2>&1 | grep -n "NF_SHIP_EE" | head
echo "=== REBASE-NEEDED top-level *.md count ==="
total=0
for f in *.md; do c=$(grep -c "REBASE-NEEDED" "$f" 2>/dev/null || echo 0); echo "$f: $c"; total=$((total+c)); done
echo "TOTAL_REBASE_NEEDED_TOPLEVEL=$total"
echo "=== MR pending search top-level *.md ==="
grep -n "MERGE REQUEST\|MR pending\|PENDING MR\|merge request.*pending" *.md 2>&1 | head -n 60
echo "=== demo176 file list ==="
git ls-tree --name-only $C builds/demo176/ 2>&1 | head -n 60
echo "=== sha256 of demo176 main files at stamp (via git show | sha256sum) ==="
for f in game3.js world.js test3.mjs; do git show $C:builds/demo176/$f 2>/dev/null | sha256sum | sed "s/-/$f/"; done
