#!/bin/bash
set +e
cd ~/nf-repo || exit 1
exec > /tmp/pillar_verify_out2.txt 2>&1
echo "=== pillar pattern counts demo103 test3.mjs ==="
grep -c "pillar:" builds/demo103/test3.mjs
grep -c "check('pillar:" builds/demo103/test3.mjs
grep -c 'check("pillar:' builds/demo103/test3.mjs
grep -n "pillar:" builds/demo103/test3.mjs | head -50
echo "=== demo100 vs demo99 hand files numstat ==="
for f in world.js game3.js test3.mjs cdp_test3.mjs index.html; do
  echo "--- $f ---"
  diff <(cat builds/demo99/$f 2>/dev/null) <(cat builds/demo100/$f 2>/dev/null) | grep -c '^>'
  diff <(cat builds/demo99/$f 2>/dev/null) <(cat builds/demo100/$f 2>/dev/null) | grep -c '^<'
done
echo "=== git diff demo99tree..demo100 for same paths not applicable (different dirs); line counts ==="
wc -l builds/demo99/world.js builds/demo100/world.js builds/demo99/game3.js builds/demo100/game3.js builds/demo99/test3.mjs builds/demo100/test3.mjs
echo "=== cdp_test3 hashes demo100-103 ==="
sha256sum builds/demo100/cdp_test3.mjs builds/demo101/cdp_test3.mjs builds/demo102/cdp_test3.mjs builds/demo103/cdp_test3.mjs
echo "=== demo104 commit files summary ==="
git diff-tree --no-commit-id --name-only -r 17256c9be6a85ff90c3555e73a642e07ef8d30ac | grep -v '^builds/demo104/' 
git diff --shortstat 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b 17256c9be6a85ff90c3555e73a642e07ef8d30ac
echo "=== END2 ==="
date +%s
