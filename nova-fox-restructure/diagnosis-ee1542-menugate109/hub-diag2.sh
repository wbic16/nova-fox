#!/bin/bash
set +e
echo "=== CONSOLE COMPARISONS 106/107/108/109 ==="
for BN in 106 107 108 109; do echo "--- $BN FAIL lines ---"; grep -n "FAIL" /tmp/diag1542-$BN.txt; echo "--- $BN summary ---"; grep -n -i "passed\|E2E-SUMMARY" /tmp/diag1542-$BN.txt | tail -5; done
norm() { sed -E 's/[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:.+Z-]+//g; s/demo99/demoX/g; s/demo100/demoX/g; s/959[0-9]/PORT/g; s/#10[6789]/#N/g; s/build (106|107|108|109)/build N/g; s/\(106\)/(N)/g; s/\(107\)/(N)/g; s/\(108\)/(N)/g; s/\(109\)/(N)/g' "$1"; }
for BN in 106 107 108 109; do norm /tmp/diag1542-$BN.txt > /tmp/diag1542-$BN.norm; done
for PAIR in "107 109" "106 109" "107 108" "106 107" "108 109"; do set -- $PAIR; echo "--- normalized diff $1 vs $2 ---"; diff /tmp/diag1542-$1.norm /tmp/diag1542-$2.norm > /tmp/d.txt; echo "diff_lines=$(wc -l < /tmp/d.txt)"; cat /tmp/d.txt; done
echo "--- sorted check-name sets ---"
for BN in 106 107 108 109; do grep -E "^(ok|FAIL) " /tmp/diag1542-$BN.txt | sed -E 's/^(ok|FAIL) //; s/ +$//' | sort > /tmp/c$BN.names; echo "$BN names=$(wc -l < /tmp/c$BN.names)"; done
for PAIR in "107 109" "106 109" "108 109"; do set -- $PAIR; echo "names diff $1 vs $2:"; diff /tmp/c$1.names /tmp/c$2.names; echo "exit=$?"; done
echo "--- menu section each run ---"
for BN in 106 107 108 109; do echo "== $BN menu lines =="; grep -n "^ok menu:\|^FAIL menu:\|menu:" /tmp/diag1542-$BN.txt; done
echo "--- anomaly counts ---"
for w in timeout crossed=false folded dead; do echo "$w 106=$(grep -c "$w" /tmp/diag1542-106.txt) 107=$(grep -c "$w" /tmp/diag1542-107.txt) 108=$(grep -c "$w" /tmp/diag1542-108.txt) 109=$(grep -c "$w" /tmp/diag1542-109.txt)"; done
echo "--- crossHome lines ---"
for BN in 106 107 108 109; do echo "== $BN =="; grep -n "crossHome\|crossed" /tmp/diag1542-$BN.txt | head -30; done
echo "--- context around menu pair in 109 ---"
ln=$(grep -n "a new game asks first" /tmp/diag1542-109.txt | head -1 | cut -d: -f1); echo "line=$ln"; sed -n "$((ln-30)),$((ln+12))p" /tmp/diag1542-109.txt
echo "=== DONE ==="
