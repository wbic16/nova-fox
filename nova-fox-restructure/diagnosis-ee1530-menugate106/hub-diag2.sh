#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== NORMALIZED CONSOLE DIFF 105 vs 106 ==="
norm() { sed -E 's/^\[[^]]+\] //; s/demo99/demoXX/g; s/demo100/demoXX/g; s/9595/PORT/g' "$1"; }
norm /tmp/diag1530-105.txt > /tmp/n105.txt; norm /tmp/diag1530-106.txt > /tmp/n106.txt
diff /tmp/n105.txt /tmp/n106.txt; echo "diff_lines=$(diff /tmp/n105.txt /tmp/n106.txt | wc -l)"
echo "--- check-name sets ---"
grep -oE "(ok|FAIL)  .*" /tmp/n105.txt | sed 's/^ok  //;s/^FAIL  //' | sort > /tmp/names105.txt
grep -oE "(ok|FAIL)  .*" /tmp/n106.txt | sed 's/^ok  //;s/^FAIL  //' | sort > /tmp/names106.txt
diff /tmp/names105.txt /tmp/names106.txt; echo "names_diff_exit=$?"
echo "counts: 105 ok=$(grep -c '^.*ok  ' /tmp/diag1530-105.txt) fail105:"; grep -E "FAIL" /tmp/diag1530-105.txt
echo "106 FAIL lines:"; grep -nE "FAIL" /tmp/diag1530-106.txt
echo "summaries:"; grep -E "E2E-SUMMARY|E2E-BEGIN" /tmp/diag1530-105.txt /tmp/diag1530-106.txt
echo "anomaly counts 105/106:"; for w in timeout crossed=false folded ERROR Exception; do echo "$w 105=$(grep -c "$w" /tmp/diag1530-105.txt) 106=$(grep -c "$w" /tmp/diag1530-106.txt)"; done
echo "--- menu section context in 106 (lines around menu checks) ---"
grep -n "menu:" /tmp/diag1530-106.txt | head -30
echo "--- menu section context in 105 ---"
grep -n "menu:" /tmp/diag1530-105.txt | head -30
echo "=== MENU CHECK CODE in builds/demo99/cdp_test3.mjs ==="
grep -n "menu:\|new game asks\|keeping playing\|disarms the gate" builds/demo99/cdp_test3.mjs | head -20
echo "=== DONE ==="
