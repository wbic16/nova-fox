#!/bin/bash
set -u
cd /home/wbic16/nf-a2-monster || exit 1
echo "=== PRE-REBASE SUITE at $(git rev-parse HEAD) ==="
cd builds/demo69
node test3.mjs > /tmp/a2monster-pre.log 2>&1; echo "pre_exit=$?"
tail -5 /tmp/a2monster-pre.log
grep -E 'passed|failed' /tmp/a2monster-pre.log | tail -5
echo "--- failing names (pre) ---"
grep -iE 'FAIL|✗|not ok' /tmp/a2monster-pre.log | head -60
cd /home/wbic16/nf-a2-monster
echo "=== BACKUP ==="
git branch -f a2-monster-pre-rebase-0ba6399 0ba6399e30063aacf950feaa095bb57dc87ca5f3
git rev-parse a2-monster-pre-rebase-0ba6399
echo "=== RESET onto a2-grav ==="
git reset --hard 46869e4ec5a46ae978514d89697f4820bc296091
git log --oneline -3
echo "=== MERGE-FILE per delta file ==="
BASE=6931bc293153e889257a02bf217521c4ebd1026f
ORIG=63f6e753c1e1b17936fd4c90a9ad117f16540caa
mkdir -p /tmp/a2m
for rel in _built_module3.mjs game3.js index.html page3.html test3.mjs world.js; do
  f=builds/demo69/$rel
  git -C /home/wbic16/nf-repo show $BASE:builds/demo68/$rel > /tmp/a2m/base_$rel
  git -C /home/wbic16/nf-repo show $ORIG:builds/demo69/$rel > /tmp/a2m/theirs_$rel
  cp $f /tmp/a2m/ours_$rel
  cp $f /tmp/a2m/work_$rel
  git merge-file /tmp/a2m/work_$rel /tmp/a2m/base_$rel /tmp/a2m/theirs_$rel; rc=$?
  echo "$rel merge_exit=$rc conflicts=$rc"
  if [ $rc -eq 0 ]; then cp /tmp/a2m/work_$rel $f; echo "$rel CLEAN applied"; else echo "$rel CONFLICT - work file left at /tmp/a2m/work_$rel, tree file untouched"; grep -c '<<<<<<<' /tmp/a2m/work_$rel || true; fi
done
echo "=== status ==="
git status --porcelain
git diff --stat
echo DONE1
