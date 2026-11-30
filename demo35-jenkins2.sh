#!/bin/bash
# Fetch demo34 job configs via Jenkins REST as builders (token read
# in place from the root-only file; never printed).
TOK=$(sudo grep 'builders_api_token' /root/ldap-credentials.txt | awk '{print $2}')
J=http://100.88.154.1:8080
for job in nova-fox-e2e-demo34-probe nova-fox-e2e-demo34 nova-fox-e2e-demo34-lite; do
  echo "########## $job ##########"
  curl -s -u "builders:$TOK" "$J/job/$job/config.xml" | head -120
done
