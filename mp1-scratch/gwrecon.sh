#!/bin/bash
echo "=== w3 start scripts in /tmp ==="; ls /tmp/w3-* 2>/dev/null; cat /tmp/w3-sq-start.sh 2>/dev/null; cat /tmp/w3-gw-start.sh 2>/dev/null
echo "=== w3-gw/world ==="; ls -la /home/wbic16/w3-gw/world/ /home/wbic16/w3-gw/world/.sq/ 2>/dev/null
echo "=== sq binary ==="; ls /home/wbic16/.cargo/bin/ | grep -i sq; ls /home/wbic16/w3-gw/sq.log && cat /home/wbic16/w3-gw/sq.log
echo "=== running sq/gateway procs ==="; ps aux | grep -E "sq |gateway" | grep -v grep | head -6
