#!/bin/bash
set -e
cd /home/wbic16/nf-repo
git worktree list
echo "--- branches d1/mesa ---"
git branch -a | grep -i 'd1\|mesa\|1586' || true
echo "--- grep pins that might assert opt on score/quest ---"
grep -n 'quest/score\|id="scoreline" class\|id="questline" class\|scoreline.*opt\|questline.*opt' builds/demo114/test3.mjs || echo "none"
grep -n 'scoreFloater' builds/demo114/game3.js builds/demo114/test3.mjs || echo "no scoreFloater yet"
echo "--- build3 head ---"
sed -n '1,60p' builds/demo114/build3.py
