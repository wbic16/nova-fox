#!/bin/bash
set +e
echo "=== VERIFY EE1559 demo107 START ==="
cd ~/nf-repo || exit 1
echo "--- node --check ---"
node --check builds/demo107/cdp_test3.mjs; echo "node_check_exit=$?"
echo "--- diff -rq demo105 vs demo107 ---"
diff -rq builds/demo105 builds/demo107; echo "diffrq_exit=$?"
echo "--- unified diff cdp_test3.mjs (stat) ---"
diff -u builds/demo105/cdp_test3.mjs builds/demo107/cdp_test3.mjs > /tmp/demo107.diff; echo "diff_lines=$(wc -l < /tmp/demo107.diff)"
grep -c '^+' /tmp/demo107.diff; grep -c '^-' /tmp/demo107.diff
cat /tmp/demo107.diff
echo "--- game byte hashes demo105 vs demo107 ---"
for f in game3.js world.js test3.mjs build3.py index.html page3.html; do
  a=$(sha256sum builds/demo105/$f 2>/dev/null | cut -d' ' -f1); b=$(sha256sum builds/demo107/$f 2>/dev/null | cut -d' ' -f1)
  if [ "$a" = "$b" ]; then echo "$f IDENTICAL $a"; else echo "$f DIFFER demo105=$a demo107=$b"; fi
done
echo "--- NF_SHIP_EE demo107 ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo107/index.html | sort | uniq -c
grep -c "NF_SHIP_EE" builds/demo107/index.html
echo "demo107_index_sha=$(sha256sum builds/demo107/index.html) bytes=$(stat -c %s builds/demo107/index.html)"
echo "--- git status ---"
git status --porcelain | head -20
echo "=== VERIFY DONE ==="
