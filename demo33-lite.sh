#!/bin/bash
set -e
A=~/nf-env/areas/demo33
rsync -a --delete $A/builds/demo34/ ~/nf-repo/builds/demo34/
ls -la ~/nf-repo/builds/demo34/lite.html | awk '{print $5, $9}'
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
curl -s -o /dev/null -w 'lite trigger http:%{http_code}\n' -u "builders:$TOKEN" -X POST http://100.88.154.1:8080/job/nova-fox-e2e-demo34-lite/buildWithParameters
