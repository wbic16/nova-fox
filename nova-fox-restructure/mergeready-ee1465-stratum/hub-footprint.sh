#!/bin/bash
set +e
cd ~/nf-repo || exit 9
BASE=b31397578673e0af4bd6ffa24adb063d79b65166
HEAD_C=613185187a4939273710bc6f79c08d1fd0461ac8
BUILD=6773936c9993aa0fd20a829902d5bd49bed18098
echo "=== commits BASE..HEAD ==="
git log --format='%H %P %s' $BASE..$HEAD_C
echo "=== (a) combined range BASE..HEAD file list ==="
git diff --name-only $BASE $HEAD_C > /tmp/nf-range.txt
wc -l /tmp/nf-range.txt
cat /tmp/nf-range.txt
echo "outside builds/demo92 count:"
grep -vc '^builds/demo92/' /tmp/nf-range.txt
echo "outside list:"
grep -v '^builds/demo92/' /tmp/nf-range.txt
echo "=== per-commit name-status ==="
git log --name-status --format='COMMIT %H %s' $BASE..$HEAD_C
echo "=== cleanup commit 6131851 show ==="
git show --stat --format='%H %P %s' $HEAD_C | head -60
git show --name-status --format='%H %s' $HEAD_C
echo "=== build commit 6773936 show stat tail ==="
git show --stat --format='%H %P %s' $BUILD | tail -30
echo "=== (b) within-tree diff demo91 -> demo92 at HEAD ==="
# worktree diff -rq if both exist
ls -ld builds/demo91 builds/demo92 2>&1
diff -rq builds/demo91 builds/demo92 2>&1 | sort
echo "diff_rq_exit=$?"
echo "--- git blob compare demo91 vs demo92 at HEAD ---"
git ls-tree -r --name-only $HEAD_C builds/demo92 | sed 's|^builds/demo92/||' > /tmp/nf92-files.txt
git ls-tree -r --name-only $HEAD_C builds/demo91 | sed 's|^builds/demo91/||' > /tmp/nf91-files.txt
wc -l /tmp/nf92-files.txt /tmp/nf91-files.txt
> /tmp/nf-diff91-92.txt
while IFS= read -r f; do
  h92=$(git rev-parse -q --verify "$HEAD_C:builds/demo92/$f" 2>/dev/null)
  h91=$(git rev-parse -q --verify "$HEAD_C:builds/demo91/$f" 2>/dev/null)
  if [ "$h92" != "$h91" ]; then echo "$f" >> /tmp/nf-diff91-92.txt; fi
done < /tmp/nf92-files.txt
cat /tmp/nf-diff91-92.txt
echo "differing count (files in demo92 differing/missing in demo91):"
wc -l < /tmp/nf-diff91-92.txt
echo "files only in demo91:"
comm -23 <(sort /tmp/nf91-files.txt) <(sort /tmp/nf92-files.txt)
echo "files only in demo92:"
comm -13 <(sort /tmp/nf91-files.txt) <(sort /tmp/nf92-files.txt)
echo "=== specific check cdp_test3.mjs ==="
for f in world.js game3.js test3.mjs cdp_test3.mjs index.html lite.html _built_module3.mjs; do printf '%s in_diff=' "$f"; grep -qx "$f" /tmp/nf-diff91-92.txt && echo yes || echo no; done
ls builds/demo92/assets/ 2>&1
ls builds/demo92/assets/1458/ 2>&1 | head -20
grep '^assets/1458/' /tmp/nf-diff91-92.txt
echo "=== (c) demo92 index.html sha256 worktree ==="
sha256sum builds/demo92/index.html
echo "expected eacd0525b6cc90981115a8e9bae9539a4253635fdc3ea421d9e40a456502e725"
echo "=== demo92 index.html sha256 git blob ==="
git show $HEAD_C:builds/demo92/index.html | sha256sum
echo "=== NF_SHIP_EE in demo92/index.html worktree ==="
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo92/index.html | sort | uniq -c
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo92/index.html | wc -l
echo "=== NF_SHIP_EE git blob ==="
git show $HEAD_C:builds/demo92/index.html | grep -o 'NF_SHIP_EE:[0-9]*' | sort | uniq -c
