#!/bin/bash
set +e
echo "=== PRODUCER EE1642 DOOR PROBE ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
ls -la /tmp/p1642/probe-door.mjs
node --check /tmp/p1642/probe-door.mjs; echo "probe_syntax=$?"
CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
[ -z "$CHROME_BIN" ] && CHROME_BIN=/home/wbic16/phext-walkthrough-capture/browsers/chromium-1254/chrome-linux64/chrome
echo "CHROME_BIN=$CHROME_BIN"
"$CHROME_BIN" --version 2>&1 | head -1
export NF_CHROME="$CHROME_BIN"
D146="file:///home/wbic16/nf-producer-ee1640-f98fresh/builds/demo146/index.html"
D147="file:///home/wbic16/nf-producer-ee1642-doorfix/builds/demo147/index.html"
echo "--- CONTROL (pre-fix tree demo146, old pi line) ---"
NF_PROBE_MODE=control NF_PORT=9471 NF_URL="$D146" node /tmp/p1642/probe-door.mjs > /tmp/p1642/probe-control.log 2>&1; echo "control_exit=$?"
cat /tmp/p1642/probe-control.log
echo "--- FIXED RUN 1 (demo147) ---"
NF_PROBE_MODE=fixed NF_PORT=9472 NF_URL="$D147" node /tmp/p1642/probe-door.mjs > /tmp/p1642/probe-fixed1.log 2>&1; echo "fixed1_exit=$?"
cat /tmp/p1642/probe-fixed1.log
echo "--- FIXED RUN 2 (demo147) ---"
NF_PROBE_MODE=fixed NF_PORT=9473 NF_URL="$D147" node /tmp/p1642/probe-door.mjs > /tmp/p1642/probe-fixed2.log 2>&1; echo "fixed2_exit=$?"
cat /tmp/p1642/probe-fixed2.log
echo "=== PROBE DONE ==="
