#!/bin/bash
set -u
for f in hub-jenkins5.sh poll_jenkins.sh rebuild_jenkins.sh; do echo "===== $f ====="; cat /home/wbic16/$f 2>/dev/null | head -n 60; done
echo "=== DONE ==="
