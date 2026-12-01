#!/bin/bash
set +e
echo "=== RECON EE1435 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "BRANCH:$(git rev-parse --abbrev-ref HEAD)"
git fetch origin exo 2>&1 | tail -5
echo "HEAD:$(git rev-parse HEAD)"
echo "ORIGIN_EXO:$(git rev-parse origin/exo)"
echo "LSREMOTE:$(git ls-remote origin exo | awk '{print $1}')"
echo "EXPECTED:d941342774b2769d79ab49fb76e247370370e5e8"
git log --oneline -3
echo "--- demo85 present ---"
ls -d builds/demo85 2>&1
echo "--- index sha ---"
sha256sum builds/demo85/index.html 2>&1
echo "EXPECTED_SHA:a46482dcab148d58296dc2fe2dc787186d8b965e96e2cffaf0d5c9169bb99a46"
echo "--- NF_SHIP_EE count ---"
grep -o "NF_SHIP_EE:1427" builds/demo85/index.html 2>/dev/null | wc -l
grep -o "NF_SHIP_EE:[0-9]*" builds/demo85/index.html 2>/dev/null | sort | uniq -c
echo "--- tracked dirty count ---"
git status --porcelain | grep -v '^??' | wc -l
git status --porcelain | head -30
echo "--- REBASE-NEEDED grep hub nf-repo top-level *.md ---"
grep -n "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | head -20; echo "top_md_rebase_grep_exit=$?"
echo "REBASE_NEEDED_COUNT_TOP_MD:$(grep -h 'REBASE-NEEDED' ~/nf-repo/*.md 2>/dev/null | wc -l)"
ls ~/nf-repo/*.md 2>/dev/null
echo "=== UNIT ==="
cd ~/nf-repo/builds/demo85 || exit 1
node test3.mjs > /tmp/unit-ee1435.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1435.log | tail -5
tail -5 /tmp/unit-ee1435.log
echo "=== RECON+UNIT DONE ==="
