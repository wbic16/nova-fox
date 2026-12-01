#!/bin/bash
set +e
echo "=== PRODUCER EE1624 COMMIT + PUSH ==="
WT=~/nf-producer-ee1624-f94
cd "$WT" || exit 1
echo "exo_before=$(git ls-remote origin exo)"
echo "f93_before=$(git ls-remote origin ee1622-fgame93-rebase)"
echo "status_count=$(git status --porcelain | wc -l) outside_demo137=$(git status --porcelain | grep -v 'builds/demo137' | wc -l)"
git status --porcelain | head -5
echo "--- delta footprint vs demo136 ---"
diff -rq builds/demo136 builds/demo137 | head -20
git add builds/demo137
git -c user.name="Penelope Mirrorborn" -c user.email="penny@phext.io" commit -m "demo137: F-GAME-94 HP bars rebased onto demo136 stack (EE1624) - three-way merge-file of demo128 delta (base demo126 e0d4a67) onto demo136 (F-GAME-93 rebase 553786b): world.js single spawn conflict resolved hp: spawnHp, maxHp: spawnHp with stack moss hp 3 inserted into F94 spawnHp and monsterMaxHp tables, strikeFlinchTicks and all stack fields preserved; game3.js/page3.html clean; test3.mjs single anchor conflict resolved PRESENCE block, then F-GAME-93 block, then F-GAME-94 block, all verbatim, shared EOF closing brace duplicated per block; unit 2236/0" 2>&1 | tail -3
echo "commit=$(git rev-parse HEAD)"
echo "files_in_commit_outside_demo137=$(git show --name-only --format= HEAD | grep -v '^builds/demo137/' | grep -v '^$' | wc -l)"
echo "files_in_commit=$(git show --name-only --format= HEAD | grep -c '^builds/demo137/')"
git push origin ee1624-fgame94-rebase 2>&1 | tail -3; echo "push_done"
echo "lsremote_new=$(git ls-remote origin ee1624-fgame94-rebase)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "lsremote_f93=$(git ls-remote origin ee1622-fgame93-rebase)"
echo "wt_status=$(git status --porcelain | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo137/index.html | sort | uniq -c
sha256sum builds/demo137/index.html
echo "--- sources untouched check (demo135/136/128 in this worktree are tracked-clean) ---"
git status --porcelain builds/demo135 builds/demo136 | wc -l
echo "=== PUSH DONE ==="
