#!/bin/bash
set -u
cd ~/nf-repo || exit 1
echo "=== backup branch ==="
if git rev-parse --verify a2-skysso-pre-rebase-546f288 >/dev/null 2>&1; then echo "exists"; else git branch a2-skysso-pre-rebase-546f288 546f288 && echo "created"; fi
git rev-parse a2-skysso-pre-rebase-546f288
echo "=== worktree branch check ==="
git -C ~/nf-a2-skysso rev-parse --abbrev-ref HEAD
git -C ~/nf-a2-skysso status --porcelain
echo "=== reset a2-skysso onto a2-monster c166396 ==="
git -C ~/nf-a2-skysso reset --hard c166396
git -C ~/nf-a2-skysso rev-parse HEAD
echo "=== per-file 3-way merges ==="
mkdir -p /tmp/sky3
FILES="_built_module3.mjs assets/1207/manifest.json assets/1207/nova-fox.phext economy.js game3.js index.html lite.html page3.html test3.mjs world.js"
for rel in $FILES; do
  git show "6931bc2:builds/demo68/$rel" > "/tmp/sky3/base"
  git show "74bc378:builds/demo69/$rel" > "/tmp/sky3/theirs"
  cp ~/nf-a2-skysso/builds/demo69/"$rel" "/tmp/sky3/ours"
  git merge-file -p --diff3 "/tmp/sky3/ours" "/tmp/sky3/base" "/tmp/sky3/theirs" > "/tmp/sky3/merged"
  rc=$?
  cp "/tmp/sky3/merged" ~/nf-a2-skysso/builds/demo69/"$rel"
  markers=$(grep -c '^<<<<<<<' "/tmp/sky3/merged" || true)
  echo "$rel merge-exit=$rc conflict-markers=$markers"
done
echo "=== status ==="
git -C ~/nf-a2-skysso status --porcelain
git -C ~/nf-a2-skysso diff --stat
