#!/bin/bash
set +e
echo "=== RECON EE1411 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | tail -5
echo "HEAD:$(git rev-parse HEAD)"
echo "ORIGIN_EXO:$(git rev-parse origin/exo)"
echo "LSREMOTE:$(git ls-remote origin exo | awk '{print $1}')"
echo "EXPECTED:a8e152aba2ff0eb12135f1845c8b96f059cd914c"
git log --oneline -3
echo "--- demo81 present ---"
ls -d builds/demo81 2>&1
ls builds/demo81 2>&1 | head -20
echo "--- index sha ---"
sha256sum builds/demo81/index.html 2>&1
echo "--- NF_SHIP_EE count ---"
grep -o "NF_SHIP_EE:1405" builds/demo81/index.html 2>/dev/null | wc -l
grep -o "NF_SHIP_EE:[0-9]*" builds/demo81/index.html 2>/dev/null | sort | uniq -c
echo "--- tracked dirty count ---"
git status --porcelain | grep -v '^??' | wc -l
git status --porcelain | head -30
echo "--- REBASE-NEEDED grep hub nf-repo ---"
grep -rn "REBASE-NEEDED" ~/nf-repo --include="*.md" 2>/dev/null | head -20; echo "nf_repo_rebase_grep_exit=$?"
echo "REBASE_NEEDED_EXPLICIT_COUNT_NF_REPO:$(grep -rn 'REBASE-NEEDED' ~/nf-repo --include='*.md' 2>/dev/null | wc -l)"
echo "REBASE_NEEDED_EXPLICIT_COUNT_HOME_MD:$(grep -rn 'REBASE-NEEDED' ~ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
echo "=== UNIT ==="
cd ~/nf-repo/builds/demo81 || exit 1
node test3.mjs > /tmp/unit-ee1411.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1411.log | tail -5
tail -5 /tmp/unit-ee1411.log
echo "=== RECON+UNIT DONE ==="
