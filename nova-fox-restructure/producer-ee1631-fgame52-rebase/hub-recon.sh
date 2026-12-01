#!/bin/bash
set +e
echo "=== PRODUCER EE1631 F-GAME-52 REBASE RECON ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4"
echo "lsremote_portal=$(git ls-remote origin ee1617-portal-arrival)"
echo "EXPECTED_PORTAL=f1498fc04cf1c68bf68f040c6761a94162526ee4"
echo "lsremote_f98=$(git ls-remote origin ee1626-fgame98-key-dialog)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "origin_portal=$(git rev-parse origin/ee1617-portal-arrival 2>&1)"
echo "nf_repo_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- exo head commit + parent (game-tree check) ---"
git log --oneline -3 origin/exo
git show --stat --oneline origin/exo | head -20
echo "--- exo builds tail ---"
git ls-tree --name-only origin/exo builds/ | grep -E 'demo1[0-9][0-9]' | tail -8
echo "--- demo141 stamp ---"
git show origin/exo:builds/demo141/index.html | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
echo "demo141_index_sha=$(git show origin/exo:builds/demo141/index.html | sha256sum)"
echo "--- demo141 test3 EOF block headers ---"
git show origin/exo:builds/demo141/test3.mjs | grep -n "PRESENCE FIX\|F-GAME-93\|F-GAME-94\|F-GAME-96\|F-GAME-97\|F-GAME-98\|portal" | head -40
echo "--- demo141 test3 check count ---"
git show origin/exo:builds/demo141/test3.mjs | grep -c 'check('
echo "--- portal demo133 markers ---"
git show origin/ee1617-portal-arrival:builds/demo133/test3.mjs | grep -n "portal\|arrival" | head -30
git show origin/ee1617-portal-arrival:builds/demo133/test3.mjs | grep -c 'check('
echo "--- base demo131 existence ---"
git cat-file -t e63b21e324195fe35b9f1d90caf21d25129c533e 2>&1
git ls-tree --name-only e63b21e324195fe35b9f1d90caf21d25129c533e builds/ | grep demo131
git show e63b21e324195fe35b9f1d90caf21d25129c533e:builds/demo131/test3.mjs | grep -c 'check('
echo "--- worktree list ---"
git worktree list
echo "--- demo142 free scan ---"
for n in 142 143 144; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  [ -d ~/nf-repo/builds/demo$n ] && OWN="$OWN nf-repo-builds"
  echo "demo$n:${OWN:- FREE}"
done
echo "--- remote branches containing demo142+ ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo14[2-9]' | while read d; do echo "$b: $d"; done
done
echo "remote_scan_done"
echo "--- existing ee1631 branch check ---"
git ls-remote origin 'ee163*-fgame52-rebase'
ls -d ~/nf-producer-ee1631-f52 2>&1
echo "=== RECON DONE ==="
