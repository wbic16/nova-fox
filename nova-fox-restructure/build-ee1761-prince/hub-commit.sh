#!/bin/bash
set -x
cd ~/nf-build-ee1761 || exit 9
git add builds/demo173
git status --porcelain | head -20
git commit -m "demo173: The Prince — Mesa redesign (F-GAME-90 slice 5, EE 1761 BUILD)" 2>&1 | tail -5
echo "COMMIT=$(git rev-parse HEAD)"
git push origin ee1761-prince-mesa-redesign 2>&1 | tail -5; echo "push:$?"
git ls-remote origin ee1761-prince-mesa-redesign exo
git rev-parse HEAD origin/exo
