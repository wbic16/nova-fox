#!/bin/bash
set +e
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
ls -la /tmp/unit-bloom1511.log 2>&1
grep -E "passed|failed" /tmp/unit-bloom1511.log 2>/dev/null | tail -5
tail -3 /tmp/unit-bloom1511.log 2>/dev/null
pgrep -af "test3.mjs" || echo "no test3 running"
cd ~/nf-repo && ls -d builds/demo98 && sha256sum builds/demo98/index.html
