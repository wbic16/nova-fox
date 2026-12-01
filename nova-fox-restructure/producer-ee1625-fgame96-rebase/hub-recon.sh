#!/bin/bash
set +e
echo "=== PRODUCER EE1625 F-GAME-96 REBASE RECON ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91"
echo "lsremote_f93=$(git ls-remote origin ee1622-fgame93-rebase)"
echo "EXPECTED_F93=553786b36f81a1371db02cadbda2cbfeec25cd1b"
echo "lsremote_f94=$(git ls-remote origin ee1624-fgame94-rebase)"
echo "EXPECTED_F94=8ce1551a3af594bf19ff69341654297fe6e9f446"
echo "lsremote_f96=$(git ls-remote origin ee1613-recoil-aggression)"
echo "EXPECTED_F96=b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "origin_f93=$(git rev-parse origin/ee1622-fgame93-rebase 2>&1)"
echo "origin_f94=$(git rev-parse origin/ee1624-fgame94-rebase 2>&1)"
echo "origin_f96=$(git rev-parse origin/ee1613-recoil-aggression 2>&1)"
echo "nf_repo_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- demo137 stamp (stack head) ---"
git show origin/ee1624-fgame94-rebase:builds/demo137/index.html | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
git show origin/ee1624-fgame94-rebase:builds/demo137/index.html | sha256sum
echo "--- demo130 f96 markers ---"
git show origin/ee1613-recoil-aggression:builds/demo130/world.js | grep -c "hitsTaken"
git show origin/ee1613-recoil-aggression:builds/demo130/world.js | grep -n "hitsTaken" | head -30
git show origin/ee1613-recoil-aggression:builds/demo130/test3.mjs | grep -n "F-GAME-96" | head -20
echo "--- worktree list ---"
git worktree list
echo "--- demo138 free scan (worktrees + nf-repo builds) ---"
for n in 138 139 140; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  [ -d ~/nf-repo/builds/demo$n ] && OWN="$OWN nf-repo-builds"
  echo "demo$n:${OWN:- FREE}"
done
echo "--- remote branches containing demo138+ ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo13[89]|demo14[0-9]' | while read d; do echo "$b: $d"; done
done
echo "remote_scan_done"
echo "--- origin/exo builds top ---"
git ls-tree --name-only origin/exo builds/ | tail -20
echo "--- f94 branch builds ---"
git ls-tree --name-only origin/ee1624-fgame94-rebase builds/ | tail -5
echo "--- existing ee1625 branch check ---"
git ls-remote origin ee1625-fgame96-rebase
ls -d ~/nf-producer-ee1625-f96 2>&1
echo "=== RECON DONE ==="
