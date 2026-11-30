#!/bin/bash
# Poll a Jenkins job's last build until it finishes; print result + log tail.
JOB=${1:?job name}
TOK=$(sudo grep 'builders_api_token' /root/ldap-credentials.txt | awk '{print $2}')
J=http://100.88.154.1:8080
for i in $(seq 1 110); do
  OUT=$(curl -s -u "builders:$TOK" "$J/job/$JOB/lastBuild/api/json?tree=building,result,number")
  BUILDING=$(echo "$OUT" | python3 -c 'import json,sys; print(json.load(sys.stdin)["building"])' 2>/dev/null || echo "?")
  if [ "$BUILDING" = "False" ]; then
    echo "$OUT" | python3 -c 'import json,sys; d=json.load(sys.stdin); print("build", d["number"], "result:", d["result"])'
    curl -s -u "builders:$TOK" "$J/job/$JOB/lastBuild/consoleText" | tail -45
    exit 0
  fi
  sleep 20
done
echo "still building after ~37 min"
