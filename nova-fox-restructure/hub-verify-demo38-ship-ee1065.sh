#!/bin/bash
set -u
echo "== hub demo38 =="
cd ~/nf-repo || exit 1
git rev-parse HEAD
git rev-parse origin/exo
sha256sum builds/demo38/index.html
stat -c '%s' builds/demo38/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo38/index.html | sort | uniq -c
echo "== hub stamped copy =="
sha256sum /tmp/ship-demo38-1065/index.html 2>&1
stat -c '%s' /tmp/ship-demo38-1065/index.html 2>&1
grep -o 'NF_SHIP_EE:[0-9]*' /tmp/ship-demo38-1065/index.html 2>&1 | sort | uniq -c
echo "== jenkins build 22 =="
cat /tmp/demo38-jenkins-console.log 2>/dev/null | tail -5
grep -c '^ok' /tmp/demo38-jenkins-console.log 2>/dev/null || true
echo "== awsbox staged =="
ssh -o StrictHostKeyChecking=accept-new -o ConnectTimeout=15 wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; stat -c %s ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; sha256sum /sites/web/fox.phext.io/index.html; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c'
