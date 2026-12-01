#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
git worktree list | grep -i 'd1\|mesa' || echo "no d1/mesa worktree"
git branch | grep -i 'd1\|mesa' || echo "no d1/mesa branch"
git log --oneline -2 ee1586-dopamine-d1 2>/dev/null || echo "branch ref gone"
ls builds | grep demo115 || echo "no demo115 in main repo"
