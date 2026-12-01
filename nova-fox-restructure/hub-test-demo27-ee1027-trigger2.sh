#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n ')
echo "=== TRIGGER buildWithParameters ==="
curl -s -i -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=demo27" | head -30
echo "=== wait for build 6 ==="
for i in $(seq 1 36); do
  sleep 10
  OUT=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json")
  echo "poll $i lastBuild: $(echo "$OUT" | grep -o '"lastBuild":{[^}]*}' ) inQueue: $(echo "$OUT" | grep -o '"inQueue":[a-z]*')"
  if ls /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/6 >/dev/null 2>&1; then echo "build6_dir_exists"; fi
  B=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/6/api/json?tree=building,result,number,duration" 2>/dev/null)
  echo " build6 api: $B"
  if echo "$B" | grep -q '"building":false'; then echo "BUILD6_DONE"; break; fi
  if echo "$B" | grep -q '"building":true'; then echo "BUILD6_RUNNING"; fi
done
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/6/api/json" | head -c 3000; echo
