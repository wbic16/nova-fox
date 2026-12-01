#!/bin/bash
set +e
echo "=== DIAG1 EE1575 RECON + #117 CONSOLE ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -5
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "demo110_index_sha=$(sha256sum builds/demo110/index.html 2>/dev/null)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo110/index.html | sort | uniq -c
echo "--- /tmp/e2e117-console.txt ---"
ls -l /tmp/e2e117-console.txt 2>&1
if [ -f /tmp/e2e117-console.txt ]; then
  echo "lines=$(wc -l < /tmp/e2e117-console.txt) bytes=$(wc -c < /tmp/e2e117-console.txt) sha=$(sha256sum /tmp/e2e117-console.txt)"
  grep -n "E2E-SUMMARY" /tmp/e2e117-console.txt
  echo "--- FAIL lines ---"
  grep -n "FAIL" /tmp/e2e117-console.txt
  echo "--- console: context grep ---"
  grep -n "console:" /tmp/e2e117-console.txt
  echo "--- raw lines 225-275 ---"
  sed -n '225,275p' /tmp/e2e117-console.txt
  echo "--- full FAIL detail search: resumes ---"
  grep -n -B3 -A3 "resumes unbroken" /tmp/e2e117-console.txt
else
  echo "MISSING /tmp/e2e117-console.txt"
fi
echo "=== DIAG1 DONE ==="
