#!/bin/bash
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e-demo34/api/json?tree=property[parameterDefinitions[name,type,defaultParameterValue[value]]]" | head -c 600; echo
A=~/nf-env/areas/demo33/builds/demo34
grep -n 'lite' $A/build3.py | head -25
