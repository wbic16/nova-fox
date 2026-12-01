#!/bin/bash
set +e
echo "=== DIAG2 ladder console context ==="
for bn in 64 65 66 62 59; do
  echo "----- build $bn ladder/economy lines -----"
  grep -n -E "ladder|economy|purse|credit|conversion" /tmp/nf1385/console-$bn.txt
done
echo "=== raw FAIL lines with cat -A tails (payload check) 65/66 ==="
grep -E "FAIL.*ladder" /tmp/nf1385/console-65.txt | cat -A | head -10
grep -E "FAIL.*ladder" /tmp/nf1385/console-66.txt | cat -A | head -10
echo "=== any lines after FAIL ladder in 65 (next 3 lines context) ==="
grep -n -A3 -B3 "FAIL" /tmp/nf1385/console-65.txt | head -60
echo "=== DIAG2 DONE ==="
