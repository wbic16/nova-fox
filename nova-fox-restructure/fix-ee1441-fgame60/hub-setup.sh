#!/bin/bash
set -x
cd ~/nf-repo || exit 1
git rev-parse exo
git log --oneline -1 exo
# create worktree if not exists
if [ ! -d ~/nf-ee1427 ]; then
  git worktree add -b ee1427-fixes ~/nf-ee1427 cb394e9 || exit 1
fi
cd ~/nf-ee1427 || exit 1
git rev-parse HEAD
git branch --show-current
git status --short | head -n 50
# copy demo86 -> demo88 if not exists
if [ ! -d builds/demo88 ]; then
  cp -a builds/demo86 builds/demo88 || exit 1
fi
ls builds/demo88 | head -n 80
echo "NF_SHIP_EE count demo88:"
grep -r "NF_SHIP_EE" builds/demo88 --include="*.js" --include="*.html" --include="*.mjs" -l 2>/dev/null | head
grep -rho "NF_SHIP_EE:[0-9]*" builds/demo88 2>/dev/null | sort | uniq -c
# also total token occurrences as brief says count exactly 1
grep -r "NF_SHIP_EE" builds/demo88 2>/dev/null | wc -l
grep -rn "NF_SHIP_EE" builds/demo88 2>/dev/null | head
wc -l builds/demo88/world.js builds/demo88/game3.js builds/demo88/test3.mjs
