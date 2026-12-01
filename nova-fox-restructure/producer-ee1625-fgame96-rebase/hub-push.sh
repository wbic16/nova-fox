#!/bin/bash
set +e
echo "=== PRODUCER EE1625 F-GAME-96 PUSH ==="
EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$EE_NOW"
WT=~/nf-producer-ee1625-f96
cd "$WT" || exit 1
BR="ee1625-fgame96-rebase"
if [ "$EE_NOW" -gt 1625 ]; then
  BR="ee${EE_NOW}-fgame96-rebase"
  git branch -m ee1625-fgame96-rebase "$BR"; echo "branch_renamed_to=$BR"
fi
echo "branch=$BR head_before=$(git rev-parse HEAD)"
echo "status:"; git status --porcelain | head -10
echo "untracked_outside_demo139=$(git status --porcelain | grep -v 'builds/demo139' | wc -l)"
git add builds/demo139
echo "staged_files=$(git diff --cached --name-only | wc -l) staged_outside=$(git diff --cached --name-only | grep -v '^builds/demo139/' | wc -l)"
git commit -m "demo139: F-GAME-96 recoil + per-hit aggression rebased onto demo137 stack (EE1625) - three-way merge-file of demo130 delta (base demo126 e0d4a67) onto demo137 (F-GAME-94 rebase 8ce1551, stack = exo demo135 4cb8b3a + F93 demo136 + F94 demo137): world.js single spawn-field conflict resolved combining strikeFlinchTicks (F-GAME-95, landed) and hitsTaken (F-GAME-96) on one line, F94 spawnHp/maxHp preserved, diff vs demo137 exactly the 86-line F96 delta; test3.mjs two conflicts at the shared F95/F96 anchor resolved F-GAME-95 blocks verbatim then F-GAME-96 block verbatim (setup lines + closing brace duplicated per block), EOF PRESENCE/F93/F94 untouched, 17 f96 pins; unit 2253/0. NOTE: tree is demo139 not demo138 - demo138 was taken by ee1624-mod-music-core" 2>&1 | tail -2
echo "commit_exit=$?"
HEAD=$(git rev-parse HEAD); echo "commit=$HEAD"
git push origin "$BR" 2>&1 | tail -3; echo "push_done"
echo "lsremote_branch=$(git ls-remote origin $BR)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "lsremote_f94=$(git ls-remote origin ee1624-fgame94-rebase)"
echo "worktree_status_after=$(git status --porcelain | wc -l)"
echo "=== PUSH DONE ==="
