#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo43 || exit 99
for r in "140,270" "780,800" "850,1000" "1075,1145" "1360,1420" "1585,1720" "1718,1800" "1895,1990"; do echo "===== LINES $r ====="; sed -n "${r}p" cdp_test3.mjs; done
echo "===== LOG CONTEXT strike/touch/vision/console ====="
grep -n -B2 -A2 "strike hint\|fox vision\|touch:\|console:" /tmp/item5-e2e-32.log | head -200
