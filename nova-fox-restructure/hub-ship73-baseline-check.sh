#!/bin/bash
set +e
echo "=== SHIP73 BASELINE NAME CHECK ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r')
BASE="http://100.88.154.1:8080"; JOB="nova-fox-e2e"
for BN in 49 50 51 52; do
  curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/jenkins$BN.log
  echo "--- build $BN bytes=$(stat -c %s /tmp/jenkins$BN.log) ---"
  grep -a "E2E-SUMMARY" /tmp/jenkins$BN.log | head -1
  echo "FAIL names $BN:"
  grep -a "FAIL  " /tmp/jenkins$BN.log | sed 's/.*FAIL  //' | sed 's/ {.*$//' | sort
done
echo "=== SET COMPARISON 52 vs 51 ==="
grep -a "FAIL  " /tmp/jenkins51.log | sed 's/.*FAIL  //' | sed 's/ {.*$//' | sort > /tmp/names51.txt
grep -a "FAIL  " /tmp/jenkins52.log | sed 's/.*FAIL  //' | sed 's/ {.*$//' | sort > /tmp/names52.txt
echo "NEW in 52 vs 51:"; comm -13 /tmp/names51.txt /tmp/names52.txt
echo "GONE in 52 vs 51:"; comm -23 /tmp/names51.txt /tmp/names52.txt
echo "=== DONE ==="
