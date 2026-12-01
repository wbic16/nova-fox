#!/bin/bash
set +e
echo "=== CONSOLE DIFF 107 vs 108 ==="
ls -l /tmp/diag1539-107.txt /tmp/diag1539-108.txt
echo "--- 108 FAIL lines ---"; grep -n "FAIL" /tmp/diag1539-108.txt
echo "--- 107 FAIL lines ---"; grep -n "FAIL" /tmp/diag1539-107.txt; echo "grep107_exit=$?"
echo "--- summaries ---"; grep -n -i "passed\|E2E-SUMMARY\|SUCCESS\|FAILURE" /tmp/diag1539-107.txt | tail -20; echo ---; grep -n -i "passed\|E2E-SUMMARY\|SUCCESS\|FAILURE" /tmp/diag1539-108.txt | tail -20
echo "--- fox vision section 107 ---"; grep -n "fox vision" /tmp/diag1539-107.txt
echo "--- fox vision section 108 ---"; grep -n "fox vision" /tmp/diag1539-108.txt
echo "--- normalized diff (timestamps, tree, port, build num stripped) ---"
norm() { sed -E 's/[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:.+Z-]+//g; s/demo99/demoX/g; s/demo100/demoX/g; s/959[0-9]/PORT/g; s/#10[78]/#N/g; s/build (107|108)/build N/g' "$1"; }
norm /tmp/diag1539-107.txt > /tmp/diag1539-107.norm; norm /tmp/diag1539-108.txt > /tmp/diag1539-108.norm
diff /tmp/diag1539-107.norm /tmp/diag1539-108.norm > /tmp/diag1539.diff; echo "diff_lines=$(wc -l < /tmp/diag1539.diff)"; cat /tmp/diag1539.diff
echo "--- sorted check names diff ---"
grep -E "^(ok|FAIL) " /tmp/diag1539-107.txt | sed -E 's/^(ok|FAIL) //' | sort > /tmp/c107.names; grep -E "^(ok|FAIL) " /tmp/diag1539-108.txt | sed -E 's/^(ok|FAIL) //' | sort > /tmp/c108.names; diff /tmp/c107.names /tmp/c108.names; echo "names_diff_exit=$?"
wc -l /tmp/c107.names /tmp/c108.names
echo "--- anomaly counts ---"
for w in timeout crossed=false folded dead error Error exception; do echo "$w 107=$(grep -c "$w" /tmp/diag1539-107.txt) 108=$(grep -c "$w" /tmp/diag1539-108.txt)"; done
echo "--- context around failing line in 108 (20 lines) ---"
grep -n "beyond subspace range" /tmp/diag1539-108.txt
ln=$(grep -n "beyond subspace range" /tmp/diag1539-108.txt | head -1 | cut -d: -f1); sed -n "$((ln-25)),$((ln+15))p" /tmp/diag1539-108.txt
echo "=== DONE ==="
