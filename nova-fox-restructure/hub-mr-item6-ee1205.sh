#!/bin/bash
set -u
echo "=== HOST/TIME ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; uptime
cd /home/wbic16/nf-item6 || { echo NF_ITEM6_MISSING; exit 1; }
echo "=== BEFORE ==="
git status --porcelain=v1 -b | head -20
echo "HEAD_BEFORE=$(git rev-parse HEAD)"
echo "BRANCH=$(git rev-parse --abbrev-ref HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "MERGE_BASE=$(git merge-base HEAD origin/exo)"
git merge-base --is-ancestor origin/exo HEAD && echo "EXO_IS_ANCESTOR=yes" || echo "EXO_IS_ANCESTOR=no"
echo "=== DELTA FOOTPRINT (origin/exo..HEAD) ==="
git diff --name-status origin/exo..HEAD
echo "--- stat ---"
git diff --stat origin/exo..HEAD
echo "--- commits ---"
git log --oneline origin/exo..HEAD
echo "=== REBASE ONTO STACK (origin/exo, no earlier MRs) ==="
git rebase origin/exo 2>&1; echo "rebase_exit=$?"
echo "HEAD_AFTER=$(git rev-parse HEAD)"
git status --porcelain=v1 -b | head -20
if [ "$(git rev-parse HEAD)" != "91d443511b8b4631bcf64419a3c65c0319639a8c" ]; then
  echo "REBASE_MOVED_BYTES=yes"
  echo "=== UNIT RE-RUN (rebase moved bytes) ==="
  cd builds/demo67 && timeout 600 node test3.mjs > /tmp/demo67-unit-ee1205.log 2>&1; echo "UNIT_EXIT=$?"
  tail -5 /tmp/demo67-unit-ee1205.log
  cd /home/wbic16/nf-item6
else
  echo "REBASE_MOVED_BYTES=no"
fi
echo "=== TREE VERIFY ==="
cd builds/demo67 || exit 1
sha256sum index.html _built_module3.mjs world.js game3.js test3.mjs; stat -c '%s %n' index.html
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "=== NF-REPO EXO ==="
cd /home/wbic16/nf-repo && git fetch origin exo 2>&1; echo "nf_repo_origin_exo=$(git rev-parse origin/exo)"
echo "=== DONE ==="
