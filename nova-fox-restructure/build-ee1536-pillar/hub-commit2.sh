#!/bin/bash
set +e
cd ~/nf-repo || exit 9
rm -f builds/demo100/demo100-build.log builds/demo100/demo100-unit.log
echo "=== DIFF STAT demo99 vs demo100 (tracked sources) ==="
diff -rq builds/demo99 builds/demo100 | head -n 40
echo "=== LINE DELTAS ==="
for f in world.js game3.js test3.mjs build3.py; do echo "$f demo99=$(wc -l < builds/demo99/$f) demo100=$(wc -l < builds/demo100/$f)"; done
diff -q builds/demo99/build3.py builds/demo100/build3.py && echo "build3.py identical"
git add builds/demo100
echo "staged_outside=$(git diff --cached --name-only | grep -v '^builds/demo100/' | wc -l)"
echo "staged_files=$(git diff --cached --name-only | wc -l)"
git commit -m "demo100: THE PILLAR (monster stream) — build, unit 1896/0"; echo "commit_exit=$?"
echo "HEAD=$(git rev-parse HEAD)"
git push origin exo; echo "push_exit=$?"
echo "=== VERIFY ==="
git fetch origin exo; echo "fetch_exit=$?"
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE=$(git ls-remote origin refs/heads/exo | awk '{print $1}')"
echo "DIRTY=$(git status --porcelain --untracked-files=no | wc -l)"
git log --oneline -3
echo "commit_files_outside=$(git diff-tree --no-commit-id --name-only -r HEAD | grep -v '^builds/demo100/' | wc -l)"
echo "commit_files_total=$(git diff-tree --no-commit-id --name-only -r HEAD | wc -l)"
sha256sum builds/demo99/index.html builds/demo100/index.html
wc -c builds/demo100/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo100/index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | sort | uniq -c
cd builds/demo100 && node test3.mjs 2>&1 | tail -n 3
python3 -c "import time; print('EE_NOW', int((time.time()-1795327200)//420)+1)"
