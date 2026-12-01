#!/bin/bash
set +e
echo "=== PRODUCER EE1617 COMMIT + PUSH ==="
WT=~/nf-producer-ee1617-hum
cd "$WT" || exit 1
echo "status_before:"; git status --porcelain | head -10
echo "status_count=$(git status --porcelain | wc -l) outside_demo134=$(git status --porcelain | grep -v 'builds/demo134' | wc -l)"
echo "--- delta footprint vs demo131 (source files differing) ---"
diff -rq builds/demo131 builds/demo134 | head -30
git add builds/demo134
git -c user.name="Penelope Mirrorborn" -c user.email="penny@phext.io" commit -m "demo134: F-GAME-92 hum bound rebased onto demo131 (EE1617) - three-way merge-file of demo128 delta (base demo127-moss 58215d2) onto demo131: world.js/game3.js clean, test3.mjs import line resolved with PRESENCE + HUM names; unit 2194/0" 2>&1 | tail -3
echo "commit=$(git rev-parse HEAD)"
git show --stat HEAD | tail -5
echo "files_in_commit_outside_demo134=$(git show --name-only --format= HEAD | grep -v '^builds/demo134/' | grep -v '^$' | wc -l)"
git push origin ee1617-hum-bound-rebase 2>&1 | tail -3; echo "push_exit=$?"
echo "lsremote_new=$(git ls-remote origin ee1617-hum-bound-rebase)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "wt_status=$(git status --porcelain | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo134/index.html | sort | uniq -c
echo "=== PUSH DONE ==="
