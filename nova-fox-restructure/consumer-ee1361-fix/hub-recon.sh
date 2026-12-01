#!/bin/bash
set +e
echo "=== HUB RECON ==="
cd ~/nf-ship-ee1360/builds/demo73 || exit 1
echo "hub_lite_sha:"; sha256sum lite.html
AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"
timeout 120 ssh $SSHOPTS $AWS 'bash -s' < /tmp/aws-recon.sh 2>&1; echo "aws_exit=$?"
