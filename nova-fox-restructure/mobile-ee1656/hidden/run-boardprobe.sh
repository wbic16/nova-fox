#!/bin/bash
cd /home/wbic16
nohup node /home/wbic16/boardprobe.mjs > /home/wbic16/nf-mobile-diag/boardprobe.log 2>&1 &
echo started $!
sleep 75
cat /home/wbic16/nf-mobile-diag/boardprobe.log
echo "=== touchprobe-360 ==="
cat ~/nf-mobile-diag/shots/touchprobe-360.json 2>/dev/null
tail -c 1500 ~/nf-mobile-diag/touch2.log
