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
grep -c "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null || true
grep -rn "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | head || echo "total 0"
echo "== demo169 free =="
ls -d ~/nf*/builds/demo169 2>/dev/null || echo "no nf*/builds/demo169"
find ~ -maxdepth 4 -name demo169 2>/dev/null | head
ls -d ~/nf-build-ee1736 2>/dev/null && echo "WT1736 EXISTS" || echo "WT1736 free"
echo "== worktrees =="
git -C ~/nf-repo worktree list
echo "== builds / ship dirs =="
ls -d ~/nf-ship-* 2>/dev/null; ls ~/nf-repo/builds/ | tail -20
find ~ -maxdepth 3 -name copy-tree.sh 2>/dev/null | head
echo "== demo168 locations =="
ls -d ~/nf*/builds/demo168 2>/dev/null || echo "no demo168 in nf*/builds"
find ~ -maxdepth 4 -name demo168 2>/dev/null | head
for d in $(find ~ -maxdepth 4 -name demo168 -type d 2>/dev/null); do echo "-- $d"; sha256sum $d/index.html $d/game3.js $d/world.js $d/test3.mjs $d/build3.py $d/page3.html 2>/dev/null; grep -o "NF_SHIP_EE:[0-9]*" $d/index.html | sort | uniq -c; done
