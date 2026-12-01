#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== HARNESS DIFF demo100 -> demo101 ==="
diff builds/demo100/cdp_test3.mjs builds/demo101/cdp_test3.mjs; echo "harness_diff_exit=$?"
diff -rq builds/demo100 builds/demo101
echo "=== PILLAR DELTA demo99 -> demo100 ==="
for f in world.js game3.js test3.mjs cdp_test3.mjs build3.py page3.html; do if cmp -s builds/demo99/$f builds/demo100/$f; then echo "$f IDENTICAL"; else echo "$f DIFF lines=$(diff builds/demo99/$f builds/demo100/$f | wc -l)"; fi; done
diff builds/demo99/world.js builds/demo100/world.js > /tmp/dw1546.diff; diff builds/demo99/game3.js builds/demo100/game3.js > /tmp/dg1546.diff
cat /tmp/dw1546.diff; echo "--- game3 delta ---"; cat /tmp/dg1546.diff
echo "--- delta keyword sweep ---"
for kw in "strike" "hint" "Shadow" "vanquish" "encounter" "fox" "vision" "familiar" "Keeper" "monsterVisible" "phase" "pillar" "cap"; do echo "$kw world=$(grep -ci "$kw" /tmp/dw1546.diff) game3=$(grep -ci "$kw" /tmp/dg1546.diff)"; done
grep -i -E "strike|hint|shadow|vanquish|encounter|vision|familiar|keeper" /tmp/dw1546.diff /tmp/dg1546.diff; echo "sweep_exit=$?"
echo "=== DONE ==="
