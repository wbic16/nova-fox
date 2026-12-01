#!/bin/bash
set -x
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | tail -5
git rev-parse origin/exo
git log --oneline -3 origin/exo
ls builds/ | tail -20
git worktree list
git branch -a | grep -i -E "demo117|ee1588" || echo "no demo117/ee1588 branch"
ls builds/demo117 2>&1 | head
ls builds/demo116/ 2>&1 | head -40
wc -l builds/demo116/*.js builds/demo116/*.mjs 2>/dev/null
