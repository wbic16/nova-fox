#!/bin/bash
set -u
cd /home/wbic16/nf-a2-monster
echo "PORTAL in-place checks: $(grep -cE 'check\("(the rift is walked|transit completes|transit:|portals do not spin|portals whirr|portal colors|the transit is)' builds/demo69/test3.mjs)"
git add builds/demo69/_built_module3.mjs builds/demo69/game3.js builds/demo69/index.html builds/demo69/page3.html builds/demo69/test3.mjs builds/demo69/world.js
git status --porcelain
git commit -m "demo69: A2-MONSTER RPG monster fight actions on timer ticks + morphing, recoil/hurt noise, red hit flash, low-HP white-out — rebased onto stack (a2-grav 46869e4)"
echo "commit_exit=$?"
echo "=== new tip ==="
git log --format='%H parents:%P %s' -5
git merge-base --is-ancestor a2-grav a2-monster; echo "ancestor_grav_exit=$?"
echo "=== delta vs a2-grav ==="
git diff --stat a2-grav a2-monster
echo "=== POST-REBASE SUITE ==="
cd builds/demo69
node test3.mjs > /tmp/a2monster-post.log 2>&1; echo "post_exit=$?"
tail -3 /tmp/a2monster-post.log
grep -E 'passed, .* failed' /tmp/a2monster-post.log | tail -2
echo "--- failing names (post) ---"
grep -E '^FAIL' /tmp/a2monster-post.log | head -20
cd /home/wbic16/nf-a2-monster
echo "=== final status ==="
git status --porcelain=v1 -b
echo "total check(): $(grep -c 'check(' builds/demo69/test3.mjs)"
echo DONE2
