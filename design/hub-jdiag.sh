#!/bin/bash
TOKEN=$(sudo cat /var/lib/jenkins/nova-fox-e2e-api-token.txt)
J=http://100.88.154.1:8080
echo "whoami with token: $(curl -s -o /dev/null -w '%{http_code}' -u "admin:$TOKEN" $J/whoAmI/api/json)"
echo "job api with token: $(curl -s -o /dev/null -w '%{http_code}' -u "admin:$TOKEN" $J/job/nova-fox-e2e/api/json)"
echo "job api anonymous: $(curl -s -o /dev/null -w '%{http_code}' $J/job/nova-fox-e2e/api/json)"
echo "build1 on disk:"
sudo cat /var/lib/jenkins/jobs/nova-fox-e2e/builds/1/build.xml 2>/dev/null | grep -o '<result>[^<]*</result>\|<building>[^<]*</building>' | head -3
sudo ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/1/ 2>/dev/null | head
