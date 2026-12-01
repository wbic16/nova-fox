#!/bin/bash
set +e
echo "=== PRODUCER EE1622 F-GAME-93 REBASE RECON ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91"
echo "lsremote_f93=$(git ls-remote origin ee1610-f1-diagnostic)"
echo "EXPECTED_F93=af5036848044f4e1de2eb90784b7689cd59397eb"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "nf_repo_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- demo135 stamp in origin/exo tree ---"
git show origin/exo:builds/demo135/index.html | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
git show origin/exo:builds/demo135/index.html | sha256sum
git show origin/exo:builds/demo135/index.html | wc -c
echo "--- worktree list ---"
git worktree list
echo "--- demo136 free scan ---"
for n in 136 137 138 139 140; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  [ -d ~/nf-repo/builds/demo$n ] && OWN="$OWN nf-repo-builds"
  echo "demo$n:${OWN:- FREE}"
done
echo "--- remote branches containing demo136+ ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo13[6-9]|demo14[0-9]' | while read d; do echo "$b: $d"; done
done
echo "remote_scan_done"
echo "--- origin/exo builds top ---"
git ls-tree --name-only origin/exo builds/ | tail -20
echo "--- existing producer branch ee1622 check ---"
git ls-remote origin ee1622-fgame93-rebase
ls -d ~/nf-producer-ee1622-f93 2>&1
echo "=== RECON DONE ==="
