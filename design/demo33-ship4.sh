#!/bin/bash
set -e
cd ~/nf-repo
git push origin HEAD:exo 2>&1 | tail -3
git ls-remote origin exo
git log --oneline -2
