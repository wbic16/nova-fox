#!/bin/bash
set -x
cd ~/nf-repo || exit 1
git log --oneline -3
git rev-parse HEAD
git branch -a | head -n 50
git worktree list
ls ~/nf-tune 2>&1 | head
cd ~/nf-tune 2>/dev/null && git log --oneline -3 && git show --stat a4cda5f | head -n 40
echo "---EXO CHECK---"
git rev-parse ebd9b62 2>&1
git log --oneline ebd9b62 -1 2>&1
ls builds/demo73/world.js builds/demo73/game3.js builds/demo73/test3.mjs builds/demo73/build3.py
wc -l builds/demo73/world.js builds/demo73/game3.js builds/demo73/test3.mjs
