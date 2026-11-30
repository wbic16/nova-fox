#!/bin/bash
ls -d ~/nf-repo/.git 2>/dev/null && echo NF-REPO-IS-GIT
ls ~/nf-env/ 2>/dev/null
ls ~/nf-env/registry/ 2>/dev/null | head
ls ~ | grep -i 'nf\|stage\|ship' | head
find ~/nf-env -maxdepth 2 -name '*.sh' 2>/dev/null | head
cd ~/nf-repo 2>/dev/null && git log --oneline -3 2>/dev/null && git remote -v 2>/dev/null | head -2 && git status --short 2>/dev/null | head -5
