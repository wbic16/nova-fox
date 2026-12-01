#!/bin/bash
set +e
echo "=== DIAG EE1434-1 RECON+CONSOLE ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "BRANCH:$(git rev-parse --abbrev-ref HEAD)"
git fetch origin exo 2>&1 | tail -3
echo "HEAD:$(git rev-parse HEAD)"
echo "ORIGIN_EXO:$(git rev-parse origin/exo)"
echo "LSREMOTE:$(git ls-remote origin exo | awk '{print $1}')"
git log --oneline -3
echo "TRACKED_DIRTY:$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "REBASE_NEEDED_COUNT_TOP_MD:$(grep -h 'REBASE-NEEDED' ~/nf-repo/*.md 2>/dev/null | wc -l)"
ls ~/nf-repo/*.md
echo "--- demo85 index sha / NF_SHIP_EE ---"
sha256sum builds/demo85/index.html
echo "EXPECTED_SHA:a46482dcab148d58296dc2fe2dc787186d8b965e96e2cffaf0d5c9169bb99a46"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo85/index.html | sort | uniq -c
echo "NF_SHIP_EE_TOTAL:$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo85/index.html | wc -l)"
echo "--- console #80 file ---"
ls -la /tmp/nf1432-console.txt 2>&1
wc -l /tmp/nf1432-console.txt 2>&1
echo "--- #80 slope/carve/cross grep ---"
grep -n -i "slope probe\|carve\|cross\|portal.*slope\|rift" /tmp/nf1432-console.txt | head -120
echo "--- #80 all FAIL ---"
grep -n "FAIL" /tmp/nf1432-console.txt
echo "--- #80 summary ---"
grep -n "E2E-SUMMARY\|no page console" /tmp/nf1432-console.txt
echo "--- #80 lines 95-120 (portal regression) ---"
sed -n '95,120p' /tmp/nf1432-console.txt
echo "--- #80 lines 210-250 ---"
sed -n '210,250p' /tmp/nf1432-console.txt
echo "--- #80 undercut grep ---"
grep -n -i "undercut" /tmp/nf1432-console.txt; echo "undercut_exit=$?"
echo "--- #78 comparison (existing files) ---"
ls -la /tmp/e2e78-console.txt /tmp/e2e78-console-diag1426.txt /tmp/e2e75-console.txt /tmp/nf1419-console.txt /tmp/e2e77-console.txt 2>&1
for f in /tmp/e2e78-console.txt /tmp/e2e75-console.txt /tmp/nf1419-console.txt /tmp/e2e77-console.txt; do echo "== $f =="; grep -n "slope probe crosses\|E2E-SUMMARY" "$f" 2>&1; done
echo "--- #79 console if present ---"
ls -la /tmp/*79* /tmp/*1427*console* 2>&1 | head -20
grep -rn "slope probe crosses" /tmp/*79* 2>/dev/null | head
echo "DIAG1_DONE"
