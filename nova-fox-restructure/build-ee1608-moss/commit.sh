#!/bin/bash
set +e
cd ~/nf-moss-ee1608 || exit 9
echo "=== demo126 untouched in main repo ==="
sha256sum ~/nf-repo/builds/demo126/index.html ~/nf-repo/builds/demo126/world.js
echo "=== diff demo126 vs demo127 (names) ==="
diff -rq builds/demo126 builds/demo127 | head -20
echo "=== git status ==="
git status --porcelain | grep -v '^?? builds/demo127' | head -10
git add builds/demo127
echo "staged_outside_demo127:"; git diff --cached --name-only | grep -v "^builds/demo127/" | wc -l
echo "staged_files:"; git diff --cached --name-only | wc -l
git -c user.name="nova-fox builder" -c user.email="builder@phext.local" commit -m "demo127: THE MOSS (monster stream) — build, unit 2164/0" > /tmp/commit127.log 2>&1; echo "commit_exit=$?"; tail -2 /tmp/commit127.log
echo "COMMIT=$(git rev-parse HEAD)"
git push origin ee1608-moss > /tmp/push127.log 2>&1; echo "push_exit=$?"; cat /tmp/push127.log
echo "=== verify ==="
echo "LSREMOTE_BRANCH=$(git ls-remote origin refs/heads/ee1608-moss | cut -f1)"
echo "LSREMOTE_EXO=$(git ls-remote origin refs/heads/exo | cut -f1)"
echo "LOCAL_HEAD=$(git rev-parse HEAD)"
cd ~/nf-repo && echo "MAIN_REPO_HEAD=$(git rev-parse HEAD) TRACKED_DIRTY=$(git status --porcelain --untracked-files=no | wc -l)"
