#!/bin/bash
set -u
echo "== hub demo38 =="
cd ~/nf-repo || exit 1
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo 2>/dev/null || echo unknown)"
sha256sum builds/demo38/index.html
stat -c '%s %n' builds/demo38/index.html
echo "demo38 NF tokens:"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo38/index.html | sort | uniq -c
echo "== awsbox staged + webroot (via hub ssh) =="
ssh -o StrictHostKeyChecking=accept-new -o ConnectTimeout=15 wbic16@100.78.221.38 'echo STAGED; sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %n" ~/fox-phext-launch/site/index.html; echo -n "NF1065_COUNT="; grep -o "NF_SHIP_EE:1065" ~/fox-phext-launch/site/index.html | wc -l; echo "STAGED_TOKENS:"; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo WEBROOT; sha256sum /sites/web/fox.phext.io/index.html; stat -c "%s %n" /sites/web/fox.phext.io/index.html; echo "WEBROOT_TOKENS:"; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c'
echo "awsbox_ssh_exit=$?"
echo "== DONE =="
