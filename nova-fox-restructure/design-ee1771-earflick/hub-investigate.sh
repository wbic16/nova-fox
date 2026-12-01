#!/bin/bash
set -u
cd ~/nf-repo || { echo "NO nf-repo"; exit 1; }
echo "=== PWD / HEAD ==="
pwd; git rev-parse HEAD; git status --porcelain | head -n 100; git branch --show-current
echo "=== ls-remote exo ==="
git ls-remote origin exo 2>&1 || git ls-remote origin 2>&1 | head
echo "=== fetch check (no fetch mutation? do ls-remote only) ==="
echo "origin/exo local:"; git rev-parse origin/exo 2>&1
echo "=== stamp commit exists ==="
git cat-file -t 07369836a7a2ccac2c01de9a1aa102662d1c3018 2>&1
git log --oneline -5 07369836a7a2ccac2c01de9a1aa102662d1c3018 2>&1
echo "=== builds/demo174 presence ==="
ls -ld builds/demo174 builds/demo175 2>&1; ls builds/ 2>&1 | tail -n 30
echo "=== worktrees ==="
git worktree list 2>&1
ls -d ~/nf-* ~/*/builds/demo174 2>/dev/null | head -n 50
echo "=== REBASE-NEEDED top-level md ==="
grep -l "REBASE-NEEDED" *.md 2>&1; grep -c "REBASE-NEEDED" *.md 2>&1 | grep -v ":0" || echo "count0-all"
grep -rn "REBASE-NEEDED" --include="*.md" . --max-count=5 2>&1 | head -n 50
echo "=== NF_SHIP_EE demo174 (at stamp via git show) ==="
git show 07369836a7a2ccac2c01de9a1aa102662d1c3018:builds/demo174/game3.js 2>&1 | grep -n "NF_SHIP_EE" | head
# try other paths
git ls-tree -r --name-only 07369836a7a2ccac2c01de9a1aa102662d1c3018 2>&1 | head -n 100
echo "--- ls-tree demo174 prefix ---"
git ls-tree -r --name-only 07369836a7a2ccac2c01de9a1aa102662d1c3018 2>&1 | grep -i demo174 | head -n 100
