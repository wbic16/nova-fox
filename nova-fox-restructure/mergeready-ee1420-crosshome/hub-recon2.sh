#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== RECON2 ==="
echo "--- ls top-level md ---"
ls -1 *.md 2>&1
echo "--- REBASE per top-level file (clean) ---"
total=0
for f in *.md; do
  c=$(grep -c "REBASE-NEEDED" "$f")
  echo "$f: $c"
  total=$((total + c))
done
echo "TOPLEVEL_TOTAL:$total"
echo "--- recursive REBASE ---"
grep -rn "REBASE-NEEDED" . --include="*.md" 2>/dev/null | head -20
echo "RECURSIVE_COUNT:$(grep -rn 'REBASE-NEEDED' . --include='*.md' 2>/dev/null | wc -l)"
echo "--- new HEAD commit 2089be0 stat ---"
git show --stat 2089be077a71bffba59e3764180f9eddbf68b1ea 2>&1 | head -80
echo "--- 2089be0 diff vs c8e7068 names ---"
git diff --name-status c8e7068c7b5fbba15d84920d6d798ad897564395..2089be077a71bffba59e3764180f9eddbf68b1ea 2>&1 | head -80
echo "--- does 2089be0 touch builds/demo82 ? ---"
git diff --name-only c8e7068c7b5fbba15d84920d6d798ad897564395..2089be077a71bffba59e3764180f9eddbf68b1ea -- builds/demo82/ 2>&1 | wc -l
git diff --name-only c8e7068c7b5fbba15d84920d6d798ad897564395..2089be077a71bffba59e3764180f9eddbf68b1ea -- builds/demo82/ 2>&1
echo "--- c8e7068 total stat tail ---"
git show --stat c8e7068c7b5fbba15d84920d6d798ad897564395 2>&1 | tail -5
git diff --shortstat 500eb1d..c8e7068c7b5fbba15d84920d6d798ad897564395 2>&1
echo "--- ancestry ---"
git merge-base --is-ancestor c8e7068c7b5fbba15d84920d6d798ad897564395 HEAD && echo "c8e7068 IS ancestor of HEAD"
git log --oneline c8e7068c7b5fbba15d84920d6d798ad897564395..HEAD
echo "=== RECON2 DONE ==="
