#!/bin/bash
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
curl -s -o /dev/null -w 'lite /build http:%{http_code}\n' -u "builders:$TOKEN" -X POST http://100.88.154.1:8080/job/nova-fox-e2e-demo34-lite/build
