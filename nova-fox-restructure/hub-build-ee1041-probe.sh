#!/bin/bash
set -u
CHROME=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
echo "chrome=$CHROME"
NF_CHROME="$CHROME" node /home/wbic16/hub-probe-demo35-foxvision.mjs 2>&1
