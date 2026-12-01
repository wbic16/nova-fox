#!/bin/bash
cd /home/wbic16/nf-repo
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do ls "$wt/builds" 2>/dev/null; done | sort -u | grep -E '^demo(119|12[0-9])$' || echo "demo119+ FREE"
D=builds/demo116
echo "=== game3 mesh head 4830-4930"
sed -n '4830,4930p' $D/game3.js
echo "=== flicker mesh branch 4900-5110"
sed -n '4900,5110p' $D/game3.js
