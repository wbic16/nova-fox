#!/bin/bash
echo '=== jenkins users ==='
sudo ls /var/lib/jenkins/users/ 2>/dev/null
echo '=== security realm ==='
sudo grep -o '<securityRealm[^>]*>' /var/lib/jenkins/config.xml | head -2
sudo grep -o '<authorizationStrategy[^>]*>' /var/lib/jenkins/config.xml | head -2
echo '=== does the fleet console helper still work? ==='
bash /home/wbic16/console_jenkins.sh 2>/dev/null | head -c 300; echo
echo '=== credentials file mtime vs users dir ==='
sudo stat -c '%y %n' /var/lib/jenkins/admin-credentials.txt; sudo ls -lt /var/lib/jenkins/users/*/ 2>/dev/null | head -6
