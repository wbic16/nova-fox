#!/bin/bash
set -e
cd ~/nf-repo
if [ ! -d ~/nf-ee1522 ]; then git worktree add ~/nf-ee1522 -b ee1522-fixes e334234c2761bbe49d136b9f175b6b78e14b6fc5; fi
cd ~/nf-ee1522
git rev-parse HEAD; git branch --show-current
ls builds/ | tail -20
if [ ! -d builds/demo101 ]; then cp -a builds/demo99 builds/demo101; fi
ls builds/demo101/
echo "---build3 head---"
head -100 builds/demo101/build3.py 2>/dev/null || ls builds/demo101/*.py builds/demo101/*.mjs builds/demo101/*.html 2>/dev/null | head -40
