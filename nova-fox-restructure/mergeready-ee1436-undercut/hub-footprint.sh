#!/bin/bash
set +e
cd ~/nf-repo || exit 9
FEAT=d941342774b2769d79ab49fb76e247370370e5e8
BASE=d115c749dc85e56f16daef5686350e7c5c9846c1
echo "=== git diff --stat BASE..FEAT -- builds/demo85 (summary tail) ==="
git diff --stat $BASE $FEAT -- builds/demo85 | tail -20
echo "files changed count in that diff:"
git diff --name-only $BASE $FEAT -- builds/demo85 | wc -l
echo "any files outside builds/demo85 in BASE..FEAT:"
git diff --name-only $BASE $FEAT | grep -v '^builds/demo85/' | head -20
git diff --name-only $BASE $FEAT | grep -vc '^builds/demo85/'
echo "=== demo82 vs demo85 within FEAT commit: differing files ==="
# compare blob hashes per path
git ls-tree -r --name-only $FEAT builds/demo85 | sed 's|^builds/demo85/||' > /tmp/nf85-files.txt
wc -l /tmp/nf85-files.txt
> /tmp/nf-diff82-85.txt
while IFS= read -r f; do
  h85=$(git rev-parse -q --verify "$FEAT:builds/demo85/$f" 2>/dev/null)
  h82=$(git rev-parse -q --verify "$FEAT:builds/demo82/$f" 2>/dev/null)
  if [ "$h85" != "$h82" ]; then echo "$f  demo82=$h82 demo85=$h85" >> /tmp/nf-diff82-85.txt; fi
done < /tmp/nf85-files.txt
cat /tmp/nf-diff82-85.txt
echo "differing count:"
wc -l /tmp/nf-diff82-85.txt
echo "also files in demo82 not in demo85:"
git ls-tree -r --name-only $FEAT builds/demo82 | sed 's|^builds/demo82/||' > /tmp/nf82-files.txt
comm -23 <(sort /tmp/nf82-files.txt) <(sort /tmp/nf85-files.txt)
echo "=== per-file diffstat demo82->demo85 for key files (via git diff on tree paths at FEAT parent?) ==="
# Use diff between the two subtrees by extracting blob diff stats through git diff --stat with explicit tree-ish:path is not supported; use name/hash evidence above plus line diff via temporary process substitution is avoided. Show git diff BASE..FEAT filtered:
git diff --stat $BASE $FEAT -- builds/demo85/world.js builds/demo85/game3.js builds/demo85/test3.mjs builds/demo85/index.html builds/demo85/lite.html builds/demo85/_built_module3.mjs
echo "=== key file blob hashes at FEAT ==="
for f in world.js game3.js test3.mjs index.html lite.html _built_module3.mjs page3.html build3.py; do printf '%s demo82=' "$f"; git rev-parse -q --verify "$FEAT:builds/demo82/$f" 2>&1; printf '%s demo85=' "$f"; git rev-parse -q --verify "$FEAT:builds/demo85/$f" 2>&1; done
echo "=== builds/demo85/index.html sha256 (worktree) ==="
sha256sum builds/demo85/index.html
echo "=== builds/demo85/index.html sha256 (from git blob d941342) ==="
git show $FEAT:builds/demo85/index.html | sha256sum
echo "expected a46482dcab148d58296dc2fe2dc787186d8b965e96e2cffaf0d5c9169bb99a46"
echo "=== NF_SHIP_EE in demo85/index.html (worktree) ==="
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo85/index.html | sort | uniq -c
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo85/index.html | wc -l
echo "=== NF_SHIP_EE in demo85/index.html (git blob) ==="
git show $FEAT:builds/demo85/index.html | grep -o 'NF_SHIP_EE:[0-9]*' | sort | uniq -c
echo "=== F-GAME footprints (show --stat summaries) ==="
echo "--- F-GAME-50 e198dd7 stat tail ---"
git show --stat --format='%H %s' e198dd71cf2f4be68a9b522068e8dfff53575f52 | tail -30
echo "--- F-GAME-50 files ---"
git show --name-only --format='' e198dd71cf2f4be68a9b522068e8dfff53575f52
echo "--- F-GAME-52 combined 2089be0..7825b2c files ---"
git diff --name-only 2089be077a71bffba59e3764180f9eddbf68b1ea 7825b2c6468176ed674fc941e2f00967b0f98941 2>&1
git diff --stat 2089be077a71bffba59e3764180f9eddbf68b1ea 7825b2c6468176ed674fc941e2f00967b0f98941 2>&1 | tail -30
echo "--- F-GAME-51 demo84-vs-demo83 delta: accel-motion files (62fc391 + e1bd2d5, excluding stack parent c1ad58d) ---"
git show --name-only --format='COMMIT %H' 62fc391acf53a5e9e689f48dfa8124b4d7d5d18e
git show --name-only --format='COMMIT %H' e1bd2d5ffd386e9807f57060685879be89829fbb
echo "--- F-GAME-51 combined c1ad58d..e1bd2d5 stat ---"
git diff --stat c1ad58d e1bd2d5ffd386e9807f57060685879be89829fbb 2>&1 | tail -30
git diff --name-only c1ad58d e1bd2d5ffd386e9807f57060685879be89829fbb 2>&1
