#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== BUILD EE1543 demo101 ==="
date -Is; python3 -c "import time; n=int(time.time()); print('EE_NOW', (n-1795327200)//420+1)"
echo "HEAD_before=$(git rev-parse HEAD)"
if [ -e builds/demo101 ]; then echo "ABORT demo101 already exists"; exit 3; fi
cp -a builds/demo100 builds/demo101; echo "copy_exit=$?"
ls builds/demo101 | head -30
python3 /tmp/edit-harness-1543.py builds/demo101/cdp_test3.mjs; echo "edit_exit=$?"
echo "--- syntax check ---"
node --check builds/demo101/cdp_test3.mjs; echo "node_check_exit=$?"
echo "--- remaining 4242 in demo101 cdp_test3.mjs ---"
grep -n "4242" builds/demo101/cdp_test3.mjs; echo "grep4242_exit=$?"
echo "--- diff demo100 vs demo101 cdp_test3.mjs ---"
diff -u builds/demo100/cdp_test3.mjs builds/demo101/cdp_test3.mjs; echo "diff_exit=$?"
echo "--- game-bytes-identical proof: recursive diff excluding cdp_test3.mjs ---"
diff -rq builds/demo100 builds/demo101; echo "diff_rq_exit=$?"
echo "--- per-file sha256 demo100 vs demo101 (excluding cdp_test3.mjs) ---"
(cd builds/demo100 && find . -type f ! -name cdp_test3.mjs -print0 | sort -z | xargs -0 sha256sum) > /tmp/d100.sha; echo "d100_exit=$?"
(cd builds/demo101 && find . -type f ! -name cdp_test3.mjs -print0 | sort -z | xargs -0 sha256sum) > /tmp/d101.sha; echo "d101_exit=$?"
diff /tmp/d100.sha /tmp/d101.sha; echo "sha_diff_exit=$?"
echo "files_compared=$(wc -l < /tmp/d100.sha)"
sha256sum builds/demo100/cdp_test3.mjs builds/demo101/cdp_test3.mjs
echo "--- demo101 index ---"
ls -l builds/demo101/index.html; sha256sum builds/demo101/index.html; wc -c builds/demo101/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo101/index.html | sort | uniq -c
echo "valued_token_count=$(grep -o 'NF_SHIP_EE:1532' builds/demo101/index.html | wc -l)"
echo "=== DONE ==="
