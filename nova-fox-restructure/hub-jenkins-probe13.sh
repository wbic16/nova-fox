#!/bin/bash
set -u
echo "=== ls job dir ==="
sudo ls -la /var/lib/jenkins/jobs/nova-fox-e2e/ 2>&1 | head
echo "=== ls builds ==="
sudo ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>&1 | head
echo "=== stat config ==="
sudo stat /var/lib/jenkins/jobs/nova-fox-e2e/config.xml 2>&1 | head -n 4
echo "=== JENKINS_HOME of service ==="
systemctl show jenkins -p Environment -p WorkingDirectory -p ExecStart | head -n 6
echo "=== python sudo open test ==="
sudo python3 -c "print(open('/var/lib/jenkins/jobs/nova-fox-e2e/config.xml').read(60))" 2>&1 | head -n 3
echo "=== DONE ==="
