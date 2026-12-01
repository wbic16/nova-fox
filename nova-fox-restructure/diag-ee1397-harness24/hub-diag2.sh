#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== touch grep line numbers demo78 ==="
grep -n "touch\|Ashfall\|flip button\|crossHomeToNova\|walkThroughRift" builds/demo78/cdp_test3.mjs | head -n 120
echo "=== touch section full ==="
# find start line of touch crossing check
START=$(grep -n "the touch tests cross to Ashfall" builds/demo78/cdp_test3.mjs | head -1 | cut -d: -f1)
echo "START=$START"
if [ -n "$START" ]; then S=$((START-90)); E=$((START+160)); sed -n "${S},${E}p" builds/demo78/cdp_test3.mjs | cat -n; fi
echo "=== Jenkins locate ==="
ls -d /var/lib/jenkins 2>&1; ls -d ~/jenkins* 2>&1; ls /tmp/nf1395-70-console.txt 2>&1; wc -l /tmp/nf1395-70-console.txt 2>&1
find /var/lib/jenkins/jobs -maxdepth 4 -name "70" -type d 2>/dev/null | head
ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>&1 | tail -n 20
echo "=== #70 on-disk log touch/timeout context ==="
LOG=/var/lib/jenkins/jobs/nova-fox-e2e/builds/70/log
if [ -f "$LOG" ]; then wc -l "$LOG"; grep -n "touch\|timeout\|Timeout\|walk through\|ashfall\|Ashfall\|flip" "$LOG" | head -n 120; else echo "no on-disk log at $LOG"; fi
echo "=== #69 on-disk log touch lines for comparison ==="
LOG69=/var/lib/jenkins/jobs/nova-fox-e2e/builds/69/log
if [ -f "$LOG69" ]; then grep -n "touch\|timeout" "$LOG69" | head -n 80; else echo "no 69 log"; fi
