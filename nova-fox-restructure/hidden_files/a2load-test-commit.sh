#!/bin/bash
set -u
cd ~/nf-a2-load/builds/demo69 || exit 1
node test3.mjs > /tmp/a2load-stacked-unit.log 2>&1
echo "UNIT EXIT: $?"
tail -n 3 /tmp/a2load-stacked-unit.log
grep -n "FAIL\|failed" /tmp/a2load-stacked-unit.log | head -n 15
cd ~/nf-a2-load || exit 1
echo "=== pre-commit status ==="
git status --short | grep -v '^??'
git add builds/demo69
git commit -m "demo69: A2-LOAD Play 1 items 1-5 — rebased onto stack (a2-move c380bf8)" -m "Rebase of 880b023 onto a2-move per REBASE-NEEDED flag: per-file 3-way merge against demo68 base (6931bc2); game3.js/page3.html/index.html/_built_module3.mjs merged clean, loader3.html/lite.html/manifest/phext took LOAD versions (MOVE untouched), test3.mjs tail conflict resolved by sequencing the A2-LOAD pin block after the A2-MOVE pin block — all 9 MOVE + 10 LOAD checks preserved, none weakened. Supersedes transplant commit bc537c2 (preserved on branch a2-load-pre-rebase-bc537c2), whose test-only sequencing left the suite at 930 passed / 9 failed." > /tmp/a2load-commit.log 2>&1
echo "COMMIT EXIT: $?"
cat /tmp/a2load-commit.log
echo "=== new log ==="
git log --oneline -4
echo "=== delta vs a2-move (names) ==="
git diff --name-only a2-move..HEAD
echo "=== ancestry ==="
git merge-base --is-ancestor a2-move HEAD && echo "a2-move IS ancestor of a2-load" || echo "NOT ancestor"
git status --short --branch | head -n 3
