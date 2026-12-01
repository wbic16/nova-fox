#!/bin/bash
set +e
echo "=== RECON EE1443 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "BRANCH:$(git rev-parse --abbrev-ref HEAD)"
git fetch origin exo 2>&1 | tail -5
echo "HEAD:$(git rev-parse HEAD)"
echo "ORIGIN_EXO:$(git rev-parse origin/exo)"
echo "LSREMOTE:$(git ls-remote origin exo | awk '{print $1}')"
echo "EXPECTED:d80111da4e06dc61d92b0033f3c1f063c6542b24"
git log --oneline -3
echo "--- demo88 present ---"
ls -d builds/demo88 2>&1
echo "--- index sha ---"
sha256sum builds/demo88/index.html 2>&1
echo "EXPECTED_SHA:10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735"
echo "--- NF_SHIP_EE count ---"
grep -o "NF_SHIP_EE:1440" builds/demo88/index.html 2>/dev/null | wc -l
grep -o "NF_SHIP_EE:[0-9]*" builds/demo88/index.html 2>/dev/null | sort | uniq -c
echo "NF_SHIP_EE1440_COUNT:$(grep -o 'NF_SHIP_EE:1440' builds/demo88/index.html 2>/dev/null | wc -l)"
echo "--- tracked dirty count ---"
git status --porcelain | grep -v '^??' | wc -l
git status --porcelain | head -30
echo "--- REBASE-NEEDED grep hub nf-repo top-level *.md ---"
grep -n "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | head -20; echo "top_md_rebase_grep_exit=$?"
echo "REBASE_NEEDED_COUNT_TOP_MD:$(grep -h 'REBASE-NEEDED' ~/nf-repo/*.md 2>/dev/null | wc -l)"
ls ~/nf-repo/*.md 2>/dev/null
echo "--- code readback L2043-2049 demo88/cdp_test3.mjs ---"
sed -n '2043,2049p' builds/demo88/cdp_test3.mjs
echo "--- slope line checks ---"
grep -n "slopeOut" builds/demo88/cdp_test3.mjs | head -20
echo "=== UNIT ==="
cd ~/nf-repo/builds/demo88 || exit 1
node test3.mjs > /tmp/unit-ee1443.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1443.log | tail -5
tail -5 /tmp/unit-ee1443.log
echo "=== RECON+UNIT DONE ==="
