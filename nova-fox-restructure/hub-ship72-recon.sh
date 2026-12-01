#!/bin/bash
set +e
cd ~/nf-gfix || exit 1
echo "branch=$(git branch --show-current) HEAD=$(git rev-parse HEAD)"
echo "status:"; git status --porcelain | head -50
echo "=== git show d485d6c ==="
git show d485d6c --stat | head -n 120
echo "=== git show d485d6c diff (non-binary names) ==="
git show d485d6c | head -n 200
echo "=== ls-remote exo ==="
git fetch origin exo 2>&1; echo fetch_exit=$?
git ls-remote origin exo
echo "origin/exo=$(git rev-parse origin/exo 2>/dev/null)"
echo "=== current stamp sources ==="
grep -rn "NF_SHIP_EE" builds/demo72/game3.js builds/demo72/page3.html | head -20
grep -o "Nova Fox (EE[0-9]*)" builds/demo72/page3.html | head -3
ls builds/demo72/assets/ 2>/dev/null
echo "assets1315_count=$(ls builds/demo72/assets/1315 2>/dev/null | wc -l)"
ls -la builds/demo72/index.html builds/demo72/lite.html 2>/dev/null; sha256sum builds/demo72/index.html builds/demo72/lite.html 2>/dev/null
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) now=$(date -Is) unix=$(date +%s)"
echo "=== DONE RECON ==="
