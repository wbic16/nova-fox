#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== PILLAR DELTA demo99 -> demo100 ==="
for f in world.js game3.js test3.mjs cdp_test3.mjs build3.py page3.html index.html; do
  if cmp -s builds/demo99/$f builds/demo100/$f; then echo "$f IDENTICAL"; else echo "$f DIFF lines=$(diff builds/demo99/$f builds/demo100/$f | wc -l)"; fi
done
echo "--- world.js diff ---"; diff builds/demo99/world.js builds/demo100/world.js
echo "--- game3.js diff ---"; diff builds/demo99/game3.js builds/demo100/game3.js
echo "--- test3 diff keyword ---"; diff builds/demo99/test3.mjs builds/demo100/test3.mjs | grep -i -E "fox vision|familiar|subspace|monsterVisible|phase" ; echo "test_keyword_exit=$?"
echo "--- delta keyword sweep world+game3 ---"
diff builds/demo99/world.js builds/demo100/world.js > /tmp/dw.diff; diff builds/demo99/game3.js builds/demo100/game3.js > /tmp/dg.diff
for kw in "fox vision" familiar subspace monsterVisible phase pillar pale; do echo "$kw world=$(grep -ci "$kw" /tmp/dw.diff) game3=$(grep -ci "$kw" /tmp/dg.diff)"; grep -i "$kw" /tmp/dw.diff /tmp/dg.diff; done
echo "--- monsterVisible in demo100 world.js with pillar branch ---"
grep -n "monsterVisible" builds/demo100/world.js builds/demo100/game3.js
ln=$(grep -n "monsterVisible" builds/demo100/world.js | head -1 | cut -d: -f1); sed -n "$((ln-2)),$((ln+50))p" builds/demo100/world.js
echo "--- same in demo99 ---"
ln=$(grep -n "monsterVisible" builds/demo99/world.js | head -1 | cut -d: -f1); sed -n "$((ln-2)),$((ln+50))p" builds/demo99/world.js
echo "=== DONE ==="
