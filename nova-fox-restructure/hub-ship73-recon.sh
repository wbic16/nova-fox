#!/bin/bash
set +e
echo "=== SHIP73 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "nf-repo branch=$(git branch --show-current) HEAD=$(git rev-parse HEAD)"
echo "nf-repo status:"; git status --porcelain | head -20
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "lsremote_exo:"; git ls-remote origin exo
EXO=$(git rev-parse origin/exo); echo "origin_exo=$EXO"
echo "=== WORKTREES ==="
git worktree list
for d in ~/nf-port-mw3 ~/nf-port-mw4; do
  echo "--- $d ---"
  git -C $d rev-parse HEAD 2>&1; git -C $d branch --show-current 2>&1; git -C $d status --porcelain | head -5; echo "status_count=$(git -C $d status --porcelain | wc -l)"
done
echo "=== ANCESTRY ==="
for c in 969e9c3 3be281c bb9ee49; do echo "commit $c: $(git rev-parse $c 2>&1) subject: $(git log -1 --format=%s $c 2>&1)"; done
git merge-base --is-ancestor 969e9c3 3be281c; echo "969_in_3be=$?"
git merge-base --is-ancestor 3be281c bb9ee49; echo "3be_in_bb9=$?"
echo "parent_3be=$(git rev-parse 3be281c^)"
echo "parent_bb9=$(git rev-parse bb9ee49^)"
echo "log_chain:"; git log --format='%H %s' 969e9c3..bb9ee49
echo "count_chain=$(git rev-list --count 969e9c3..bb9ee49)"
echo "=== DEMO73 TREE AT bb9ee49 ==="
git show bb9ee49:builds/demo73/game3.js | grep -o 'NF_SHIP_EE:[0-9]*' | sort | uniq -c
git show bb9ee49:builds/demo73/page3.html | grep -o 'Nova Fox (EE[0-9]*)' | head -2
git show bb9ee49:builds/demo73/page3.html | grep -o 'NF_SHIP_EE:[0-9]*' | sort | uniq -c
ls ~/nf-port-mw4/builds/demo73/ | head -40
echo "assets dirs:"; ls ~/nf-port-mw4/builds/demo73/assets/ 2>/dev/null
echo "assets1319_count=$(find ~/nf-port-mw4/builds/demo73/assets/1319 -type f 2>/dev/null | wc -l)"
echo "assets1319_music_count=$(find ~/nf-port-mw4/builds/demo73/assets/1319/music -type f 2>/dev/null | wc -l)"
echo "lite_exists=$(test -f ~/nf-port-mw4/builds/demo73/lite.html && echo yes || echo no)"
sha256sum ~/nf-port-mw4/builds/demo73/index.html ~/nf-port-mw4/builds/demo73/lite.html 2>/dev/null
echo "=== DONE RECON ==="
