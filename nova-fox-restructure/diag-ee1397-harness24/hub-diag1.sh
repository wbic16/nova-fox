#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== HEAD ==="
git rev-parse HEAD
git log --oneline -3
echo "=== git show 9268242 --stat ==="
git show --stat 92682420128ac7fb9410793a499fb5cd679754cf | head -n 60
echo "=== git show 9268242 full diff (cdp only expected) ==="
git show 92682420128ac7fb9410793a499fb5cd679754cf | head -n 400
echo "=== diff demo77 vs demo78 cdp_test3.mjs : diffstat ==="
diff -u builds/demo77/cdp_test3.mjs builds/demo78/cdp_test3.mjs > /tmp/diag1397-diff.txt; echo "diff_exit=$?"
wc -l /tmp/diag1397-diff.txt; cat /tmp/diag1397-diff.txt
echo "=== diff -rq demo77 demo78 ==="
diff -rq builds/demo77 builds/demo78 | head -n 50
echo "=== sha256 cdp both ==="
sha256sum builds/demo77/cdp_test3.mjs builds/demo78/cdp_test3.mjs builds/demo77/index.html builds/demo78/index.html
echo "=== check() definition demo78 (first 80 lines) ==="
sed -n '1,90p' builds/demo78/cdp_test3.mjs
echo "=== waitFor definition ==="
grep -n "waitFor" builds/demo78/cdp_test3.mjs | head -n 20
sed -n '230,260p' builds/demo78/cdp_test3.mjs
