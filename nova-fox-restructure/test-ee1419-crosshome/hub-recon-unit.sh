#!/bin/bash
set +e
echo "=== RECON EE1419 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | tail -5
echo "HEAD:$(git rev-parse HEAD)"
echo "ORIGIN_EXO:$(git rev-parse origin/exo)"
echo "LSREMOTE:$(git ls-remote origin exo | awk '{print $1}')"
echo "EXPECTED:c8e7068c7b5fbba15d84920d6d798ad897564395"
git log --oneline -3
echo "--- demo82 present ---"
ls -d builds/demo82 2>&1
echo "--- index sha ---"
sha256sum builds/demo82/index.html 2>&1
echo "EXPECTED_SHA:6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990"
echo "--- NF_SHIP_EE count ---"
grep -o "NF_SHIP_EE:1414" builds/demo82/index.html 2>/dev/null | wc -l
grep -o "NF_SHIP_EE:[0-9]*" builds/demo82/index.html 2>/dev/null | sort | uniq -c
echo "--- tracked dirty count ---"
git status --porcelain | grep -v '^??' | wc -l
git status --porcelain | head -30
echo "--- REBASE-NEEDED grep hub nf-repo ---"
grep -rn "REBASE-NEEDED" ~/nf-repo --include="*.md" 2>/dev/null | head -20; echo "nf_repo_rebase_grep_exit=$?"
echo "REBASE_NEEDED_EXPLICIT_COUNT_NF_REPO:$(grep -rn 'REBASE-NEEDED' ~/nf-repo --include='*.md' 2>/dev/null | wc -l)"
echo "=== UNIT ==="
cd ~/nf-repo/builds/demo82 || exit 1
node test3.mjs > /tmp/unit-ee1419.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1419.log | tail -5
tail -5 /tmp/unit-ee1419.log
echo "=== RECON+UNIT DONE ==="
