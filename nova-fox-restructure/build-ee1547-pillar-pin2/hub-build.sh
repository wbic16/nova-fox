#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== BUILD EE1547 demo102 ==="
date -Is; python3 -c "import time; n=int(time.time()); print('EE_NOW', (n-1795327200)//420+1)"
echo "HEAD_before=$(git rev-parse HEAD)"
if [ -e builds/demo102 ]; then echo "ABORT demo102 already exists"; exit 3; fi
cp -a builds/demo101 builds/demo102; echo "copy_exit=$?"
ls builds/demo102 | head -30
python3 /tmp/edit-harness-1547.py builds/demo102/cdp_test3.mjs; echo "edit_exit=$?"
echo "--- syntax check ---"
node --check builds/demo102/cdp_test3.mjs; echo "node_check_exit=$?"
echo "--- diff demo101 vs demo102 cdp_test3.mjs ---"
diff -u builds/demo101/cdp_test3.mjs builds/demo102/cdp_test3.mjs; echo "diff_exit=$?"
echo "--- game-bytes-identical proof: recursive diff ---"
diff -rq builds/demo101 builds/demo102; echo "diff_rq_exit=$?"
echo "--- per-file sha256 demo101 vs demo102 (excluding cdp_test3.mjs) ---"
(cd builds/demo101 && find . -type f ! -name cdp_test3.mjs -print0 | sort -z | xargs -0 sha256sum) > /tmp/d101.sha; echo "d101_exit=$?"
(cd builds/demo102 && find . -type f ! -name cdp_test3.mjs -print0 | sort -z | xargs -0 sha256sum) > /tmp/d102.sha; echo "d102_exit=$?"
diff /tmp/d101.sha /tmp/d102.sha; echo "sha_diff_exit=$?"
echo "files_compared=$(wc -l < /tmp/d101.sha)"
sha256sum builds/demo101/cdp_test3.mjs builds/demo102/cdp_test3.mjs
echo "--- demo102 index ---"
ls -l builds/demo102/index.html; sha256sum builds/demo102/index.html; wc -c builds/demo102/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo102/index.html | sort | uniq -c
echo "valued_token_count=$(grep -o 'NF_SHIP_EE:1532' builds/demo102/index.html | wc -l)"
echo "=== DONE ==="
