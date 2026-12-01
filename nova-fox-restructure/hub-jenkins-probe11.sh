#!/bin/bash
set -u
J=http://100.88.154.1:8080
echo "=== headers (SSH endpoint?) ==="
curl -sI "$J/login" | grep -i 'ssh\|endpoint' || echo "no ssh header"
echo "=== cli -ssh who-am-i as will ==="
timeout 20 java -jar /home/wbic16/jenkins-cli.jar -s $J/ -ssh -user will -i /home/wbic16/.ssh/id_ed25519 who-am-i 2>&1 | head -n 4
echo "=== cli -ssh who-am-i as admin ==="
timeout 20 java -jar /home/wbic16/jenkins-cli.jar -s $J/ -ssh -user admin -i /home/wbic16/.ssh/id_ed25519 who-am-i 2>&1 | head -n 4
echo "=== DONE ==="
