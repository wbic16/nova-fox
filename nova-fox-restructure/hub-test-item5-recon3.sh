#!/bin/bash
set -u
echo "=== parent chain of 9463 chrome (pid 2838255) ==="
pstree -sap 2838255 2>/dev/null | head -8
echo "=== node processes (harness/probe runners) ==="
ps -eo pid,ppid,lstart,etime,args | grep -E 'node .*\.mjs|node .*cdp|msg-serve|python3 .*\.py' | grep -v grep | head -20
echo "=== profile dir activity ==="
ls -la --time-style=full-iso /tmp/novafox3-cdp-nNhv8z 2>/dev/null | head -8
stat -c '%y %n' /tmp/novafox3-cdp-nNhv8z/Default/History 2>/dev/null || echo "no History file"
echo "=== what page does the 9463 chrome show? ==="
curl -s --max-time 5 http://127.0.0.1:9463/json/list | head -c 900; echo
echo "=== load now ==="
uptime
