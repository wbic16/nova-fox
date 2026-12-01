#!/bin/bash
set -x
cd ~/nf-repo || exit 1
pwd
git worktree list
git branch -a -v | head -n 100
git status
echo "--- a2-load log ---"
git log --oneline -5 a2-load 2>&1
echo "--- a2-move log ---"
git log --oneline -5 a2-move 2>&1
echo "--- exo head ---"
git log --oneline -3 exo 2>&1; git log --oneline -3 origin/exo 2>&1
echo "--- remotes ---"
git remote -v
echo "--- origin branches a2 ---"
git ls-remote --heads origin 2>&1 | grep -i a2 || echo "no a2 remote branches or ls-remote failed"
echo "--- worktree dirs ---"
ls -d ~/nf-* 2>&1
for d in ~/nf-a2-consumer ~/nf-a2-load ~/nf-a2-move; do if [ -d "$d" ]; then echo "== $d =="; git -C "$d" status --short --branch 2>&1 | head -n 20; git -C "$d" log --oneline -3 2>&1; fi; done
