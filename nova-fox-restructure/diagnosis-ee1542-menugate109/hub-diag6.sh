#!/bin/bash
set +e
echo "=== CORRECTED CHECK-NAME SETS ==="
for BN in 106 107 108 109; do grep -E "(ok|FAIL)  " /tmp/diag1542-$BN.txt | sed -E 's/^.*(ok|FAIL)  //; s/ +$//' | sort > /tmp/n$BN.names; echo "$BN names=$(wc -l < /tmp/n$BN.names) ok=$(grep -c '  ok  ' /tmp/diag1542-$BN.txt) fail=$(grep -c 'FAIL  ' /tmp/diag1542-$BN.txt)"; done
for PAIR in "107 109" "106 109" "108 109" "107 108"; do set -- $PAIR; echo "names diff $1 vs $2:"; diff /tmp/n$1.names /tmp/n$2.names; echo "exit=$?"; done
echo "--- durations recap ---"
for BN in 106 107 108 109; do python3 -c "import json; d=json.load(open('/tmp/diag1542-$BN.json')); print($BN, d.get('result'), d.get('duration'))"; done
echo "=== DONE ==="
