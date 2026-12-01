#!/bin/bash
set +e
for BN in 92 93 94; do
  F=/tmp/diag1486-$BN.txt
  echo "######## BUILD $BN ########"
  grep -n "E2E-SUMMARY\|FAIL" $F | head -20
  echo "--- crossHome lines ---"
  grep -n "crossHome\|crossed=\|attempt" $F | head -80
  echo "--- counts ---"
  echo "crossHome_mentions=$(grep -c crossHome $F)"
  echo "attempt_lines:"; grep -o "attempt [0-9]" $F | sort | uniq -c
  echo "crossed_true=$(grep -o 'crossed=true' $F | wc -l) crossed_false=$(grep -o 'crossed=false' $F | wc -l)"
  echo "timeout_mentions=$(grep -ci timeout $F) dead_mentions=$(grep -ci ' dead' $F) folded_mentions=$(grep -ci folded $F)"
done
echo "######## 94 FULL CONSOLE lines 200-322 ########"
cat -n /tmp/diag1486-94.txt | sed -n '200,322p'
echo "######## 93 FULL CONSOLE lines 200-316 ########"
cat -n /tmp/diag1486-93.txt | sed -n '200,316p'
