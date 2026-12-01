#!/bin/bash
set +e
echo "=== PRODUCER EE1627 F-GAME-97 PUSH ==="
EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$EE_NOW"
WT=~/nf-producer-ee1627-f97
cd "$WT" || exit 1
BR="ee1627-fgame97-rebase"
if [ "$EE_NOW" -gt 1627 ]; then
  BR="ee${EE_NOW}-fgame97-rebase"
  git branch -m ee1627-fgame97-rebase "$BR"; echo "branch_renamed_to=$BR"
fi
echo "branch=$BR head_before=$(git rev-parse HEAD)"
echo "status:"; git status --porcelain | head -10
echo "untracked_outside_demo140=$(git status --porcelain | grep -v 'builds/demo140' | wc -l)"
git add builds/demo140
echo "staged_files=$(git diff --cached --name-only | wc -l) staged_outside=$(git diff --cached --name-only | grep -v '^builds/demo140/' | wc -l)"
git commit -m "demo140: F-GAME-97 threat presentation rebased onto demo139 stack (EE1627) - three-way merge-file of demo132 delta (base demo131 e63b21e) onto demo139 (F-GAME-96 rebase 531f79a, stack = exo demo135 4cb8b3a + F93 demo136 + F94 demo137 + F96 demo139): world.js merged clean (81-line F97 delta exactly, F94 spawnHp/maxHp + F95 strikeFlinchTicks + F96 hitsTaken preserved); game3.js single conflict resolved as designed - F-GAME-95 flinch assignment mesh.rotation.z = sfPose.tilt FIRST, then F97 stance block verbatim so stance lean -= adds after it, cuteMotion gate preserved, diff vs demo139 exactly the 23-line F97 delta; test3.mjs single EOF conflict resolved stack blocks (PRESENCE/F93/F94) verbatim + closing brace, then F97 block verbatim + closing brace, 26 f97 pins + 4 re-pins; unit 2279/0" 2>&1 | tail -2
echo "commit_exit=$?"
HEAD=$(git rev-parse HEAD); echo "commit=$HEAD"
git push origin "$BR" 2>&1 | tail -3; echo "push_done"
echo "lsremote_branch=$(git ls-remote origin $BR)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "lsremote_f96=$(git ls-remote origin ee1626-fgame96-rebase)"
echo "worktree_status_after=$(git status --porcelain | wc -l)"
echo "=== PUSH DONE ==="
