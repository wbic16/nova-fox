#!/bin/bash
echo '=== status file ==='
sudo cat /var/lib/jenkins/nova-fox-e2e-status.txt 2>&1
echo '=== token file? ==='
sudo stat -c '%a %s %n' /var/lib/jenkins/nova-fox-e2e-api-token.txt 2>&1
echo '=== init log lines ==='
sudo journalctl -u jenkins --since '3 minutes ago' --no-pager 2>/dev/null | grep -i 'nova-fox\|11-nova\|SEVERE\|groovy' | head -12
echo '=== job builds ==='
sudo ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null
echo '=== runner present ==='
sudo stat -c '%a %n' /var/lib/jenkins/nova-fox-e2e-runner.sh 2>&1
