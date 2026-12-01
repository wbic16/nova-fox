#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE=$(git ls-remote origin refs/heads/exo | awk '{print $1}')"
echo "DIRTY=$(git status --porcelain --untracked-files=no | wc -l)"
echo "=== origin/exo log not in HEAD ==="
git log --oneline HEAD..origin/exo
echo "=== origin/exo tip show stat ==="
git show --stat --format=fuller origin/exo | head -n 80
echo "=== demo dirs at origin/exo tip ==="
git ls-tree --name-only origin/exo builds/ | tail -n 20
echo "=== demo100 at origin/exo? ==="
git ls-tree origin/exo builds/demo100 | head
echo "local demo100:"; ls -ld builds/demo100 2>&1 || echo ABSENT
python3 -c "import time; print('EE_NOW', int((time.time()-1795327200)//420)+1)"
