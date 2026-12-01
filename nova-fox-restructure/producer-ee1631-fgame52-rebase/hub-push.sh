#!/bin/bash
set +e
echo "=== PRODUCER EE1631 F-GAME-52 PUSH ==="
EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$EE_NOW"
WT=~/nf-producer-ee1631-f52
cd "$WT" || exit 1
BR="ee1631-fgame52-rebase"
if [ "$EE_NOW" -gt 1631 ]; then
  BR="ee${EE_NOW}-fgame52-rebase"
  git branch -m ee1631-fgame52-rebase "$BR"; echo "branch_renamed_to=$BR"
fi
echo "branch=$BR head_before=$(git rev-parse HEAD)"
echo "status:"; git status --porcelain | head -10
echo "untracked_outside_demo142=$(git status --porcelain | grep -v 'builds/demo142' | wc -l)"
git add builds/demo142
echo "staged_files=$(git diff --cached --name-only | wc -l) staged_outside=$(git diff --cached --name-only | grep -v '^builds/demo142/' | wc -l)"
git commit -m "demo142: F-GAME-52 Portal Integration Slice 1 (arrival tells the truth) rebased onto demo141 (EE1631) - three-way merge-file of demo133 delta (base demo131 e63b21e, other ee1617-portal-arrival f1498fc) onto demo141 (exo stamp head a55d61d, NF_SHIP_EE:1630): world.js and game3.js merged clean, diffs vs demo141 exactly the 24-line and 58-line F-GAME-52 deltas; test3.mjs single EOF conflict resolved per F93/F94 shared-tail precedent - stacked blocks (PRESENCE/F-GAME-93/F-GAME-94/F-GAME-97) verbatim + closing brace, then the 17-check portal-arrival block verbatim + its own closing brace; unit 2296/0 (2279 demo141 + 17 portal-arrival)" 2>&1 | tail -2
echo "commit_exit=$?"
HEAD=$(git rev-parse HEAD); echo "commit=$HEAD"
git push origin "$BR" 2>&1 | tail -3; echo "push_done"
echo "lsremote_branch=$(git ls-remote origin $BR)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "lsremote_portal=$(git ls-remote origin ee1617-portal-arrival)"
echo "worktree_status_after=$(git status --porcelain | wc -l)"
echo "=== PUSH DONE ==="
