#!/bin/bash
set +e
timeout 300 scp -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38:fox-phext-launch/site/nova-fox-full.html /tmp/nf-ee1808-full.html 2>&1 | grep -v cargo
sha256sum /tmp/nf-ee1808-full.html; wc -c /tmp/nf-ee1808-full.html
