#!/bin/bash
set -u
echo "== awsbox staging + webroot via hub ssh (read-only) =="
ssh -o StrictHostKeyChecking=accept-new -o ConnectTimeout=15 wbic16@100.78.221.38 'echo STAGED; sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s %n" ~/fox-phext-launch/site/index.html; echo STAGED_TOKENS; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo WEBROOT; sha256sum /sites/web/fox.phext.io/index.html; stat -c "%s %n" /sites/web/fox.phext.io/index.html; echo WEBROOT_TOKENS; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c'
echo "awsbox_ssh_exit=$?"
echo "== DONE =="
