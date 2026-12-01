#!/bin/bash
set -u
cd /home/wbic16/nf-repo
BASE=6931bc2; ORIG=63f6e75; GRAV=46869e4
echo "=== files where demo69@ORIG differs from demo68@BASE (mapped) ==="
# list demo68 files
git ls-tree -r --name-only $BASE builds/demo68/ | sed 's|builds/demo68/||' > /tmp/base68.txt
git ls-tree -r --name-only $ORIG builds/demo69/ | sed 's|builds/demo69/||' > /tmp/orig69.txt
echo "base68 count $(wc -l < /tmp/base68.txt) orig69 count $(wc -l < /tmp/orig69.txt)"
echo "--- only in orig69 ---"; comm -13 <(sort /tmp/base68.txt) <(sort /tmp/orig69.txt)
echo "--- only in base68 ---"; comm -23 <(sort /tmp/base68.txt) <(sort /tmp/orig69.txt)
echo "--- differing content (common files) ---"
while IFS= read -r f; do
  h1=$(git rev-parse $BASE:builds/demo68/$f 2>/dev/null)
  h2=$(git rev-parse $ORIG:builds/demo69/$f 2>/dev/null)
  if [ "$h1" != "$h2" ]; then echo "DIFF $f base=$h1 orig=$h2"; git diff --stat $BASE:builds/demo68/$f $ORIG:builds/demo69/$f 2>/dev/null | tail -1; fi
done < /tmp/base68.txt
echo "=== also check transplant tip delta vs orig for test3 ==="
git diff --stat $ORIG a2-monster
git diff $ORIG a2-monster -- builds/demo69/test3.mjs | head -5
echo "=== grav mapped delta (sanity, expect 5) ==="
git ls-tree -r --name-only f156e2a builds/demo69/ | sed 's|builds/demo69/||' > /tmp/stack69.txt
# grav original 6f12268
while IFS= read -r f; do
  h1=$(git rev-parse $BASE:builds/demo68/$f 2>/dev/null)
  h2=$(git rev-parse 6f12268:builds/demo69/$f 2>/dev/null)
  if [ "$h1" != "$h2" ]; then echo "GRAV-DIFF $f"; fi
done < /tmp/base68.txt
echo "=== check counts mapped ==="
echo "base demo68 test3: $(git show $BASE:builds/demo68/test3.mjs | grep -c 'check(')"
echo "orig demo69 test3: $(git show $ORIG:builds/demo69/test3.mjs | grep -c 'check(')"
echo "grav demo69 test3: $(git show $GRAV:builds/demo69/test3.mjs | grep -c 'check(')"
echo "monster net new checks = orig - base = $(( $(git show $ORIG:builds/demo69/test3.mjs | grep -c 'check(') - $(git show $BASE:builds/demo68/test3.mjs | grep -c 'check(') ))"
echo DONE
