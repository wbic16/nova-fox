#!/bin/bash
set +e
AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"
timeout 120 ssh $SSHOPTS $AWS 'bash -s' < /tmp/aws-ee.sh 2>&1; echo "aws_exit=$?"
echo "--- hub stamp tree EE ---"
cd ~/nf-ship-ee1360/builds/demo73 || exit 1
for f in lite.html index.html; do echo "FILE $f"; grep -o 'NF_SHIP_EE:[0-9]*' "$f" | sort | uniq -c; done
