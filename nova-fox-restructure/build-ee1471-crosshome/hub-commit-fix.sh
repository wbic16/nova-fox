#!/bin/bash
set +e
cd ~/nf-repo || exit 9
git add builds/demo93/cdp_test3.mjs
echo "staged_files=$(git diff --cached --name-only | wc -l)"
git diff --cached --name-only
git diff --cached --stat | tail -3
git -c user.name="nova-fox producer" -c user.email="producer@nova-fox.local" commit -m "demo93: crossHomeToNova console-close fix (EE 1471) — probe-confirmed by Jenkins #90, unit 1644/0" -m "Harness-first fix in cdp_test3.mjs only, per EE 1470 design fix shape A: crossHomeToNova closes the in-game console on entry if it is open (exported nfConsole handle) and re-opens it in a finally block if it was open on entry, so every return path (crossed, exhausted retries, exception) restores the console state and later console legs are unaffected. Probe snapshot fields kept as TEST acceptance evidence. No game code touched, no console capture behavior weakened, no check condition weakened, crossHome conditions (30s poll, folded window, dead abort, 3 attempts) unchanged. Fix is unverified by e2e until the TEST tick (probe Jenkins #90 ran pre-fix)."
echo "commit_exit=$?"
echo "new_head=$(git rev-parse HEAD)"
git log --oneline -3
git push origin exo 2>&1 | tail -3
echo "ls_remote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
sha256sum builds/demo93/index.html builds/demo93/cdp_test3.mjs builds/demo93/game3.js builds/demo93/test3.mjs
echo "stamp_count=$(grep -o 'NF_SHIP_EE:' builds/demo93/index.html | wc -l) stamp=$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo93/index.html)"
date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
