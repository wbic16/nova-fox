#!/bin/bash
set -x
cd ~/nf-repo || exit 1
git rev-parse HEAD
git status --porcelain | head -20
git worktree list
ls builds/
ls builds/demo99/ | head -60
