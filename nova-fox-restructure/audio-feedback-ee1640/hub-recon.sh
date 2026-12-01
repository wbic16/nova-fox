#!/bin/bash
set -u
cd ~/nf-repo || exit 10
printf 'PWD %s\n' "$PWD"
printf 'BRANCH '; git branch --show-current || true
printf 'HEAD '; git rev-parse HEAD
printf 'ORIGINEXO '; git rev-parse origin/exo 2>/dev/null || true
printf 'STATUS\n'; git status --short | head -100
printf '\nWORKTREES\n'; git worktree list --porcelain | sed -n '1,240p'
printf '\nBRANCHES AUDIO/F98/RECENT\n'; git branch -a --format='%(refname:short) %(objectname:short) %(subject)' | grep -Ei 'audio|fgame98|demo14|exo' | head -120
printf '\nTOP FILES\n'; find . -maxdepth 3 -type f \( -name 'game3.js' -o -name 'build3.py' -o -name 'test3.mjs' -o -name 'music.js' \) -print | head -80
printf '\nCHARACTER AUDIO\n'; find ~/nova-fox-character-audio -maxdepth 1 -type f -printf '%f %s\n' | sort
printf '\nMANIFEST\n'; sed -n '1,220p' ~/nova-fox-character-audio/MANIFEST.md 2>/dev/null || true
printf '\nBUILDS\n'; find builds -maxdepth 2 -type d | sort | tail -30
