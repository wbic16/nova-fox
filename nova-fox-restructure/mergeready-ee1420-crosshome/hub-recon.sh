#!/bin/bash
set +e
echo "=== MERGEREADY EE1420 RECON START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "--- fetch ---"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "HEAD:$(git rev-parse HEAD)"
echo "ORIGIN_EXO:$(git rev-parse origin/exo)"
echo "LSREMOTE:$(git ls-remote origin exo)"
echo "EXPECTED_HEAD:c8e7068c7b5fbba15d84920d6d798ad897564395"
echo "BRANCH:$(git rev-parse --abbrev-ref HEAD)"
echo "--- tracked dirty count ---"
echo "TRACKED_DIRTY:$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -40
echo "--- log -3 ---"
git log --oneline -3
git log -3 --format="%H %s"
echo "--- show stat c8e7068 ---"
git show --stat c8e7068c7b5fbba15d84920d6d798ad897564395 2>&1 | head -100
echo "--- diff stat 500eb1d..c8e7068 ---"
git diff --stat 500eb1d..c8e7068c7b5fbba15d84920d6d798ad897564395 2>&1 | head -100
echo "--- cdp_test3 specific in commit diff stat ---"
git diff --stat 500eb1d..c8e7068c7b5fbba15d84920d6d798ad897564395 -- builds/demo82/cdp_test3.mjs 2>&1
echo "--- blob diff demo81 vs demo82 cdp_test3.mjs ---"
git diff --stat 500eb1d:builds/demo81/cdp_test3.mjs c8e7068c7b5fbba15d84920d6d798ad897564395:builds/demo82/cdp_test3.mjs 2>&1
git diff 500eb1d:builds/demo81/cdp_test3.mjs c8e7068c7b5fbba15d84920d6d798ad897564395:builds/demo82/cdp_test3.mjs 2>&1 | head -120
echo "--- hashes demo81 vs demo82 for key files ---"
for f in world.js game3.js test3.mjs page3.html index.html cdp_test3.mjs; do
  h81=$(git rev-parse 500eb1d:builds/demo81/$f 2>&1)
  h82=$(git rev-parse c8e7068c7b5fbba15d84920d6d798ad897564395:builds/demo82/$f 2>&1)
  echo "$f demo81_blob=$h81 demo82_blob=$h82 same=$([ "$h81" = "$h82" ] && echo YES || echo NO)"
  # also diff stat between blobs if both exist
  if git cat-file -e 500eb1d:builds/demo81/$f 2>/dev/null && git cat-file -e c8e7068c7b5fbba15d84920d6d798ad897564395:builds/demo82/$f 2>/dev/null; then
    echo "  diffstat:"; git diff --stat 500eb1d:builds/demo81/$f c8e7068c7b5fbba15d84920d6d798ad897564395:builds/demo82/$f 2>&1
  fi
done
echo "--- list demo82 files in commit vs demo81 ---"
git ls-tree --name-only c8e7068c7b5fbba15d84920d6d798ad897564395 builds/demo82/ 2>&1
echo "---"
git ls-tree --name-only 500eb1d builds/demo81/ 2>&1
echo "--- full per-file blob comparison demo81->demo82 ---"
for p in $(git ls-tree --name-only 500eb1d builds/demo81/); do
  base=$(basename "$p")
  h81=$(git rev-parse 500eb1d:builds/demo81/$base 2>/dev/null)
  h82=$(git rev-parse c8e7068c7b5fbba15d84920d6d798ad897564395:builds/demo82/$base 2>/dev/null || echo MISSING)
  echo "$base $h81 -> $h82 same=$([ "$h81" = "$h82" ] && echo YES || echo NO)"
done
for p in $(git ls-tree --name-only c8e7068c7b5fbba15d84920d6d798ad897564395 builds/demo82/); do
  base=$(basename "$p")
  if ! git cat-file -e 500eb1d:builds/demo81/$base 2>/dev/null; then echo "NEW_IN_DEMO82: $base"; fi
done
echo "--- REBASE-NEEDED top-level *.md ---"
# prior ticks method: grep -c in top-level *.md - do per file
total=0
for f in ~/nf-repo/*.md; do
  [ -e "$f" ] || continue
  c=$(grep -c "REBASE-NEEDED" "$f" 2>/dev/null || echo 0)
  echo "$f: $c"
  total=$((total + c))
done
echo "REBASE_NEEDED_TOPLEVEL_TOTAL:$total"
echo "--- also recursive count for context ---"
grep -rn "REBASE-NEEDED" ~/nf-repo --include="*.md" 2>/dev/null | head -20
echo "REBASE_NEEDED_RECURSIVE_COUNT:$(grep -rn 'REBASE-NEEDED' ~/nf-repo --include='*.md' 2>/dev/null | wc -l)"
echo "--- demo82 index sha256 worktree ---"
sha256sum builds/demo82/index.html 2>&1
echo "EXPECTED_SHA:6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990"
echo "--- demo82 index sha256 from commit blob ---"
git show c8e7068c7b5fbba15d84920d6d798ad897564395:builds/demo82/index.html | sha256sum
echo "--- NF_SHIP_EE ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo82/index.html 2>/dev/null | sort | uniq -c
echo "COUNT_1414:$(grep -o 'NF_SHIP_EE:1414' builds/demo82/index.html 2>/dev/null | wc -l)"
echo "COUNT_ANY:$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo82/index.html 2>/dev/null | wc -l)"
echo "=== RECON DONE ==="
