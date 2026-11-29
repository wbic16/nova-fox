#!/bin/bash
TOK=$(sudo -n grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
if [ -z "$TOK" ]; then echo "NO TOKEN"; exit 1; fi
mkdir -p ~/p5-jenkins
for job in nova-fox-e2e-p2dig-probe nova-fox-e2e-p2dig; do
  curl -s -u "builders:$TOK" "http://100.88.154.1:8080/job/$job/config.xml" -o ~/p5-jenkins/$job.xml
  echo "$job: $(wc -c < ~/p5-jenkins/$job.xml) bytes"
done
