#!/bin/bash
set +e
cd ~/nf-repo || exit 9
date; python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1)"
git fetch origin exo; echo "fetch_exit=$?"
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN=$(git rev-parse origin/exo)"
git ls-remote origin refs/heads/exo
git log --oneline -3
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -20
grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print "REBASE_total",s}'
ls builds/ | grep -E '^demo116$' || echo "demo116_absent_disk"
git ls-tree --name-only HEAD builds/ | grep demo116 || echo "demo116_absent_head"
sha256sum builds/demo114/index.html; wc -c builds/demo114/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo114/index.html | sort | uniq -c
wc -l builds/demo114/world.js builds/demo114/game3.js builds/demo114/test3.mjs builds/demo114/build3.py
sha256sum builds/demo114/build3.py builds/demo114/world.js builds/demo114/game3.js builds/demo114/test3.mjs
