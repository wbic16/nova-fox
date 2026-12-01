#!/bin/bash
# s2b-recon10.sh — S-2's landing commit message + worktree idiom.
set -u
cd ~/nf-repo || exit 1
git log -1 --format='%H%n%B' 5d278f560ac8ab00917117f6506ce03cd1d06bd7 | head -30
echo "== files in S-2 commit =="
git show --stat --format='' 5d278f560ac8ab00917117f6506ce03cd1d06bd7 | head -25
echo "== current exo head + demo dirs at head =="
git ls-remote origin exo
git ls-tree --name-only origin/exo builds/ | tail -6
