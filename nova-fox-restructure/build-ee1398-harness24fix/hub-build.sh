#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== guard: HEAD ==="
git rev-parse HEAD
if [ -e builds/demo79 ]; then echo "ABORT: demo79 already exists"; exit 3; fi
echo "=== copy demo78 -> demo79 ==="
cp -a builds/demo78 builds/demo79
echo "copy_exit=$?"
ls -d builds/demo79
echo "=== python edit cdp_test3.mjs ==="
python3 /tmp/hub-edit1398.py
echo "edit_exit=$?"
echo "=== node --check ==="
node --check builds/demo79/cdp_test3.mjs; echo "check_exit=$?"
echo "=== diff -rq demo78 demo79 ==="
diff -rq builds/demo78 builds/demo79; echo "diffrq_exit=$?"
echo "=== diff -u (full) ==="
diff -u builds/demo78/cdp_test3.mjs builds/demo79/cdp_test3.mjs > /tmp/diff1398.txt; echo "diff_exit=$?"
wc -l /tmp/diff1398.txt; cat /tmp/diff1398.txt
echo "=== index.html sha256 + NF_SHIP_EE ==="
sha256sum builds/demo79/index.html builds/demo78/index.html
grep -c "NF_SHIP_EE:1390" builds/demo79/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo79/index.html
