#!/bin/bash
set -u
export NF_CHROME=$(find ~/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
cd /home/wbic16
timeout 600 node hub-probe-demo36-keys.mjs > /tmp/demo36-diag3.log 2>&1; echo "diag3_exit=$?"
cat /tmp/demo36-diag3.log
