#!/bin/bash
cd ~/nf-repo
echo "== remote =="; git remote -v
echo "== ls-remote exo =="; git ls-remote origin exo
echo "== fetch =="; git fetch origin exo 2>&1 | tail -5
echo "== FETCH_HEAD =="; git rev-parse FETCH_HEAD
echo "== demo72 at FETCH_HEAD? =="; git ls-tree --name-only FETCH_HEAD builds/ | grep -E 'demo7[0-9]' ; git ls-tree FETCH_HEAD builds/demo72/ | head -n 40
echo "== other worktrees =="; ls -d ~/nf-* 2>/dev/null; for d in ~/nf-*; do echo "-- $d: $(git -C $d rev-parse --short HEAD 2>/dev/null) $(ls -d $d/builds/demo72 2>/dev/null) $(ls -d $d/builds/demo73 2>/dev/null)"; done
echo "== status =="; git status --porcelain | head -n 20
echo "== music manifest =="; cat ~/nova-fox-music/MANIFEST.md
