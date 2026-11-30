#!/bin/bash
PW=$(sudo awk -F= '/^password=/{print $2}' /var/lib/jenkins/admin-credentials.txt)
J=http://100.88.154.1:8080
echo '=== whoami ==='
curl -s -u "admin:$PW" "$J/me/api/json" | head -c 200; echo
echo '=== computers (executors) ==='
curl -s -u "admin:$PW" "$J/computer/api/json?tree=computer[displayName,offline,numExecutors]" | head -c 800; echo
echo '=== phext-lattice job type ==='
head -c 600 /var/lib/jenkins/jobs/phext-lattice/config.xml; echo
echo '=== crumb ==='
curl -s -u "admin:$PW" "$J/crumbIssuer/api/json" | head -c 200; echo
