#!/bin/bash
set -e
cd /home/wbic16/nf-whistler-ee1589
echo "--- status (tracked changes outside demo119 should be none)"
git status --porcelain | grep -v "^??" | head -10
echo "--- diff stat vs demo116 for hand-edited files"
for f in world.js game3.js test3.mjs build3.py page3.html; do
  echo "$f: $(diff builds/demo116/$f builds/demo119/$f | grep -c '^[<>]' || true) changed lines"
done
echo "--- stamp check demo119"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo119/index.html | sort | uniq -c
grep -c "THE WHISTLER" builds/demo119/index.html
ls -la builds/demo119/index.html
sha256sum builds/demo119/index.html
echo "--- demo116 untouched in this worktree?"
git status --porcelain builds/demo116 | head -3; echo "(empty = untouched)"
git add builds/demo119
git -c user.name="Penelope Mirrorborn" -c user.email="penny@phext.io" commit -m "demo119: THE WHISTLER (F-GAME-90 slice 1) — the flicker redesigned per MONSTER-REDESIGN-UNCANNY §3.1, unit 2052/0" | tail -2
git rev-parse HEAD
git push origin ee1589-whistler 2>&1 | tail -3
git ls-remote origin ee1589-whistler
