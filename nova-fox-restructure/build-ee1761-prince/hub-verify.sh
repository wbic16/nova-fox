#!/bin/bash
set -x
cd ~/nf-repo || exit 9
git fetch origin 2>&1 | tail -5
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE_EXO=$(git ls-remote origin exo)"
echo "EXPECTED=bba1e5648515553d92170dc7d25e570f029c284a"
ls -d ~/nf-ship-*/builds/demo172 ~/nf-repo/builds/demo172 2>/dev/null
find ~ -maxdepth 4 -type d -name demo173 2>/dev/null | head -20
echo "DEMO173_FIND_DONE"
ls -d ~/nf-build-ee1761 2>/dev/null || echo "worktree-free"
git branch --list 'ee1761*' ; git ls-remote origin 'ee1761*' || true
ls ~/nf-ship-*/copy-tree.sh 2>/dev/null; ls ~/nf-repo/copy-tree.sh 2>/dev/null; find ~ -maxdepth 2 -name copy-tree.sh 2>/dev/null
# locate demo172
find ~ -maxdepth 5 -type d -name demo172 2>/dev/null | head -20
grep -r REBASE-NEEDED ~/nf-repo/*.md 2>/dev/null | wc -l || true
