#!/bin/bash
set -x
cd ~/nf-repo && git fetch origin exo 2>&1 | tail -2
git rev-parse origin/exo
cd ~/nf-flicker && git log --oneline -3 && git rev-parse HEAD && git rev-parse HEAD^ && git status --porcelain | head
ls ~/nf-repo/builds/ | tail -5
ls ~/nf-identity 2>/dev/null || echo NO_IDENTITY_WT
