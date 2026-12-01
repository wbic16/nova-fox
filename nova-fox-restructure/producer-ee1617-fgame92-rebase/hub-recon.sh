#!/bin/bash
set +e
echo "=== PRODUCER EE1617 F-GAME-92 REBASE RECON ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=e63b21e324195fe35b9f1d90caf21d25129c533e"
echo "lsremote_hum=$(git ls-remote origin ee1611-hum-bound)"
echo "EXPECTED_HUM=55480d04ba067d5fe6228c5c4108ce4c15ac4175"
echo "lsremote_moss=$(git ls-remote origin ee1608-moss)"
echo "EXPECTED_MOSS=58215d2bea0c8df92a6dcf014c529081948ba3db"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "nf_repo_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- demo131 stamp in origin/exo tree ---"
git show origin/exo:builds/demo131/index.html | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
git show origin/exo:builds/demo131/index.html | sha256sum
echo "--- worktree list ---"
git worktree list
echo "--- demo132 free scan ---"
for n in 132 133 134 135; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  [ -d ~/nf-repo/builds/demo$n ] && OWN="$OWN nf-repo-builds"
  echo "demo$n:${OWN:- FREE}"
done
echo "--- remote branches containing demo132+ ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo13[2-9]|demo14[0-9]' | while read d; do echo "$b: $d"; done
done
echo "remote_scan_done"
echo "--- origin/exo builds top ---"
git ls-tree --name-only origin/exo builds/ | tail -20
echo "=== RECON DONE ==="
