#!/bin/bash
set +e
BN=$(cat /tmp/nf-ee1591-build.txt 2>/dev/null); echo "BN=$BN"
cat "/tmp/e2e${BN}-console.txt" 2>/dev/null || cat /tmp/e2e-build-console.txt
