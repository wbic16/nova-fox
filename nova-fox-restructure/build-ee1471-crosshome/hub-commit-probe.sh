#!/bin/bash
set +e
cd ~/nf-repo || exit 9
git add builds/demo93
echo "staged_files=$(git diff --cached --name-only | wc -l)"
echo "outside_demo93=$(git diff --cached --name-only | grep -vc '^builds/demo93/')"
git diff --cached --stat | tail -3
git -c user.name="nova-fox producer" -c user.email="producer@nova-fox.local" commit -m "demo93: crossHomeToNova decisive probe (EE 1471) — consoleOpen/linkId/scheme/ring snapshots + posttune + midpoll, unit 1644/0" -m "Copy of demo92 (exo 8b14131, stamp NF_SHIP_EE:1467 unchanged). Probe only, cdp_test3.mjs only: crossHomeSnap gains consoleOpen (nfConsole.isOpen()), linkId (state.riftLink.id), scheme, ring {x,z,feetY,end}; adds posttune snapshot after the 1-4-9 tune and a midpoll snapshot ~5s into the W-hold per attempt. No check condition, timing, or condition weakened or changed. Tests the EE 1470 design candidate 1 (console capture) predictions before any fix."
echo "commit_exit=$?"
echo "new_head=$(git rev-parse HEAD)"
git log --oneline -2
git push origin exo 2>&1 | tail -3
echo "push_exit=${PIPESTATUS[0]}"
echo "ls_remote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
sha256sum builds/demo93/index.html builds/demo93/cdp_test3.mjs
echo "stamp_count=$(grep -o 'NF_SHIP_EE:' builds/demo93/index.html | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo93/index.html
for p in 9587 9588 9589 9590; do if ss -ltn | grep -q ":$p "; then echo "PORT_${p}_BUSY"; else echo "PORT_${p}_FREE"; fi; done
