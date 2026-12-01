#!/bin/bash
set +e
echo "=== EXO MOVED CHECK ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
echo "origin_exo=$(git rev-parse origin/exo)"
git log --oneline -3 origin/exo
echo "--- is 4cb8b3a ancestor of new exo? ---"
git merge-base --is-ancestor 4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91 origin/exo; echo "ancestor_exit=$?"
echo "--- new exo builds top demos ---"
git ls-tree --name-only origin/exo builds/ | grep -E 'demo1(3[0-9]|4[0-9])$'
echo "--- new exo stamp ---"
git show origin/exo:builds/demo141/index.html 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
git show origin/exo:builds/demo140/index.html 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
echo "--- our branch ---"
echo "lsremote_ours=$(git ls-remote origin ee1627-fgame97-rebase)"
git log --oneline -2 origin/ee1627-fgame97-rebase
echo "=== DONE ==="
