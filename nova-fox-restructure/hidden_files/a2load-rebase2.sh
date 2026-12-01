#!/bin/bash
cd ~/nf-a2-load || exit 1
git rebase --abort
git reset --hard 880b023
cd ~/nf-repo || exit 1
FILES="game3.js page3.html test3.mjs loader3.html index.html lite.html _built_module3.mjs"
for F in $FILES; do
  echo "--- $F ---"
  echo -n "LOAD delta (demo68@6931bc2 -> demo69@880b023): "
  git diff --shortstat 6931bc2:builds/demo68/$F 880b023:builds/demo69/$F 2>&1
  echo -n "MOVE delta (demo68@6931bc2 -> demo69@c380bf8): "
  git diff --shortstat 6931bc2:builds/demo68/$F c380bf8:builds/demo69/$F 2>&1
  echo -n "MOVE demo69 vs LOAD demo68 (base identity): "
  git diff --shortstat c380bf8:builds/demo69/$F 880b023:builds/demo68/$F 2>&1
done
echo "=== assets/1207 diffs ==="
git diff --shortstat 6931bc2:builds/demo68/assets/1207/nova-fox.phext 880b023:builds/demo69/assets/1207/nova-fox.phext 2>&1
git diff --shortstat c380bf8:builds/demo69/assets/1207/nova-fox.phext 880b023:builds/demo69/assets/1207/nova-fox.phext 2>&1
