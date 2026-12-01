#!/bin/bash
set -u
echo "== ls-remote =="
git -C ~/nf-repo ls-remote origin exo 2>&1 || git ls-remote git@github.com:wbic16/nova-fox.git exo 2>&1 || true
echo "== fetch =="
git -C ~/nf-repo fetch origin 2>&1; echo fetch_exit:$?
git -C ~/nf-repo rev-parse origin/exo
echo "== nf-repo HEAD =="
git -C ~/nf-repo rev-parse HEAD; git -C ~/nf-repo status --porcelain | head -20
echo "== demo159 scan =="
ls -d ~/nf*/builds/demo159 2>/dev/null || echo "no nf*/builds/demo159"
find ~/nf-repo ~/nf-build-* ~/nf-ship-* -maxdepth 3 -name demo159 2>/dev/null || true
ls ~/nf-repo/builds/ | tail -20
echo "== demo158 identity =="
ls ~/nf-repo/builds/demo158/ | head -40
grep -o "NF_SHIP_EE:[0-9]*" ~/nf-repo/builds/demo158/index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" ~/nf-repo/builds/demo158/game3.js | sort | uniq -c
sha256sum ~/nf-repo/builds/demo158/index.html ~/nf-repo/builds/demo158/game3.js ~/nf-repo/builds/demo158/world.js ~/nf-repo/builds/demo158/test3.mjs ~/nf-repo/builds/demo158/build3.py ~/nf-repo/builds/demo158/page3.html
echo "== copy-tree locations =="
ls ~/nf-ship-*/copy-tree.sh ~/nf-repo/copy-tree.sh 2>/dev/null; find ~ -maxdepth 3 -name copy-tree.sh 2>/dev/null | head
echo "== worktree list =="
git -C ~/nf-repo worktree list
ls -d ~/nf-build-ee1690 2>/dev/null && echo "WT1690 EXISTS" || echo "WT1690 free"
