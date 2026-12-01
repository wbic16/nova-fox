#!/bin/bash
set +e
echo "=== PRODUCER EE1627 F-GAME-97 REBASE RECON ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91"
echo "lsremote_f93=$(git ls-remote origin ee1622-fgame93-rebase)"
echo "EXPECTED_F93=553786b36f81a1371db02cadbda2cbfeec25cd1b"
echo "lsremote_f94=$(git ls-remote origin ee1624-fgame94-rebase)"
echo "EXPECTED_F94=8ce1551a3af594bf19ff69341654297fe6e9f446"
echo "lsremote_f96=$(git ls-remote origin ee1626-fgame96-rebase)"
echo "EXPECTED_F96=531f79a47bb013a5ba2b96f78ddbd9d172c8e8a3"
echo "lsremote_f97=$(git ls-remote origin ee1616-threat-presentation)"
echo "EXPECTED_F97=09064dc7f2956cd953472d1856a60c7773873c50"
echo "lsremote_base_ship1616=$(git ls-remote origin ship-ee1616)"
echo "EXPECTED_BASE=e63b21e324195fe35b9f1d90caf21d25129c533e"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "origin_f93=$(git rev-parse origin/ee1622-fgame93-rebase 2>&1)"
echo "origin_f94=$(git rev-parse origin/ee1624-fgame94-rebase 2>&1)"
echo "origin_f96=$(git rev-parse origin/ee1626-fgame96-rebase 2>&1)"
echo "origin_f97=$(git rev-parse origin/ee1616-threat-presentation 2>&1)"
echo "nf_repo_head=$(git rev-parse HEAD) branch=$(git branch --show-current)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- demo139 stamp (stack head) ---"
git show origin/ee1626-fgame96-rebase:builds/demo139/index.html | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
git show origin/ee1626-fgame96-rebase:builds/demo139/index.html | sha256sum
echo "--- demo132 f97 markers ---"
git show origin/ee1616-threat-presentation:builds/demo132/world.js | grep -c "monsterThreatStance"
git show origin/ee1616-threat-presentation:builds/demo132/test3.mjs | grep -n "F-GAME-97" | head -20
git show origin/ee1616-threat-presentation:builds/demo132/game3.js | grep -n "stance" | head -30
echo "--- base demo131 existence ---"
git cat-file -t e63b21e324195fe35b9f1d90caf21d25129c533e 2>&1
git ls-tree --name-only e63b21e324195fe35b9f1d90caf21d25129c533e builds/ | grep demo131
echo "--- worktree list (producer/mod only) ---"
git worktree list | grep -E "producer|mod-music|threat"
echo "--- demo140 free scan ---"
for n in 140 141 142; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  [ -d ~/nf-repo/builds/demo$n ] && OWN="$OWN nf-repo-builds"
  echo "demo$n:${OWN:- FREE}"
done
echo "--- remote branches containing demo140+ ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo14[0-9]' | while read d; do echo "$b: $d"; done
done
echo "remote_scan_done"
echo "--- f96 branch builds tail ---"
git ls-tree --name-only origin/ee1626-fgame96-rebase builds/ | grep -E 'demo13[0-9]|demo14' | tail -10
echo "--- existing ee1627 branch check ---"
git ls-remote origin ee1627-fgame97-rebase
ls -d ~/nf-producer-ee1627-f97 2>&1
echo "=== RECON DONE ==="
