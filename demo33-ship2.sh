#!/bin/bash
cd ~/nf-repo
git fetch origin exo 2>&1 | tail -1
git log --oneline -1 origin/exo
echo "--- status (my three paths):"
git status --short -- builds/demo34 engine/integration docs | head -50
echo "--- diff stat vs HEAD (tracked):"
git diff --stat HEAD -- engine/integration docs | tail -8
echo "--- untracked in builds/demo34:"
git status --short -- builds/demo34 | wc -l
du -sh builds/demo34
