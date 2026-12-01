#!/bin/bash
# Wait for build >= MINNUM of JOB to finish; print result + console tail.
JOB=${1:?job name}; MINNUM=${2:?min build number}
TOK=$(sudo grep 'builders_api_token' /root/ldap-credentials.txt | awk '{print $2}')
J=http://100.88.154.1:8080
for i in $(seq 1 110); do
  OUT=$(curl -s -u "builders:$TOK" "$J/job/$JOB/lastBuild/api/json?tree=building,result,number")
  NUM=$(echo "$OUT" | python3 -c 'import json,sys; print(json.load(sys.stdin)["number"])' 2>/dev/null || echo 0)
  BUILDING=$(echo "$OUT" | python3 -c 'import json,sys; print(json.load(sys.stdin)["building"])' 2>/dev/null || echo "?")
  if [ "$NUM" -ge "$MINNUM" ] && [ "$BUILDING" = "False" ]; then
    echo "$OUT" | python3 -c 'import json,sys; d=json.load(sys.stdin); print("build", d["number"], "result:", d["result"])'
    curl -s -u "builders:$TOK" "$J/job/$JOB/lastBuild/consoleText" | tail -50
    exit 0
  fi
  sleep 20
done
echo "build >= $MINNUM not finished after ~37 min (last seen: $OUT)"
