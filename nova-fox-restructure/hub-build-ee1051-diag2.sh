#!/bin/bash
set -u
export NF_CHROME=$(find ~/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
echo "NF_CHROME=$NF_CHROME"
cd /home/wbic16
timeout 600 node hub-probe-demo36-crossback.mjs > /tmp/demo36-diag2.log 2>&1; echo "diag2_exit=$?"
cat /tmp/demo36-diag2.log
