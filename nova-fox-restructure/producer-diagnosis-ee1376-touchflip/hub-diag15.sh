#!/bin/bash
set +e
echo "=== runner script ==="
cat /var/lib/jenkins/nova-fox-e2e-runner.sh 2>/dev/null || sudo cat /var/lib/jenkins/nova-fox-e2e-runner.sh 2>/dev/null || ls -la /var/lib/jenkins/ 2>&1 | head
