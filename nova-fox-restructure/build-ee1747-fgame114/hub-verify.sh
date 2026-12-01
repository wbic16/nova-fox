#!/bin/bash
set -u
echo "== fetch =="
git -C ~/nf-repo fetch origin 2>&1; echo fetch_exit:$?
echo "== heads =="
git -C ~/nf-repo ls-remote origin exo
git -C ~/nf-repo rev-parse origin/exo
echo "expected bc23c7f4084f6b8337b18ef0a492a20492f23f92"
echo "== demo171 free / worktree free =="
ls -d ~/nf*/builds/demo171 2>/dev/null || echo "no nf*/builds/demo171"
ls -d ~/nf-build-ee1747 2>/dev/null && echo "WT EXISTS" || echo "WT free"
git -C ~/nf-repo branch --list "ee1747*"
git -C ~/nf-repo ls-remote origin "ee1747*"
echo "== copy-tree locations =="
find ~ -maxdepth 3 -name copy-tree.sh 2>/dev/null | head
echo "== demo170 locations =="
for d in $(find ~ -maxdepth 4 -name demo170 -type d 2>/dev/null); do echo "-- $d"; sha256sum $d/index.html $d/world.js $d/test3.mjs $d/build3.py $d/page3.html 2>/dev/null; grep -o "NF_SHIP_EE:[0-9]*" $d/index.html | sort | uniq -c; done
echo "== worktrees =="
git -C ~/nf-repo worktree list
