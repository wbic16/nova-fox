#!/bin/bash
set +e
echo "=== CONSUMER72 LAND ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) host=$(hostname)"
cd ~/nf-gfix || { echo "NO_NF_GFIX"; exit 1; }
echo "gfix_branch=$(git branch --show-current) gfix_HEAD=$(git rev-parse HEAD)"
git status --porcelain | head -20; echo "status_end"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "ls_remote:"; git ls-remote origin exo
for c in 88d9e9cd7478dcd3885f00f9b10d4a583cafd072 d7287a6ba327004c3c1b1c6e4ec24a62a3b537ed d20a1837f2b7963bd27487bbc3a4a9babc976506; do
  echo "commit $c type=$(git cat-file -t $c 2>&1) subject=$(git log -1 --format=%s $c 2>&1)"
done
echo "wg_branches:"; git branch --list 'wg*' --format='%(refname:short) %(objectname)'
if [ "$(git rev-parse origin/exo)" != "1742cbf8d93eabe7936d46dffa64b42d45c6735c" ]; then echo "EXO_MOVED_ABORT"; exit 2; fi
if [ -n "$(git status --porcelain)" ]; then echo "GFIX_DIRTY_ABORT"; exit 3; fi
git checkout -B consumer-demo72 origin/exo 2>&1; echo "checkout_exit=$?"
echo "base_HEAD=$(git rev-parse HEAD)"
for c in 88d9e9cd7478dcd3885f00f9b10d4a583cafd072 d7287a6ba327004c3c1b1c6e4ec24a62a3b537ed d20a1837f2b7963bd27487bbc3a4a9babc976506; do
  git cherry-pick $c 2>&1; rc=$?
  echo "cherrypick_$c exit=$rc"
  if [ $rc -ne 0 ]; then echo "CHERRYPICK_CONFLICT $c"; git status --porcelain | head -40; git diff --name-only --diff-filter=U; echo "LAND_ABORT"; exit 4; fi
done
echo "merged_HEAD=$(git rev-parse HEAD)"
git log --format='%H %s' origin/exo..HEAD
echo "--- diff stat vs origin/exo ---"; git diff --stat origin/exo..HEAD | tail -15
echo "=== PUSH ==="
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "ls_remote_after:"; git ls-remote origin exo
echo "=== DONE LAND ==="
