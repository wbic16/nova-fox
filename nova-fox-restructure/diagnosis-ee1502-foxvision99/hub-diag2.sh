#!/bin/bash
set +e
for BN in 98 99; do
  F=/tmp/diag1502-$BN.txt
  echo "######## BUILD $BN ########"
  grep -n "E2E-SUMMARY\|FAIL\|E2E-BEGIN" $F | head -30
  echo "--- fox vision section (grep -n) ---"
  grep -n -i "fox vision\|keeper\|out of phase\|phase" $F | head -80
  echo "--- counts ---"
  echo "ok_lines=$(grep -c '^ok\| ok ' $F) fail_lines=$(grep -c FAIL $F)"
done
echo "######## 99 fox-vision context +-40 around failing check ########"
N=$(grep -n "out of phase, the Keeper is not seen" /tmp/diag1502-99.txt | head -1 | cut -d: -f1); echo "fail_line=$N"
if [ -n "$N" ]; then S=$((N-45)); [ $S -lt 1 ] && S=1; E=$((N+25)); cat -n /tmp/diag1502-99.txt | sed -n "${S},${E}p"; fi
echo "######## 98 fox-vision context +-45 ########"
N98=$(grep -n "out of phase, the Keeper is not seen" /tmp/diag1502-98.txt | head -1 | cut -d: -f1); echo "pass_line=$N98"
if [ -n "$N98" ]; then S=$((N98-45)); [ $S -lt 1 ] && S=1; E=$((N98+25)); cat -n /tmp/diag1502-98.txt | sed -n "${S},${E}p"; fi
echo "######## 99 full console ########"
cat -n /tmp/diag1502-99.txt
