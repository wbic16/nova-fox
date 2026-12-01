#!/bin/bash
sudo install -o jenkins -g jenkins -m 640 /home/wbic16/11-nova-fox-e2e.groovy /var/lib/jenkins/init.groovy.d/11-nova-fox-e2e.groovy
echo 'installed; restarting jenkins (queue was idle)'
sudo systemctl restart jenkins
for i in $(seq 1 40); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 3 http://100.88.154.1:8080/login 2>/dev/null)
  if [ "$code" = "200" ]; then echo "jenkins up after ~$((i*5))s"; break; fi
  sleep 5
done
sudo cat /var/lib/jenkins/nova-fox-e2e-status.txt 2>/dev/null
ls -la /var/lib/jenkins/jobs/nova-fox-e2e/ 2>/dev/null | head -5
