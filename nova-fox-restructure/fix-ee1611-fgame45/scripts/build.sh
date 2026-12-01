#!/bin/bash
set -e
cd ~/nf-repo
git fetch origin exo 2>&1 | tail -1
test ! -e builds/demo129 || { echo "demo129 exists in repo"; exit 1; }
git branch -a | grep demo129 && exit 1 || true
ls -d ~/nf-fgame45-ee1611 2>/dev/null && exit 1 || true
git worktree add -b ee1611-fgame45-account ~/nf-fgame45-ee1611 origin/exo 2>&1 | tail -2
cd ~/nf-fgame45-ee1611
cp -a builds/demo126 builds/demo129
python3 /home/wbic16/edit1611.py builds/demo129
cd builds/demo129
node --check identity.js && node --check game3.js && echo "node --check clean"
python3 build3.py 2>&1 | tail -3
node test3.mjs 2>&1 | tail -3
