#!/bin/bash
set -u
echo "=== current config.xml ==="
sudo cat /var/lib/jenkins/jobs/nova-fox-e2e/config.xml
echo "=== build 1 log (first 25 lines) ==="
sudo head -n 25 /var/lib/jenkins/jobs/nova-fox-e2e/builds/1/log | cut -c1-250
echo "=== nextBuildNumber ==="
sudo cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber
echo "=== builds list ==="
sudo ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/
echo "=== DONE ==="
