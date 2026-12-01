#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
git fetch origin exo ee1586-dopamine-d1 2>&1 | tail -2
git log --oneline -3 origin/exo
git log --oneline -2 origin/ee1586-dopamine-d1
git merge-base origin/exo origin/ee1586-dopamine-d1
ls -d /home/wbic16/nf-d1-ee1586/builds/demo115 && echo "worktree present"
date +%s
