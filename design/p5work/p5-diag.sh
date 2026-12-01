#!/bin/bash
cd ~/nf-env/areas/p5realms/engine/integration
CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -path '*chrome-linux64/chrome' -type f 2>/dev/null | sort | tail -1)
NF_CHROME="$CHROME_BIN" timeout 180 node diag-boot.mjs 2>&1 | grep -v "^find:"
