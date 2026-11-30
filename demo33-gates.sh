#!/bin/bash
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
curl -s -o /dev/null -w 'full trigger http:%{http_code}\n' -u "builders:$TOKEN" -X POST http://100.88.154.1:8080/job/nova-fox-e2e-demo34/build
A=~/nf-env/areas/demo33
cd $A/builds/demo34 && python3 build3.py --lite 2>&1 | tail -4
ls -la lite.html index.html | awk '{print $5, $9}'
