#!/bin/bash
set -x
cd ~/nf-repo 2>/dev/null && git fetch origin exo 2>&1; echo "FETCH_EXIT=$?"
git -C ~/nf-repo rev-parse origin/exo 2>&1
git -C ~/nf-repo log --oneline -3 origin/exo 2>&1
echo "--- ship66 ---"
git -C ~/nf-ship66 rev-parse HEAD 2>&1; git -C ~/nf-ship66 status --porcelain 2>&1 | head -20
ls ~/nf-ship66/builds/ 2>&1
ls -la ~/nf-ship66/builds/demo66/ 2>&1 | head -40
echo "--- worktrees ---"
git -C ~/nf-repo worktree list 2>&1
ls -d ~/nf-*/ ~/nf-env/areas/* 2>/dev/null; ls ~/nf-repo/builds/ 2>&1 | sort
echo "--- demo67 check ---"
ls -d ~/nf-repo/builds/demo67 ~/nf-ship66/builds/demo67 2>&1; ls ~/nf-env/ 2>&1
echo "--- demo66 index size ---"
stat -c '%s %n' ~/nf-ship66/builds/demo66/index.html 2>&1
sha256sum ~/nf-ship66/builds/demo66/index.html 2>&1
ls ~/nf-ship66/builds/demo66/*.js ~/nf-ship66/builds/demo66/*.mjs ~/nf-ship66/builds/demo66/*.py ~/nf-ship66/builds/demo66/*.html 2>&1
