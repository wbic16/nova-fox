#!/bin/bash
set +e
echo "=== PRODUCER EE1622 COMMIT + PUSH ==="
WT=~/nf-producer-ee1622-f93
cd "$WT" || exit 1
echo "exo_before=$(git ls-remote origin exo)"
echo "status_count=$(git status --porcelain | wc -l) outside_demo136=$(git status --porcelain | grep -v 'builds/demo136' | wc -l)"
git status --porcelain | head -5
echo "--- delta footprint vs demo135 ---"
diff -rq builds/demo135 builds/demo136 | head -20
git add builds/demo136
git -c user.name="Penelope Mirrorborn" -c user.email="penny@phext.io" commit -m "demo136: F-GAME-93 F1 aggro diagnostic rebased onto demo135 (EE1622) - three-way merge-file of demo129 delta (base demo126 e0d4a67) onto demo135: game3.js/page3.html clean, test3.mjs single anchor conflict resolved PRESENCE block then F-GAME-93 block, both verbatim, shared EOF closing brace duplicated per block; unit 2218/0" 2>&1 | tail -3
echo "commit=$(git rev-parse HEAD)"
echo "files_in_commit_outside_demo136=$(git show --name-only --format= HEAD | grep -v '^builds/demo136/' | grep -v '^$' | wc -l)"
echo "files_in_commit=$(git show --name-only --format= HEAD | grep -c '^builds/demo136/')"
git push origin ee1622-fgame93-rebase 2>&1 | tail -3; echo "push_done"
echo "lsremote_new=$(git ls-remote origin ee1622-fgame93-rebase)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "wt_status=$(git status --porcelain | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo136/index.html | sort | uniq -c
sha256sum builds/demo136/index.html
echo "=== PUSH DONE ==="
