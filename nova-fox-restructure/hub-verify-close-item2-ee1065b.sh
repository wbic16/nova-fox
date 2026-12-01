#!/bin/bash
set -u
ssh -o StrictHostKeyChecking=accept-new -o ConnectTimeout=15 wbic16@100.78.221.38 'ls -l --time-style=full-iso ~/fox-phext-launch/site/index.html; stat ~/fox-phext-launch/site/index.html; sha256sum ~/fox-phext-launch/site/index.html; sha256sum ~/fox-phext-launch/site/index.html; ls -lt ~/fox-phext-launch/site/ | head -20; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; sha256sum /sites/web/fox.phext.io/index.html; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c'
echo "exit=$?"
