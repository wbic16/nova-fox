#!/bin/bash
set +e
echo "=== DIAG EE1445-1 RECON + CONSOLE83 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "BRANCH:$(git rev-parse --abbrev-ref HEAD)"
git fetch origin exo 2>&1 | tail -3
echo "HEAD:$(git rev-parse HEAD)"
echo "ORIGIN_EXO:$(git rev-parse origin/exo)"
echo "LSREMOTE:$(git ls-remote origin exo | awk '{print $1}')"
git log --oneline -5
echo "TRACKED_DIRTY:$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- diff demo86 vs demo88 ---"
diff -rq builds/demo86 builds/demo88; echo "diff_rq_exit=$?"
echo "--- per-file sha demo86 vs demo88 (key files) ---"
for f in index.html game3.js world.js cdp_test3.mjs test3.mjs; do echo "$f demo86:$(sha256sum builds/demo86/$f 2>&1 | awk '{print $1}') demo88:$(sha256sum builds/demo88/$f 2>&1 | awk '{print $1}')"; done
echo "--- full diff demo86 vs demo88 cdp_test3.mjs ---"
diff -u builds/demo86/cdp_test3.mjs builds/demo88/cdp_test3.mjs; echo "cdp_diff_exit=$?"
echo "--- check() semantics demo88 ---"
grep -n "function check" builds/demo88/cdp_test3.mjs | head
sed -n '1,120p' builds/demo88/cdp_test3.mjs | grep -n -A 12 "function check" 
grep -n "check =" builds/demo88/cdp_test3.mjs | head
echo "--- slope check lines 2025,2060 demo88 ---"
sed -n '2025,2060p' builds/demo88/cdp_test3.mjs
echo "--- slope check lines demo86 same range ---"
sed -n '2025,2060p' builds/demo86/cdp_test3.mjs
echo "--- console files ---"
ls -la /tmp/nf1443-console.txt /var/lib/jenkins/jobs/nova-fox-e2e/builds/83/log 2>&1
wc -l /tmp/nf1443-console.txt 2>&1; wc -l /var/lib/jenkins/jobs/nova-fox-e2e/builds/83/log 2>&1
echo "DIAG1_DONE"
