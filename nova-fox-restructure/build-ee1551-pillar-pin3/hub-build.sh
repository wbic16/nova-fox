#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== BUILD EE1551 demo103 ==="
date -Is; python3 -c "import time; n=int(time.time()); print('EE_NOW', (n-1795327200)//420+1)"
echo "HEAD_before=$(git rev-parse HEAD)"
if [ "$(git rev-parse HEAD)" != "f3aaf6dd530ab4ba20d0cbd69ab45a40de526813" ]; then echo "ABORT unexpected HEAD"; exit 4; fi
if [ -e builds/demo103 ]; then echo "ABORT demo103 already exists"; exit 3; fi
cp -a builds/demo102 builds/demo103; echo "copy_exit=$?"
python3 /tmp/edit-harness-1551.py builds/demo103/cdp_test3.mjs; echo "edit_exit=$?"
echo "--- syntax check ---"
node --check builds/demo103/cdp_test3.mjs; echo "node_check_exit=$?"
echo "--- guard reset gone? ---"
grep -c 'boss.state = "guard"' builds/demo103/cdp_test3.mjs; echo "grep_exit=$?"
echo "--- diff demo102 vs demo103 cdp_test3.mjs ---"
diff -u builds/demo102/cdp_test3.mjs builds/demo103/cdp_test3.mjs; echo "diff_exit=$?"
echo "--- game-bytes-identical proof: recursive diff ---"
diff -rq builds/demo102 builds/demo103; echo "diff_rq_exit=$?"
echo "--- per-file sha256 demo102 vs demo103 (excluding cdp_test3.mjs) ---"
(cd builds/demo102 && find . -type f ! -name cdp_test3.mjs -print0 | sort -z | xargs -0 sha256sum) > /tmp/d102.sha; echo "d102_exit=$?"
(cd builds/demo103 && find . -type f ! -name cdp_test3.mjs -print0 | sort -z | xargs -0 sha256sum) > /tmp/d103.sha; echo "d103_exit=$?"
diff /tmp/d102.sha /tmp/d103.sha; echo "sha_diff_exit=$?"
echo "files_compared=$(wc -l < /tmp/d102.sha)"
sha256sum builds/demo102/cdp_test3.mjs builds/demo103/cdp_test3.mjs
echo "--- demo103 index ---"
ls -l builds/demo103/index.html; sha256sum builds/demo103/index.html; wc -c builds/demo103/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo103/index.html | sort | uniq -c
echo "valued_token_count=$(grep -o 'NF_SHIP_EE:1532' builds/demo103/index.html | wc -l)"
echo "=== DONE ==="
