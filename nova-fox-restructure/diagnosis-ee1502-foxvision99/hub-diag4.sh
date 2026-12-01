#!/bin/bash
set +e
echo "=== normalized console diff 98 vs 99 (timestamps stripped) ==="
sed -E 's/^\[[^]]+\] //' /tmp/diag1502-98.txt > /tmp/n1502-98.txt
sed -E 's/^\[[^]]+\] //' /tmp/diag1502-99.txt > /tmp/n1502-99.txt
diff /tmp/n1502-98.txt /tmp/n1502-99.txt
echo "=== diff line count ==="
diff /tmp/n1502-98.txt /tmp/n1502-99.txt | wc -l
echo "=== check-name sets diff (ok/FAIL lines only, sorted) ==="
grep -E "^(ok|FAIL|  FAIL)" /tmp/n1502-98.txt | sort > /tmp/c98.txt; grep -E "^(ok|FAIL|  FAIL)" /tmp/n1502-99.txt | sort > /tmp/c99.txt; diff /tmp/c98.txt /tmp/c99.txt | head -60
echo "=== any preceding anomaly words in 99 vs 98 ==="
for w in timeout Timeout error Error dead folded crossed=false exception; do echo "$w 98=$(grep -c $w /tmp/diag1502-98.txt) 99=$(grep -c $w /tmp/diag1502-99.txt)"; done
echo "=== crossHome accounting ==="
for BN in 98 99; do echo "build $BN:"; grep -c "exit crossed=false" /tmp/diag1502-$BN.txt; grep "exit crossed=" /tmp/diag1502-$BN.txt; done
