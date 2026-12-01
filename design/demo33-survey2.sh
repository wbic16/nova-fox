#!/bin/bash
echo "== nf-env/bin =="
ls ~/nf-env/bin/
echo "== areas =="
ls ~/nf-env/areas/
echo "== stray builds/demo33 =="
ls ~/nf-repo/builds/demo33/ 2>/dev/null | head; stat -c '%y %n' ~/nf-repo/builds/demo33 2>/dev/null
echo "== builds present =="
ls ~/nf-repo/builds/
echo "== demo29 tree? =="
ls ~/nf-repo/builds/demo29/*.js 2>/dev/null | head
echo "== demo32 staging stamp on awsbox =="
ssh -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | head -1; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | head -1; ls ~/fox-phext-launch/site/assets/' 2>/dev/null
echo "== demo31 area =="
ls ~/nf-env/areas/demo31/ 2>/dev/null | head
cat ~/nf-env/areas/demo31/PORT 2>/dev/null; cat ~/nf-env/areas/demo31/*.json 2>/dev/null | head -5
