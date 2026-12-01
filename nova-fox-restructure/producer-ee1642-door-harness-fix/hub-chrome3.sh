#!/bin/bash
set +e
echo "whoami=$(whoami) HOME=$HOME"
ls -la /home/wbic16/.cache/ 2>/dev/null | head -15
find /home -maxdepth 7 -path "*ms-playwright*" -name "chrome" -type f 2>/dev/null | head -5
find /home -maxdepth 7 -path "*ms-playwright*" -name "headless_shell" -type f 2>/dev/null | head -5
C=/home/wbic16/phext-walkthrough-capture/browsers/chromium-1254/chrome-linux64/chrome
ls -la "$C" 2>/dev/null
"$C" --version 2>&1 | head -2
echo "--- jenkins agent user? recent e2e log ---"
ls -t /tmp/nova-fox-e2e-*.log 2>/dev/null | head -3
grep -l "CHROME" /var/lib/jenkins/jobs/nova-fox-e2e/builds/*/log 2>/dev/null | head -2
B=$(ls -td /var/lib/jenkins/jobs/nova-fox-e2e/builds/*/ 2>/dev/null | head -1); echo "latest_build=$B"
grep -a "CHROME_BIN=" "$B/log" 2>/dev/null | head -2
