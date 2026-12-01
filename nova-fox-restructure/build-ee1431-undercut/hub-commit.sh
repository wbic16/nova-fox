#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "undercut_checks_ok=$(grep -c 'ok  undercut:' /tmp/demo85-unit.log)"
echo "undercut_checks_fail=$(grep -c 'FAIL.*undercut:' /tmp/demo85-unit.log)"
echo "total_lines=$(grep -E 'passed, .* failed' /tmp/demo85-unit.log | tail -1)"
echo "=== diff stat demo82 vs demo85 ==="
diff -rq builds/demo82 builds/demo85 | head -30
git add builds/demo85
echo "staged_files=$(git diff --cached --name-only | wc -l)"
echo "outside_demo85=$(git diff --cached --name-only | grep -vc '^builds/demo85/')"
git diff --cached --stat | tail -8
git -c user.name="nova-fox producer" -c user.email="producer@nova-fox.local" commit -m "demo85: THE UNDERCUT (monster stream) — build, unit 1446/0" -m "New native monster kind undercut, native to Delta Wood only (EE 1431 design): undercutRises 1-in-4 scroll hash beside husk/flicker/bracehold in world.js, hp 3, stages [4,14] Scored/Carved/Hollowed, actions [spit,guard,lunge] base 5 spit range 11, pack kind (strike share + pack memory both directions), shared guard glance, snare at standard factor, realm-cap counted, carriable, scar names Delta Wood. game3.js intro/mesh/hurt/morph per bracehold precedent; test3.mjs per-kind section pins all of it. Built hub-side via build3.py --lite; NF_SHIP_EE:1427 unchanged (producer tree, unstamped)."
echo "commit_exit=$?"
echo "new_head=$(git rev-parse HEAD)"
git log --oneline -2
git push origin exo 2>&1 | tail -3
echo "push_exit=$?"
echo "ls_remote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
