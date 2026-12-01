#!/bin/bash
set -u
echo "=== API job list ==="
curl -s --max-time 10 'http://100.88.154.1:8080/api/json?tree=jobs[name,color]' ; echo
echo "=== anonymous build trigger test (agent-smoke queue check only, no trigger) ==="
curl -s -o /dev/null -w '%{http_code}\n' --max-time 10 'http://100.88.154.1:8080/job/agent-smoke/api/json' 
echo "=== jenkins-cli present? ==="
ls /usr/share/java/jenkins-cli.jar /var/lib/jenkins/jenkins-cli.jar 2>/dev/null; find / -maxdepth 4 -name 'jenkins-cli.jar' 2>/dev/null | head -n 3
echo "=== admin creds file metadata only ==="
ls -l /var/lib/jenkins/admin-credentials.txt 2>/dev/null; sudo -n ls -l /var/lib/jenkins/admin-credentials.txt 2>/dev/null || true
echo "=== how were jobs created? look for setup scripts ==="
ls /var/lib/jenkins/fleet/ | head; sudo -n ls /root 2>/dev/null | head
find /home/wbic16 -maxdepth 2 -iname '*jenkins*' 2>/dev/null | head
echo "=== DONE ==="
