#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== demo114 untouched ==="
sha256sum builds/demo114/index.html builds/demo114/world.js builds/demo114/game3.js builds/demo114/test3.mjs builds/demo114/build3.py
echo "=== diff demo114 vs demo116 (names) ==="
diff -rq builds/demo114 builds/demo116
echo "=== line counts ==="
wc -l builds/demo114/world.js builds/demo116/world.js builds/demo114/game3.js builds/demo116/game3.js builds/demo114/test3.mjs builds/demo116/test3.mjs
echo "=== demo116 index ==="
sha256sum builds/demo116/index.html; wc -c builds/demo116/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo116/index.html | sort | uniq -c
echo "=== git status ==="
git status --porcelain | head -30
git add builds/demo116
git status --porcelain | grep -v "^?? builds/demo" | head -40
echo "staged_outside_demo116:"; git diff --cached --name-only | grep -v "^builds/demo116/" | wc -l
echo "staged_files:"; git diff --cached --name-only | wc -l
git -c user.name="nova-fox builder" -c user.email="builder@phext.local" commit -m "demo116: THE MESA (monster stream) — build, unit 2025/0" > /tmp/commit.log 2>&1; echo "commit_exit=$?"; cat /tmp/commit.log
git rev-parse HEAD
git push origin exo > /tmp/push.log 2>&1; echo "push_exit=$?"; cat /tmp/push.log
git fetch origin exo; echo "HEAD=$(git rev-parse HEAD) ORIGIN=$(git rev-parse origin/exo)"; git ls-remote origin refs/heads/exo
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
