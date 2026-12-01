#!/bin/bash
set -u
cd ~/nf-cadence-wt || exit 10
echo '--- repo root files ---'
ls | head -40
echo '--- worktree add ---'
git worktree add ~/nf-audio-wt -b ee1641-audio-feedback exo 2>&1 | tail -3
cd ~/nf-audio-wt || exit 11
git log --oneline -2
echo '--- copy tree ---'
ls builds/
if [ -f copy-tree.sh ]; then echo 'copy-tree.sh exists'; sed -n '1,40p' copy-tree.sh; fi
cp -r builds/demo142 builds/demo146
ls builds/demo146 | head -50
echo '--- build3 EE derivation ---'
grep -n 'EE =\|EE=\|SHIP_EE\|ship_ee' builds/demo146/build3.py | head -20
echo '--- build3 parts list ---'
sed -n '330,385p' builds/demo146/build3.py
echo '--- audio dir at repo root ---'
ls audio/
echo '--- test tail ---'
tail -30 builds/demo146/test3.mjs
