#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo "hub: $(sha256sum index.html)"
scp -q index.html wbic16@100.78.221.38:/home/wbic16/fox-phext-launch/site/index.html && echo 'scp ok'
ssh wbic16@100.78.221.38 sha256sum /home/wbic16/fox-phext-launch/site/index.html
ssh wbic16@100.78.221.38 grep -o 'NF_SHIP_EE:987' /home/wbic16/fox-phext-launch/site/index.html | wc -l
