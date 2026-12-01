#!/bin/bash
set -u
cd ~/nf-a2-load || exit 1
git reset --hard a2-move
mkdir -p /tmp/a2load-merge
FILES="game3.js page3.html test3.mjs loader3.html index.html lite.html _built_module3.mjs assets/1207/manifest.json assets/1207/nova-fox.phext"
for F in $FILES; do
  P="builds/demo69/$F"
  git -C ~/nf-repo show 6931bc2:builds/demo68/$F > /tmp/a2load-merge/base 2>/dev/null
  git -C ~/nf-repo show 880b023:builds/demo69/$F > /tmp/a2load-merge/theirs 2>/dev/null
  if cmp -s "$P" /tmp/a2load-merge/base; then
    cp /tmp/a2load-merge/theirs "$P"; echo "$F: MOVE untouched -> took LOAD version"
  elif cmp -s /tmp/a2load-merge/theirs /tmp/a2load-merge/base; then
    echo "$F: LOAD untouched -> kept MOVE version"
  else
    cp "$P" /tmp/a2load-merge/ours
    git merge-file -L move-stack -L demo68-base -L a2-load "$P" /tmp/a2load-merge/base /tmp/a2load-merge/theirs
    echo "$F: merge-file exit $? (conflict markers: $(grep -c '^<<<<<<<' "$P"))"
  fi
done
# binary .gz: take LOAD's if MOVE's equals demo68 base
P="builds/demo69/assets/1207/nova-fox.phext.gz"
git -C ~/nf-repo show 6931bc2:builds/demo68/assets/1207/nova-fox.phext.gz > /tmp/a2load-merge/base.gz 2>/dev/null
if cmp -s "$P" /tmp/a2load-merge/base.gz; then
  git -C ~/nf-repo show 880b023:builds/demo69/assets/1207/nova-fox.phext.gz > "$P"
  echo "nova-fox.phext.gz: MOVE untouched -> took LOAD version"
else
  echo "nova-fox.phext.gz: differs from base on MOVE side too -- HELD for manual check"
fi
echo "=== status ==="
git status --short | grep -v '^??' | head -n 30
echo "=== any conflict markers anywhere in delta files ==="
grep -l '^<<<<<<<' builds/demo69/game3.js builds/demo69/page3.html builds/demo69/test3.mjs builds/demo69/loader3.html builds/demo69/index.html builds/demo69/lite.html builds/demo69/_built_module3.mjs builds/demo69/assets/1207/manifest.json 2>/dev/null || echo "none"
