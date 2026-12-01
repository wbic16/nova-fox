#!/bin/bash
cd ~/nf-repo && git fetch origin exo 2>&1 | tail -1
git log --oneline origin/exo -5
ls builds/ | sort -t o -k3 -n | tail -8
git status --porcelain | head -5
