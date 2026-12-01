#!/bin/bash
set +e
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
ls -la /tmp/unit-regatewithe.log 2>&1
grep -E "passed|failed" /tmp/unit-regatewithe.log 2>/dev/null | tail -5
tail -3 /tmp/unit-regatewithe.log 2>/dev/null
pgrep -af "test3.mjs" || echo "no test3 running"
cd ~/nf-repo && ls -d builds/demo97 && sha256sum builds/demo97/index.html
