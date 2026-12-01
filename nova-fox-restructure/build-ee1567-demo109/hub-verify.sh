#!/bin/bash
set +e
echo "=== VERIFY EE1567 demo109 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "--- node --check ---"
node --check builds/demo109/cdp_test3.mjs; echo "node_check_exit=$?"
echo "--- diff -rq demo108 vs demo109 ---"
diff -rq builds/demo108 builds/demo109; echo "diffrq_exit=$?"
echo "--- unified diff cdp_test3.mjs (stat) ---"
diff -u builds/demo108/cdp_test3.mjs builds/demo109/cdp_test3.mjs > /tmp/demo109.diff; echo "diff_lines=$(wc -l < /tmp/demo109.diff)"
grep -c '^+' /tmp/demo109.diff; grep -c '^-' /tmp/demo109.diff
cat /tmp/demo109.diff
echo "--- game byte hashes demo108 vs demo109 ---"
for f in game3.js world.js test3.mjs build3.py index.html page3.html; do
  a=$(sha256sum builds/demo108/$f 2>/dev/null | cut -d' ' -f1); b=$(sha256sum builds/demo109/$f 2>/dev/null | cut -d' ' -f1)
  if [ "$a" = "$b" ]; then echo "$f IDENTICAL $a"; else echo "$f DIFFER demo108=$a demo109=$b"; fi
done
echo "--- NF_SHIP_EE demo109 ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo109/index.html | sort | uniq -c
echo "demo109_index_sha=$(sha256sum builds/demo109/index.html) bytes=$(stat -c %s builds/demo109/index.html)"
echo "demo108_index_sha=$(sha256sum builds/demo108/index.html) bytes=$(stat -c %s builds/demo108/index.html)"
echo "--- new strings present in demo109 harness ---"
grep -n "all 28 Joy beats ready\|BEAT-dance\|foxSnapBefore" builds/demo109/cdp_test3.mjs
echo "--- assertion unchanged check ---"
grep -n "PASS..s+crossed" builds/demo109/cdp_test3.mjs
echo "--- git status ---"
git status --porcelain | head -20
echo "=== VERIFY DONE ==="
