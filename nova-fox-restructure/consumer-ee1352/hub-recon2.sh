#!/bin/bash
set -u
echo "=== hub-japi.sh (no secrets expected) ==="; cat ~/hub-japi.sh
echo "=== jenkins job builds ==="
ls -lt /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | head -20
for d in $(ls -t /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | head -3); do echo "--- build $d ---"; ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/$d/ 2>/dev/null; grep -o "<building>[^<]*" /var/lib/jenkins/jobs/nova-fox-e2e/builds/$d/build.xml 2>/dev/null; grep -o "<result>[^<]*" /var/lib/jenkins/jobs/nova-fox-e2e/builds/$d/build.xml 2>/dev/null; grep -o "<number>[^<]*" /var/lib/jenkins/jobs/nova-fox-e2e/builds/$d/build.xml 2>/dev/null | head -1; done
cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>/dev/null; echo " <- nextBuildNumber"
echo "=== running e2e processes ==="; ps aux | grep -E "cdp_test|chrome.*demo73" | grep -v grep | head
echo "=== ports in use (ss) ==="; ss -tlnp 2>/dev/null | head -30
