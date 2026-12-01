#!/bin/bash
# Item #5 TEST (rerouted) — run one probe phase hub-side.
# Usage: hub-test-item5-runprobe.sh <PHASE> <TREE> [QUEST]
set -u
PHASE="${1:?phase}"; TREE="${2:-demo43}"; QUEST="${3:-0}"
cd /tmp
export NF_URL="file:///home/wbic16/nf-repo/builds/${TREE}/index.html"
export NF_CHROME="/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome"
export NF_PORT=9471
[ -f /home/wbic16/nf-everything/dummy-policy.txt ] && export NF_POLICY=/home/wbic16/nf-everything/dummy-policy.txt
export PROBE_PHASE="$PHASE" PROBE_QUEST="$QUEST"
echo "=== probe phase=$PHASE tree=$TREE quest=$QUEST $(date -Is) load=$(cut -d' ' -f1-3 /proc/loadavg)"
rm -rf /tmp/novafox3-probe-* 2>/dev/null
timeout 1500 node /tmp/item5-probe.mjs 2>&1 | tee "/tmp/item5-probe-${PHASE}-${TREE}-q${QUEST}.log"
echo "=== probe done rc=${PIPESTATUS[0]} $(date -Is)"
