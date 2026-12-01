#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
git fetch origin exo 2>&1 | tail -1
echo "HEAD=$(git rev-parse HEAD) origin=$(git rev-parse origin/exo)"
git log --oneline -3
echo "status:"; git status --porcelain | head
echo "demo41 lite sha (unstaged build):"; sha256sum builds/demo41/lite.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo41/lite.html | sort | uniq -c
echo "=== AWSBOX read-only ==="
ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'echo SLOT; sha256sum ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT; sha256sum /sites/web/fox.phext.io/index.html; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c'
echo "expected_slot=b5076b8a6c0190565c3e442651736f6394b51eaf4b635c026081cd25dc799e3c NF1073; expected_webroot=17f90b299f42bd1a5e4d4c9a487a23b75a0d23c9a0745cfc5a808021a7d3550e NF1037"
echo "=== DONE ==="
