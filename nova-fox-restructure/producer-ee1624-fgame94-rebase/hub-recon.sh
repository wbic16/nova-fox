#!/bin/bash
set +e
echo "=== PRODUCER EE1624 F-GAME-94 REBASE RECON ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91"
echo "lsremote_f93=$(git ls-remote origin ee1622-fgame93-rebase)"
echo "EXPECTED_F93=553786b36f81a1371db02cadbda2cbfeec25cd1b"
echo "lsremote_f94=$(git ls-remote origin ee1610-hp-bars)"
echo "EXPECTED_F94=7950bdad62e8f11b6ce0291c5b4a42d645f54f30"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "origin_f93=$(git rev-parse origin/ee1622-fgame93-rebase 2>&1)"
echo "origin_f94=$(git rev-parse origin/ee1610-hp-bars 2>&1)"
echo "nf_repo_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- demo135/demo136 stamp ---"
git show origin/exo:builds/demo135/index.html | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
git show origin/ee1622-fgame93-rebase:builds/demo136/index.html | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
git show origin/ee1622-fgame93-rebase:builds/demo136/index.html | sha256sum
echo "--- f94 tree check ---"
git ls-tree --name-only origin/ee1610-hp-bars builds/ | grep demo12
git show origin/ee1610-hp-bars:builds/demo128/world.js | grep -n "spawnHp\|maxHp\|monsterHpBar" | head -20
echo "--- worktree list ---"
git worktree list
echo "--- demo137 free scan ---"
for n in 137 138 139 140; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  [ -d ~/nf-repo/builds/demo$n ] && OWN="$OWN nf-repo-builds"
  echo "demo$n:${OWN:- FREE}"
done
echo "--- remote branches containing demo137+ ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo13[7-9]|demo14[0-9]' | while read d; do echo "$b: $d"; done
done
echo "remote_scan_done"
echo "--- origin/exo builds top ---"
git ls-tree --name-only origin/exo builds/ | tail -20
echo "--- f93 branch builds ---"
git ls-tree --name-only origin/ee1622-fgame93-rebase builds/ | tail -5
echo "--- existing producer branch ee1624 check ---"
git ls-remote origin ee1624-fgame94-rebase
ls -d ~/nf-producer-ee1624-f94 2>&1
echo "=== RECON DONE ==="
